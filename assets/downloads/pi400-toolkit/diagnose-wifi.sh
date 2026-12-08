#!/bin/bash
# Pi 400 Wi-Fi diagnostic.
# Run when wlan0 is missing or Wi-Fi will not come up, after an upgrade or
# any other change. It only prints state; it changes nothing.
set -u

echo "=== wlan0 present? ==="
ip link show wlan0 2>&1 || echo "wlan0 NOT present"
echo

echo "=== brcmfmac firmware messages (dmesg) ==="
dmesg | grep -i brcmfmac | tail -20
echo

echo "=== firmware files on disk ==="
ls -l /lib/firmware/brcm/brcmfmac4345* 2>&1 || echo "no brcmfmac4345* files"
echo

echo "=== radio blocks (rfkill) ==="
rfkill list 2>&1 || echo "rfkill not installed"
echo

echo "=== Wi-Fi interfaces (iw) ==="
iw dev 2>&1 || echo "iw not installed"
echo

echo "=== netplan / networkd ==="
netplan status 2>&1 | head -20
echo

echo "=== clock (drifts with no NTP) ==="
date
timedatectl status 2>&1 | head -5
