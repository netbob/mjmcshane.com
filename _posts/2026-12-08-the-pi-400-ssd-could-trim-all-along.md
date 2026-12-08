---
layout: post
title: "The Pi 400's SSD Could TRIM All Along"
date: 2026-12-08 01:30:00 -0800
categories: [Tech]
tags: [raspberry-pi, pi-400, ssd, trim, linux, asmedia]
author: netbob
---

The Pi 400's SSD had a boot "sector error" that turned out to be the USB-SATA bridge rejecting a TRIM command. I turned discards off — masked the timer, pulled `discard` from fstab, pinned the block layer to zero — and the machine settled down. Case closed, or so I thought.

Then the Pi 4, with the same bridge chip ID and the same firmware, trimmed just fine. Same ASMedia 174c:55aa, same bcdDevice 1.00. One trims, one doesn't. That didn't add up.

The answer is that the Pi 400's bridge can do UNMAP. It just doesn't tell the kernel it can.

The bridge doesn't populate the VPD page that reports the maximum unmap size. So when the kernel probes the disk, it sees no UNMAP capability advertised, defaults the provisioning mode to disabled, and `lsblk --discard` reads 0B. `fstrim` then says "not supported" — not because the bridge refused, but because the kernel never asked. The bridge was never given the chance.

The fix is to tell the kernel to use UNMAP anyway:

```
echo unmap | sudo tee /sys/block/sda/device/scsi_disk/*/provisioning_mode
sudo fstrim -v /
```

It runs clean. The bridge does the UNMAP, the SSD trims, no errors. The hardware was fine. The advertisement was missing.

Making it stick takes two more pieces. A udev rule sets provisioning mode to unmap whenever the ASMedia adapter appears:

```
ACTION=="add|change", ATTRS{idVendor}=="174c", ATTRS{idProduct}=="55aa", SUBSYSTEM=="scsi_disk", ATTR{provisioning_mode}="unmap"
```

But the root drive is detected in initramfs, before that rule exists on the root filesystem, so the rule never fires for it at boot. A small systemd oneshot re-triggers udev for the disk after boot, so the rule applies. Then unmasking `fstrim.timer` gives you the weekly trim.

`lsblk --discard` still reads 0B afterward. That's expected. The bridge still doesn't report a maximum unmap size, and it never will. Once provisioning mode is unmap, the kernel uses a safe internal chunk size, and the 0B is just the bridge not advertising a number it was never going to advertise. Ignore it.

The lessons:

1. A missing capability in the kernel's view isn't the same as a missing capability in the hardware. Check what the kernel was told before you conclude the hardware can't do it.
2. `DISC-MAX 0B` doesn't mean "no TRIM." It can mean "the device didn't report a limit." The real test is whether forcing the mode works.
3. A udev rule that only fires on device add won't help a root disk that's already there by the time the rule exists. You need something at boot to re-trigger it.

The full procedure — the commands, the udev rule, the systemd service, and the verification — is in the guide.

## The guide

[Pi 400 SSD TRIM setup guide](/assets/downloads/pi400-trim/pi400-ssd-trim-setup.md) — the complete Pi 400 procedure, as a downloadable file.

[Pi 400 & Pi 4 8GB SSD TRIM setup guide](/assets/downloads/pi400-trim/rpi-ssd-trim-setup.md) — the comparison guide covering both systems, as a downloadable file.
