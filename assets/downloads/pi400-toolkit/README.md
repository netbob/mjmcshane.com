# Pi 400 toolkit

A USB-stick toolkit for the next time the Pi 400 (netbob-bench) comes back
from an upgrade with no network. Copy this whole folder onto a USB stick and
keep the stick with the bench.

## What's in here

- `linux-firmware-raspi_12-0ubuntu1.1_arm64.deb` — the exact firmware package
  that fixed the Wi-Fi on Dec 7, 2026. The Pi 400's chip is a BCM43456 and
  wants `brcmfmac43456-sdio`; a bad upgrade can leave the wrong 43455 variant
  in place. With no network you cannot `apt-get` this, so the `.deb` lives
  here. Install it with `sudo dpkg -i` (see the cheat sheet), then reload
  `brcmfmac` and `sudo netplan apply`.
- `RECOVERY-CHEATSHEET.md` — the recovery steps for a missing `wlan0` and
  for the boot "sector error" that is really the USB-SATA bridge rejecting
  TRIM. Work through the checks in order.
- `diagnose-wifi.sh` — prints the state that matters when Wi-Fi is gone
  (`wlan0`, the `brcmfmac` lines from `dmesg`, the firmware files on disk,
  `rfkill`, `iw`, netplan, and the clock). It only prints; it changes
  nothing. Run it with `bash diagnose-wifi.sh`.

## One thing to do now, while the network works

Install the utility set on the Pi 400 so the diagnostic tools are already
there before the next outage:

```
sudo apt update && sudo apt install -y rfkill iw net-tools htop tmux git build-essential picocom i2c-tools usbutils pciutils dnsutils bluez curl wget
```

## A note on nmcli

`nmcli` is not in this toolkit on purpose. It belongs to NetworkManager,
which this Pi does not run — networking here is netplan plus
systemd-networkd, and installing NetworkManager alone would not take over
Wi-Fi. `iw` and `rfkill` are the Wi-Fi tools that work on this machine.
