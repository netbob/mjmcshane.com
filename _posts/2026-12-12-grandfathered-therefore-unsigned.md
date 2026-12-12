---
layout: post
title: "Grandfathered, Therefore Unsigned"
date: 2026-12-12 15:04:00 -0800
categories: [Tech]
tags: [email, dkim, microsoft, outlook, dns]
author: netbob
---

On December 8, an email I sent from mike@mjmcshane.com bounced. Gmail's error was `550-5.7.26`: neither SPF nor DKIM passed. The cause was my own doing — the domain's DNS still pointed at Runbox, a trial I was in the middle of abandoning, while I was sending through Microsoft. SPF authorized the wrong servers, and there was no DKIM signature to fall back on, because there never has been one. Two days later I flipped the DNS back to Microsoft values, sent a test, and Gmail accepted it. SPF passes. That is the whole of my authentication, and it is worth understanding why.

mjmcshane.com and techpointpro.com are grandfathered Outlook.com custom domains — a leftover from the Windows Live Domains era, closed to new signups over a decade ago and kept alive for the people who already had them. The mailboxes run on Microsoft's consumer platform, the same one behind outlook.com addresses. That platform has no DKIM administration. There is no portal where I can generate keys for my domain, no selector records Microsoft will honor, no switch to flip. DKIM admin — the Defender portal, per-domain keys, rotation controls — exists only in the Microsoft 365 business stack. The consumer platform was built for personal mail at domains Microsoft owns, so a key-admin surface for domains it doesn't own was never built. A free legacy feature in maintenance mode is not going to get one. There is also a less charitable reading: DKIM admin is exactly the kind of thing that nudges people toward a paid tenant, so there is no incentive to backport it.

My third domain proves the point by contrast. netbob.org lives at Migadu, and its mail is DKIM-signed without any drama. Same person, same Thunderbird, same DNS host. The difference is purely which platform holds the mailbox.

## The keys question

When I cleaned up the Runbox trial, I deleted the two DKIM selector CNAMEs Runbox had given me. That raised a fair question: if DKIM was previously set up, wouldn't re-adding the CNAME records reuse the pre-existing keys?

Yes — with one condition. The key pair lives on the sending provider's servers; the CNAME in DNS is just a pointer to where they publish the public half:

```
selector1._domainkey  →  selector1-mjmcshane-com._domainkey.<tenant>.onmicrosoft.com
selector2._domainkey  →  selector2-mjmcshane-com._domainkey.<tenant>.onmicrosoft.com
```

Delete the CNAME and re-add it later, and you reuse the same keys. Nothing regenerates. In a Microsoft 365 business tenant this works even through key rotation, because the CNAME targets stay fixed while Microsoft swaps the key material behind them.

The condition is that the same provider still holds the keys and is the one sending. The only DKIM keys ever created for mjmcshane.com were Runbox's. Microsoft never provisioned any. Re-adding the Runbox CNAMEs now would publish Runbox's public keys, but Microsoft sends the mail and doesn't hold Runbox's private keys, so no signature would ever be produced. Inert records. techpointpro.com is in the same boat: I checked its live DNS and found the same grandfathered pattern — a `pamx1.hotmail.com` MX, Microsoft SPF, no DKIM selectors, no DMARC. There is no pre-existing Microsoft key for either domain, because Microsoft never made one.

## The relay market

DKIM signing has to happen where the mail leaves, so a third party can't just hand you DNS records. Your outbound mail has to route through them. That product exists: outbound SMTP relays, also called smart hosts. Point Thunderbird's outgoing server for that identity at the relay, and they sign with your domain and deliver. Inbound mail still lands at Microsoft untouched, and Thunderbird still saves sent copies to the Microsoft Sent folder over IMAP. DNS-wise you add their DKIM record and an SPF include. I already have one foot in this world — my SPF record includes a relay for the contact form on this site:

```
v=spf1 include:hotmail.com include:spf.protection.outlook.com include:relay.mailchannels.net -all
```

The checked options that fit personal volume are almost embarrassingly cheap. SMTP2GO's free plan is 1,000 emails a month, 200 a day, no card and no expiry. DuoCircle is free to 1,000 a month and $4 a month beyond that, DKIM signing on every plan, running since 2014. iBlockSpam bundles an outbound relay with DKIM signing into its filtering plans at 500 messages per domain per month, aimed at self-hosted servers, scanners, and contact forms. For one person's mail, any of these is effectively unlimited, and two of them are free.

The catch is custody. The relay holds your domain's private key and sees every outbound message in plaintext. You are trading a Microsoft gap for a new party in the chain. There is a homebrew variant — sign locally on a Raspberry Pi, then relay on through Microsoft's authenticated submission so deliverability stays Microsoft's and the keys never leave the house. The signature survives only if Microsoft doesn't alter signed content. That is testable, and I decided to test it rather than wonder about it.

## Why nobody sells this to people like me

It is worth asking why there is no service aimed squarely at the grandfathered-domain crowd, because the gap is real and the fix is well understood. The answer is that the niche is served incidentally, and a purpose-built version is a hard business.

The killer competitor is not another relay. It is moving the mailbox. Migadu is $19 a year and solves DKIM and everything else in one move — I know, because that is where netbob.org lives. Anyone sophisticated enough to want DKIM can do that math. The addressable market is also shrinking: grandfathered Outlook.com domains are a closed, aging cohort, and every mainstream provider signs now, so the remaining unsigned senders are legacy hosting, on-premises Exchange, and devices — which is who the relay companies actually target. Add the trust problem (the natural customers are the least likely to hand a new vendor their domain key), the shared-IP reputation fight against spammers who love cheap relays, and DNS hand-holding as the real support cost, and the incumbents' free tiers look less like an opening and more like a moat.

My own rule for email, after the November Microsoft 365 outage, is the packet radio effect: never rely on any one platform, keep the address stable, treat the provider as a replaceable pipe. A signing relay fits that architecture on paper — one more replaceable pipe. Key custody cuts the other way. A pipe you can swap; a private key held by someone else is a relationship.

## The Pi signs its own mail

The key pair was generated on the Raspberry Pi 4 that already runs my Plex server and Powerwall logger. The private key never left it. The public half went into Cloudflare DNS as a TXT record under selector `pi1`. For submission credentials I registered my own app in Microsoft Entra — free, in a tenant I already had — set to accept personal Microsoft accounts with public client flows enabled. The consent screen asked for exactly two things: send email from the mailbox, and maintain access. No publisher verification, no hunting for a portal permission that the portal no longer lists; the scope is requested at sign-in and the account holder approves it.

Then the detour that taught me something about my own setup. Authentication succeeded, but submission was rejected: `554 SendAsDenied`, my main Microsoft account not allowed to send as mike@mjmcshane.com. I had consented with the account I assumed owned the mailbox. It doesn't. mike@mjmcshane.com is not an alias on that account — it is not in the alias list, and trying to add it returned "already taken." It is its own separate Microsoft account, a fossil of how Windows Live Domains provisioned addresses, with its own mailbox. Consenting with the right account fixed it in one step: authentication accepted, message accepted.

Gmail's verdict on the test message: SPF PASS, DKIM PASS with domain mjmcshane.com, DMARC PASS. Microsoft carried the Pi's signature through untouched.

The caveats are real. This signs mail submitted through the Pi; mail sent from a phone app or web Outlook still goes out SPF-only. The persistent version — a local signing relay on the Pi, Thunderbird pointed at it, token refresh handled — is machinery I now have to maintain, and a refresh token on a Pi is a credential to protect like any other. Microsoft could change its submission behavior tomorrow and break the signature, though a DKIM failure that falls back to SPF is the designed failure mode, not a bounce.

But the shape of it fits the packet radio rule. The mailbox stays where it is, free and grandfathered. The key lives in my house. The provider is still a replaceable pipe — it just turns out the pipe will carry a signature it didn't make, if you hand it one properly. Grandfathered, therefore unsigned was the platform's answer. It is not the only one.
