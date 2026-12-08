---
layout: post
title: "The Release Upgrade That Borked My Pi 400"
date: 2026-12-07 20:30:00 -0800
categories: [Tech]
tags: [Raspberry Pi, Ubuntu, Wi-Fi, Troubleshooting]
author: netbob
---

The Pi 400 is my bench machine — the one the 65C02 breadboard computer lives on. On December 6 I ran a release upgrade on it. When it came back, it had no Wi-Fi, and the boot log was full of sector errors. Two problems. Two different causes. One lesson I keep re-learning: read what the machine is actually saying before you decide what's broken.

## The Wi-Fi that vanished

After the upgrade, `wlan0` was gone. Not down, not misconfigured — not enumerated at all.

`dmesg` showed the `brcmfmac` driver trying to load firmware. The file on disk was `brcmfmac43455-sdio.bin`. The chip in the Pi 400 is a BCM43456. It wants `brcmfmac43456-sdio`.

The upgrade had decompressed the wrong variant in place. The driver wasn't blind; it was being handed the wrong file. I'd first blamed the loader. That was wrong, and the chip ID proved it.

The fix, since the machine had no network and couldn't `apt-get` anything: get the right package onto a USB stick from another machine, mount it by hand (it didn't auto-mount), and install it directly.

```
sudo dpkg -i linux-firmware-raspi_12-0ubuntu1.1_arm64.deb
sudo modprobe -r brcmfmac && sudo modprobe brcmfmac
sudo netplan apply
```

`wlan0` came back, Wi-Fi connected, and the clock — which had drifted about 33 hours with no NTP — corrected itself. A large `apt` upgrade then ran cleanly, initramfs and all.

The package, for anyone in the same hole: `linux-firmware-raspi_12-0ubuntu1.1_arm64.deb`, from `ports.ubuntu.com`.

Ubuntu then offered release 26.04.1 LTS via `do-release-upgrade`. I declined. The machine I just fixed does not get another release upgrade the same day.

## The sector error that wasn't

The boot log also showed a sector error. It looked like a dying drive.

It wasn't. The drive sits behind a USB-SATA bridge that doesn't support TRIM. The filesystem was issuing SCSI UNMAP commands; the bridge rejected them with "Illegal Request / Invalid command operation code." The drive was fine. The command was the problem.

The evidence was in the sense data: the CDB was a single-range UNMAP, and the rejection was about the operation code, not the media. A bad sector says something else entirely.

The fixes: mask `fstrim.timer`, remove `discard` from `/etc/fstab`, remount with `nodiscard`, and a udev rule pinning `discard_max_bytes` to 0. A live `sudo fstrim -v /` confirmed discards are blocked — "the discard operation is not supported."

One UNMAP still slips through at about 33 seconds into each boot. The issuer is unidentified. I've closed the thread and I'm keeping an eye on it. It's harmless, and chasing it further (blktrace) isn't worth it right now.

## The lessons

1. A release upgrade can install the wrong firmware variant for your exact chip. The symptom looks like a driver or hardware failure. Check the chip ID against the firmware filename before you blame anything else.
2. A scary kernel message is a claim, not a verdict. Read the CDB and the sense data. A UNMAP rejection is not a bad sector.
3. When the network is dead, you can't fetch the fix. Keep a way to get a `.deb` onto the machine — a USB stick, a second machine — before you need it.
4. Don't trust your first diagnosis. I blamed the loader; the chip ID said otherwise. Own the correction.
5. Let a fixed machine settle. Decline the next upgrade offer until the one you just did has proven itself.

## Epilogue

The Pi 400 is now `netbob-bench` — renamed, on Tailscale, and the bench machine again, with a 15.6-inch panel on the way so I don't have to SSH into it. The borking cost an evening. The recovery taught me more than the upgrade did.

## The toolkit

I put the recovery pieces from this post in one place, so the next time it happens I am not starting from scratch:

- [Recovery cheat sheet](/assets/downloads/pi400-toolkit/RECOVERY-CHEATSHEET.md) — the checks and fixes for a missing `wlan0` and for the boot "sector error".
- [Wi-Fi diagnostic script](/assets/downloads/pi400-toolkit/diagnose-wifi.sh) — prints the state that matters when Wi-Fi is gone. It only prints; it changes nothing.
- [Toolkit README](/assets/downloads/pi400-toolkit/README.md) — what is in the kit and why `nmcli` is not in it.
- [linux-firmware-raspi_12-0ubuntu1.1_arm64.deb](https://ports.ubuntu.com/ubuntu-ports/pool/restricted/l/linux-firmware-raspi/linux-firmware-raspi_12-0ubuntu1.1_arm64.deb) — the firmware package itself, from Ubuntu Ports. Copy it onto a USB stick *before* you need it; with no network you cannot fetch it.
