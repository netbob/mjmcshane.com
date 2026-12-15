---
layout: post
title: "Who's on Your Wi-Fi? Hunting Devices That Shouldn't Be There"
date: 2026-12-15 04:55:00 -0800
categories: [Tech]
tags: [networking, security, nmap, wifi, privacy]
author: netbob
---

I ran a scan of my own home network recently, mostly to see what would answer. A dozen devices did. I could name most of them. A few I couldn't. One turned out to be a camera.

It was my camera. But that's the point of the exercise: I didn't know that until I checked.

This is a Field Report about the audit, and a Guide to running your own. Total time: about ten minutes, most of it waiting on scans. One deliberate omission: I'm not publishing my device inventory. A list of exactly what's on someone's network, with addresses, is a gift to anyone probing it. The method is the story; the inventory stays home.

## Step 1: See who's home

From any Linux machine on the network — a Raspberry Pi is perfect — scan the subnet:

```
nmap -sn 192.168.1.0/24
```

(Adjust the subnet to yours; check with `ip addr` if unsure.)

That lists every live host. But it won't tell you *what* anything is, because without root privileges nmap can't read MAC addresses off ARP replies. You get IP addresses and latency, nothing more.

Two ways to get the MACs:

```
sudo nmap -sn 192.168.1.0/24
```

or, right after a scan:

```
ip neigh show
```

The second is my preference. It's instant, needs no privileges, and shows stale entries too — devices that were on the network recently but aren't answering right now. A laptop asleep at night still shows up. That's a feature: you want the full roster, not just who's awake.

## Step 2: The first three bytes name the maker

Every factory-assigned MAC address starts with an OUI — an Organizationally Unique Identifier the IEEE sells to manufacturers. The first three bytes name the company that registered the block. Look them up in the IEEE's public registry:

```
curl -s https://standards-oui.ieee.org/oui/oui.csv -o oui.csv
grep -i ",C4DBAD," oui.csv
```

That example returns **Ring LLC**. A Ring device is, by definition, a camera and a microphone. That's the kind of flag you're hunting: a dedicated camera brand on your network that you may or may not own.

The registry names whoever bought the block, which is often the chip maker rather than the brand on the box. That distinction is where the detective work lives. Patterns you'll meet:

- **Thermostat and appliance brands** registered under their parent companies — the name in the registry may be a holding company you've never heard of, not the logo on the wall.
- **Your ISP gateway** registered to whoever actually builds it, which is rarely the ISP.
- **Cellular module makers** (Quectel is the big one) — a device with cellular backup. Suspicious until identified; solar gateways, alarm panels, and some appliances legitimately have them.
- **Wi-Fi module makers** (Murata, Globalscale, Espressif) — their chips live inside other products. The OUI tells you it's an appliance or gadget; it doesn't tell you which one.
- **Apple, Intel, HP, Dell** — exactly what you'd expect: phones, laptop Wi-Fi cards, printers.

## Step 3: Randomized MACs are not intruders

Several entries will likely have no vendor at all. Check the second hex digit of the first byte: if it's 2, 6, A, or E, the address is locally administered — made up by software. Modern phones and tablets randomize their Wi-Fi MACs for privacy. Multiple randomized entries are not multiple intruders; that's your family's phones being phones.

## Step 4: Port-scan the unknowns

For devices the OUI can't name, a service scan identifies what a device *does*:

```
nmap -sV <ip-address>
```

What the results tend to mean:

- **A web server on 443 with everything else filtered** — a gateway or appliance with a local API. The server banner often names the software stack, which narrows it fast.
- **A minimal embedded web page on port 80** — a hand-rolled status page. Classic appliance behavior.
- **Zero open ports** — a pure client that only talks outbound to a cloud. Smart plugs, sensors, controllers live here. Port scanning can't identify these further.

For anything still anonymous, your router's device list often shows the hostname the device announced via DHCP, which usually names the product outright. And the oldest technique still works: unplug the suspect appliance and rescan.

## What you're actually looking for

Run this audit and you're checking for three things:

1. **Camera/mic brands you don't own** — Ring, Wyze, Blink, Eufy, Nest, Arlo. Their OUIs are registered under their own names. If one appears and you didn't buy it, you have a problem worth solving that day.
2. **Voice assistants you forgot** — Amazon and Google OUIs. A smart speaker in a guest room from two years ago is still listening.
3. **Cellular modules** — a device that can phone home without your Wi-Fi deserves identification even if it turns out to be your own equipment.

Everything else — thermostats, printers, appliances, phones — is just inventory. Write it down, keep it private. The value of the list is next year's scan: diff against the baseline and anything new stands out immediately.

## The verdict on my house

Every device accounted for. Exactly one camera, and it's mine. No voice assistants. The mystery modules were appliances doing appliance things. The scariest-looking entry — a cellular modem I didn't recognize — was my own equipment doing its job.

That's the best possible outcome, and I couldn't have claimed it before the scan. Your router already knows every device in your house. Ten minutes with nmap and the IEEE registry, and you'll know too.

---

*Commands verified on a Raspberry Pi (Debian, nmap 7.93), December 2026. The one OUI shown is a public registry example; no device addresses or inventory from the author's network are published.*
