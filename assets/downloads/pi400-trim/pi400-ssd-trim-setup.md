# Raspberry Pi 400 SSD TRIM Setup Guide (ASMedia USB-to-SATA Adapter)

This document details the complete troubleshooting and configuration steps performed on the **Raspberry Pi 400** (`netbob-bench`) running Ubuntu to enable and persist SSD TRIM (`UNMAP`) support on an **ASMedia (`174c:55aa`, `bcdDevice 1.00` / `ASM1051E`)** USB-to-SATA adapter connected to a 240GB SSD.

---

## 1. Root Cause Analysis

1. **Missing Automatic VPD `UNMAP` Advertisement:**
   The ASMedia `174c:55aa` (`bcdDevice 1.00`) USB-to-SATA bridge chip does not populate the SCSI Vital Product Data (VPD) `Maximum Unmap LBA Count` page during hardware detection. Consequently, the Linux kernel `sd` (SCSI disk) driver defaults `provisioning_mode` to `disabled` (or `full`) and reports `DISC-MAX` as `0B` in `lsblk --discard`.
2. **Conflicting Rule & Masked Systemd Timer:**
   Ubuntu Server images for Raspberry Pi often ship with `/etc/udev/rules.d/99-no-discard.rules` and `fstrim.timer` masked by default (assuming SD card storage).
3. **`initramfs` Boot Persistence Behavior:**
   Because the root drive (`sda`) is detected early inside `initramfs` before `/etc/udev/rules.d/99-enable-trim.rules` is available, `systemd` does not automatically re-trigger `add` events for `scsi_disk` devices after switching to the root filesystem. A lightweight boot-time `systemd` oneshot service (`enable-ssd-trim.service`) solves this cleanly.

---

## 2. Configuration Steps Performed

### Step 1: Identify the USB Bridge & Test `unmap` Support
1. Checked USB device IDs with `lsusb` and confirmed the bridge chipset:
   - **Vendor/Product ID:** `174c:55aa` (`ASMedia Technology Inc. ASM1051E SATA 6Gb/s bridge`)
   - **Device Revision:** `bcdDevice 1.00`
2. Manually forced `provisioning_mode` to `unmap` and verified `fstrim` executed cleanly without I/O errors:
   ```bash
   echo unmap | sudo tee /sys/block/sda/device/scsi_disk/*/provisioning_mode
   sudo fstrim -v /
   ```

### Step 2: Configure `udev` Rules
1. Removed the default rule blocking discard commands:
   ```bash
   sudo rm -f /etc/udev/rules.d/99-no-discard.rules
   ```
2. Created `/etc/udev/rules.d/99-enable-trim.rules` to automatically set `provisioning_mode="unmap"` for the ASMedia adapter:
   ```bash
   echo 'ACTION=="add|change", ATTRS{idVendor}=="174c", ATTRS{idProduct}=="55aa", SUBSYSTEM=="scsi_disk", ATTR{provisioning_mode}="unmap"' | sudo tee /etc/udev/rules.d/99-enable-trim.rules
   ```
3. Reloaded and triggered `udev`:
   ```bash
   sudo udevadm control --reload-rules && sudo udevadm trigger --subsystem-match=scsi_disk
   ```

### Step 3: Unmask and Enable Weekly Automatic TRIM
Unmasked `fstrim.timer` and `fstrim.service`, then enabled the weekly background schedule:
```bash
sudo systemctl unmask fstrim.timer fstrim.service
sudo systemctl enable --now fstrim.timer
```

### Step 4: Create a Boot-Time `systemd` Trigger Service (Reboot Persistence)
To ensure `99-enable-trim.rules` is applied after `initramfs` hands off to the root filesystem—and before `fstrim.service` runs—created and enabled `/etc/systemd/system/enable-ssd-trim.service`:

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

---

## 3. Verification Checklist & Important Notes

### Post-Reboot Verification Command
Run this one-liner after any reboot to verify all three components are working:
```bash
cat /sys/block/sda/device/scsi_disk/*/provisioning_mode && sudo fstrim -v / && systemctl is-active fstrim.timer
```

**Expected Output:**
- [x] `unmap` — Confirms `enable-ssd-trim.service` and `99-enable-trim.rules` applied during boot.
- [x] `/: X MiB (X bytes) trimmed` — Confirms `FITRIM` passes cleanly to the SSD without errors.
- [x] `active` — Confirms weekly background TRIM is scheduled via `fstrim.timer`.

### Note on `lsblk --discard` Showing `0B`
On the ASMedia `174c:55aa` (`bcdDevice 1.00`) bridge, `lsblk --discard` will continue to display `DISC-MAX` as `0B` because the bridge firmware does not populate the VPD `Maximum Unmap LBA Count` field at device initialization. When `provisioning_mode` is set to `unmap`, the Linux kernel uses a safe internal default chunk size for `fstrim`, so **`0B` in `lsblk --discard` is expected and safe to ignore**.

---

## 4. Optional: Audit Commands for Raspberry Pi 4 8GB
To verify or compare the USB-to-SATA bridge and TRIM schedule on your **Raspberry Pi 4 8GB** (1TB SSD):
```bash
# Check USB bridge Vendor/Product ID and revision
lsusb

# Check provisioning mode and discard limits
cat /sys/block/sda/device/scsi_disk/*/provisioning_mode
lsblk --discard

# Check weekly TRIM timer status
sudo systemctl status fstrim.timer
```
