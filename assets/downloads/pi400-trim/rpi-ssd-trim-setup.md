# Raspberry Pi 400 & Pi 4 8GB: USB-to-SATA SSD TRIM Setup Guide

**Date:** December 8, 2026  
**Systems Covered:**
- **Raspberry Pi 400 (`netbob-bench`)** — Ubuntu Server, 240GB SSD via ASMedia USB-to-SATA adapter (`174c:55aa`, `bcdDevice 1.00`)
- **Raspberry Pi 4 8GB (`rpi48`)** — Ubuntu Server, 1TB SSD via ASMedia USB-to-SATA adapter (`174c:55aa`, `bcdDevice 1.00`)

---

## 1. Overview & Comparison

Both systems use ASMedia `174c:55aa` (`bcdDevice 1.00`) USB-to-SATA bridge adapters, but behaved differently at boot due to prior configuration and how each adapter/SSD pair exposes VPD (Vital Product Data) `UNMAP` limits to the Linux kernel:

| Attribute | Raspberry Pi 400 (`netbob-bench`) | Raspberry Pi 4 8GB (`rpi48`) |
| :--- | :--- | :--- |
| **Bridge Chipset** | ASMedia `174c:55aa` (`bcdDevice 1.00`) | ASMedia `174c:55aa` (`bcdDevice 1.00`) |
| **SSD Capacity** | 240GB (`sda`) | 1TB (`sda`) |
| **`lsblk --discard` (`DISC-MAX`)** | `0B` (VPD page unpopulated; normal) | `4G` (VPD limit reported) |
| **Active `udev` Rule** | `/etc/udev/rules.d/99-enable-trim.rules` | `/etc/udev/rules.d/10-trim.rules` |
| **Boot Re-trigger Service** | `enable-ssd-trim.service` (`systemd` oneshot) | Not required (`10-trim.rules` catches boot event) |
| **Provisioning Mode** | `unmap` | `unmap` |
| **Weekly TRIM (`fstrim.timer`)** | `active (waiting)` | `active (waiting)` |

---

## 2. Raspberry Pi 400 (`netbob-bench`) Setup

### Root Cause
1. A previous troubleshooting rule (`/etc/udev/rules.d/99-no-discard.rules`) forced `provisioning_mode` to `disabled`, and `fstrim.timer` was masked.
2. Because this adapter/SSD pair does not populate the VPD `Maximum Unmap LBA Count` page, the kernel defaults `provisioning_mode` to `disabled` in `initramfs` and displays `DISC-MAX` as `0B`.
3. `/etc/udev/rules.d/99-enable-trim.rules` alone did not fire on boot because `sda` is already discovered inside `initramfs` before the root filesystem mounts.

### Configuration Steps

#### Step 1: Remove conflicting rule and create `99-enable-trim.rules`
```bash
sudo rm -f /etc/udev/rules.d/99-no-discard.rules
echo 'ACTION=="add|change", ATTRS{idVendor}=="174c", ATTRS{idProduct}=="55aa", SUBSYSTEM=="scsi_disk", ATTR{provisioning_mode}="unmap"' | sudo tee /etc/udev/rules.d/99-enable-trim.rules
sudo udevadm control --reload-rules && sudo udevadm trigger --subsystem-match=scsi_disk
```

#### Step 2: Create `enable-ssd-trim.service` for boot persistence
This `systemd` oneshot re-triggers `udev` on `scsi_disk` after the root filesystem mounts so `99-enable-trim.rules` applies on every reboot:

```bash
sudo tee /etc/systemd/system/enable-ssd-trim.service > /dev/null << 'EOF'
[Unit]
Description=Enable UNMAP TRIM support for ASMedia USB-SATA adapter
DefaultDependencies=no
After=systemd-udev-settle.service
Before=local-fs.target fstrim.service

[Service]
Type=oneshot
ExecStart=/usr/bin/udevadm trigger --subsystem-match=scsi_disk
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now enable-ssd-trim.service
```

#### Step 3: Unmask and enable weekly background TRIM
```bash
sudo systemctl unmask fstrim.timer fstrim.service
sudo systemctl enable --now fstrim.timer
```

> **Note on `lsblk --discard`:** On the Pi 400, `DISC-MAX` will continue to read `0B` because the bridge does not advertise a VPD unmap limit. Once `provisioning_mode` is `unmap`, the kernel uses a safe internal chunk size and `fstrim` works normally.

---

## 3. Raspberry Pi 4 8GB (`rpi48`) Setup

### Audit Findings
The Pi 4 8GB was already configured and required no changes:
- **Existing `udev` rule (`/etc/udev/rules.d/10-trim.rules`):**
  ```udev
  ACTION=="add|change", ATTRS{idVendor}=="174c", ATTRS{idProduct}=="55aa", SUBSYSTEM=="scsi_disk", ATTR{provisioning_mode}="unmap"
  ```
- **Kernel state:** `provisioning_mode` is `unmap`, `lsblk --discard` shows `DISC-MAX` at `4G`, and `fstrim.timer` is `active`.
- Because `10-trim.rules` applies cleanly during boot on this setup, no `systemd` re-trigger service is needed.

---

## 4. Verification Commands (Both Systems)

Run this single check on either Raspberry Pi to confirm TRIM and the weekly timer are working:

```bash
cat /sys/block/sda/device/scsi_disk/*/provisioning_mode && sudo fstrim -v / && systemctl is-active fstrim.timer
```

### Expected Output
1. `unmap`
2. `/: <X> MiB (<Y> bytes) trimmed` (or `0 B` if recently trimmed)
3. `active`
