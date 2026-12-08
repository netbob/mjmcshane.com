# Pi 400 recovery cheat sheet

Keep this on the toolkit USB with the firmware `.deb`. Use it when the Pi 400
comes back from an upgrade with no Wi-Fi, or when the boot log shows a sector
error. Work through the checks in order — the fix depends on what the machine
is actually saying.

## Wi-Fi gone after an upgrade

**1. Is `wlan0` even there?**

```
ip link show wlan0
```

If it prints "Device does not exist", the interface was never enumerated. That
points at firmware, not at a config typo.

**2. What did the driver ask for?**

```
dmesg | grep -i brcmfmac
```

Look for the firmware filename it tried to load. The Pi 400's chip is a
BCM43456, so it wants `brcmfmac43456-sdio`. If the file on disk is
`brcmfmac43455-sdio` (the 43455 variant), the upgrade decompressed the wrong
one. Check what's actually there:

```
ls -l /lib/firmware/brcm/brcmfmac4345*
```

**3. Install the right firmware from the USB stick.**

The stick may not auto-mount. Find its data partition and mount it by hand
(`lsblk` to identify it — do not guess the device name), then install the
package that is on this USB:

```
sudo dpkg -i linux-firmware-raspi_12-0ubuntu1.1_arm64.deb
sudo modprobe -r brcmfmac && sudo modprobe brcmfmac
sudo netplan apply
```

`wlan0` should appear. The clock may be far behind (no NTP while the network
was down); it corrects itself once Wi-Fi is up.

**4. Do not run the next release upgrade the same day.** Let the fixed
machine settle first.

## A "sector error" at boot

Before assuming the drive is dying, read what the command actually was.

**1. Look at the sense data.**

```
dmesg | grep -i -A2 -B2 "sector\|UNMAP\|sense"
journalctl -b | grep -i "unmap\|discard\|sense" | head
```

If the CDB is a single-range UNMAP and the sense data says "Illegal Request /
Invalid command operation code", the USB-SATA bridge is rejecting TRIM. The
drive is fine; the command is the problem. A bad sector says something else.

**2. Stop the discards.**

```
sudo systemctl mask fstrim.timer
```

Remove `discard` from the root entry in `/etc/fstab` (back it up first), then
remount:

```
sudo cp /etc/fstab /etc/fstab.bak
sudo sed -i 's/discard,//g; s/,discard//g' /etc/fstab
sudo mount -o remount,nodiscard /
```

Pin the block layer off with a udev rule at
`/etc/udev/rules.d/99-no-discard.rules`:

```
ACTION=="add|change", KERNEL=="sda", ATTR{queue/discard_max_bytes}="0"
```

Then `sudo udevadm control --reload-rules` and
`sudo udevadm trigger --sysname-match=sda`. Confirm with
`cat /sys/block/sda/queue/discard_max_bytes` (should read `0`) and
`sudo fstrim -v /` (should say the discard operation is not supported).

**3. One UNMAP may still slip through** at about 33 seconds into each boot.
If it does and nothing else is wrong, note it and move on. The deeper
diagnostic, if it ever matters, is `blktrace`.

## If the radio itself is blocked

```
rfkill list
iw dev
```

`rfkill` shows hard/soft blocks on the radio; `iw dev` lists the Wi-Fi
interfaces the kernel actually sees. Both are in the utility set below.

## Utility set (install while the network is up)

These are diagnostic aids. Install them now, while the network works, so
they are already on the machine before the next outage:

```
sudo apt update && sudo apt install -y rfkill iw net-tools htop tmux git build-essential picocom i2c-tools usbutils pciutils dnsutils bluez curl wget
```

Note: `nmcli` is deliberately not in this list. It belongs to NetworkManager,
which this Pi does not run — networking here is netplan plus
systemd-networkd, and installing NetworkManager alone would not take over
Wi-Fi. `iw` and `rfkill` are the Wi-Fi tools that work on this machine.
