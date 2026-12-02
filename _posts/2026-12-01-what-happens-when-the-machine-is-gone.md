---
layout: post
title: "What Happens When the Machine Is Gone?"
date: 2026-12-01 07:00:00 -0800
categories: [Tech]
tags: [Email, Disaster Recovery, Privacy, Security]
author: netbob
---

A contractor spills a drink on a keyboard. A router dies. The machine that holds twenty years of mail won't boot. Those are the disasters I actually worry about — not a nation-state, not a Hollywood hack. A drink, a dead router, a local machine gone.

Microsoft 365 going down on November 12 was the dress rehearsal. Every address I own ran on Exchange Online, so every one of them was hit for more than twelve hours. The mail wasn't lost — senders retry, and the messages waited in queues — but I couldn't reach any of it. That outage is what turned a filing habit into an architecture question: what survives, and where does it live, when the thing I depend on is gone?

The answer I landed on has three layers, and each one does one job.

The front door is Cloudflare Email Routing. It takes the mail for my domains and forwards it to wherever the live mailbox is. It stores nothing — Cloudflare is not an email host, it has no mailboxes, and it can't replace a mailbox. That's the point. The front door is a stable address with a swappable backend, and because it holds no mail, there's nothing to lose if it changes. If Cloudflare itself ever became the next outage, the address is mine and the MX is a DNS change.

The live mailbox is one provider at a time — and now one domain off Microsoft, one still on it. netbob.org lives on Migadu, Micro plan, $19 a year, paid November 30. mjmcshane.com stays on Microsoft, a grandfathered Outlook.com custom domain that costs nothing. The split I first built — mjmcshane.com to Runbox, netbob.org to Migadu — proved out in a weekend: both domains verified Active, mail flowing both ways, DKIM signing. Then I reversed it, because the lure of free email vs paying for a year won out. mjmcshane.com was never on the paid Exchange plan — that plan was netbob.org's, and it cancels on expiration March 14, 2027 — so staying on Microsoft costs nothing and loses nothing. The Runbox trial ends about December 15 and gets cancelled, with the DNS rolled back to the Microsoft values from the pre-flip export.

So the honest shape is this: one domain is off Microsoft, one is on it by choice, and the real protection is the third layer, not the split. Migadu is explicit that it offers no SLA on its standard plans, and that's fine for netbob.org, because email is asynchronous and senders retry for up to 48 hours: an outage there delays mail rather than losing it. techpointpro.com stays on Microsoft — it was my consulting business, it isn't essential, and I'll empty its folders.

The price is part of the point. $19 a year for the one domain that moved, nothing for the one that didn't. The move was never about saving money. It's about not having all three domains on the one provider that just failed for twelve hours — and about the archive, which is where the disasters are actually answered.

The archive is local, and this is the layer the disasters are actually about. The modern equivalent of my old Lotus Notes .nsf files is a format called Maildir, where each message is its own file in a directory tree. The .pst exports from November 13 are 25.8 gigabytes across four accounts, and the conversion is done for all three: readpst pulls a .pst apart into mbox files, mb2md turns those into Maildir, and the counts match at every step. outlook.com came out at Inbox 48,151 and Sent 6,538; netbob.org at Inbox 405 and Sent 22; techpointpro.com at Inbox 2,679 and Sent 1,946 — exactly the mailbox counts. Attachments travel inside the message itself, so the documents I filed as attachments are preserved.

The archive lives in three places, because one copy is not a backup. The working copy is on the Dell. A second copy goes on the Pi 4, which has a 1-terabyte drive. A third copy goes on each of two 4-terabyte Western Digital Elements USB drives — and one of those drives stays disconnected, or off-site, because copies in the same place as the machine that made them are not a backup. That's the 3-2-1 shape, and it's the same move I made with the .nsf files: Backup_01.nsf through Backup_50.nsf, a file I controlled, taken with me when I left Toshiba. Eighteen years later I still have them, because they were in a file I owned.

So run the three disasters through it.

The router dies. Nothing I own can reach the internet, and neither can the contact form or the mailbox. But nothing is lost: senders retry, Migadu holds the new mail for netbob.org, Microsoft holds it for mjmcshane.com, and the local Maildir is still on the Dell, readable offline. When the router is replaced, the mail is waiting. The outage is an inconvenience, not a loss.

A contractor spills a drink on the keyboard and the Dell is gone. The mail on the Dell is gone with it — but the mail isn't only on the Dell. The Pi has a copy, the USB drives have copies, and the live mailboxes still hold the recent mail. A replacement machine, Thunderbird pointed at the archive, and the filing cabinet is back. The part that would have been catastrophic in the old shape — twenty years of mail living only on Exchange and on one Dell — is the part that no longer exists.

Microsoft goes down again. Here is the honest version: mjmcshane.com would be unreachable, because it still lives on Microsoft — that was my choice, for free. But netbob.org keeps working, the archive is local and readable offline, and nothing is lost. The November 12 shape — one provider holding all my mail, all of it unreachable at once, with no local copy — is gone, because one domain is independent and the archive is mine.

One provider goes down. Only the domains on that provider are affected, the other keeps working, and senders retry the affected one. That's what the split buys: not perfection, but a failure that is small and bounded instead of total.

The habit is changing underneath all of this. Documents go in a real store now, not in an email to myself. Email goes back to being what it was always best at: moving messages. The live mailbox is a transit point — mail arrives, gets pulled down locally, and leaves the server. The server holds days or weeks of mail, not years. That's why storage stopped constraining the provider choice: a 5-gigabyte Migadu Micro is plenty for a mailbox that is a pipe, not a store. Thunderbird is the client for both — it talks IMAP straight to Migadu and to Microsoft, no middleman — and Mutt reads the Maildir archive directly from the command line. The division of labor is settled: read in Mutt or Thunderbird, send and manage folders in Thunderbird, and mbsync is the one that moves mail from the server to local.

The unglamorous step comes first, and it still does: get a second copy of those .pst files off the Dell before any server deletes. That copy gates the delete, not the move itself — the mail already moved, and it stays readable in Outlook until the delete runs. Once the archive is in more than one place, the rest follows: finish the pull-and-delete so the local Maildir is the system of record, and put Cloudflare in front as the disaster stop point. A drink on a keyboard should cost me a keyboard.
