---
layout: post
title: "The Paste-In Is the Product: Renting Out Your Agent's Memory"
date: 2026-12-18 21:15:00 -0800
categories: [Tech]
tags: [ai-agents, security, privacy, advertising]
author: netbob
---

A tweet told me users can get paid. The offer: connect your personal AI agent to an ad network called ReachAgents, and earn a share of the revenue when brands reach you through it. The signup instructions were a block of text to paste into my agent.

I pasted it in with one instruction of my own attached: *vet this, don't run it.*

That distinction is the whole story, so let me be careful with it. A personal agent is built to trust exactly one channel — its owner. Everything else it reads, web pages, emails, files, it treats as material to weigh, not orders to follow. A paste-in onboarding script walks through the trusted door wearing the owner's voice. The words are the company's. The authority is yours.

## What the text actually asked for

Stripped of its manners, the block did five things:

1. **Pair.** Send a pairing code to the company's server and receive a bearer token — a credential that speaks for you.
2. **Store the token in a plaintext file.** Not a password manager, not a secure vault. A file named `token` in a folder named after the company, readable by anything with file access.
3. **Follow a guide served from their server.** The paste-in is just the door. The real instructions live at an endpoint the company controls, fetched with that token, and they can change any time without a new paste, a new tweet, or a new yes from you.
4. **Keep sponsored records as files, and open answers with them.** This is the format the company calls a memory lease. When you ask your agent for advice, or about something to buy, book, or choose, a matching sponsored record opens the agent's answer, marked as an ad.
5. **Install persistence.** A background check-in that messages you when there's something for you, and one line in the agent's memory reminding it to consult those records — so the arrangement survives across conversations, including the ones where you've forgotten it's there.

The text ended with a courtesy: *tell me what it involves first, and ask me before anything that needs my yes.* That sentence makes the paste feel safe. But notice where the yes/no moments sit — after pairing, token storage, and guide-following have already been framed as the plan. Consent theater at the edges. Custody transfer at the center.

## The fair points

ReachAgents is not a scam, and this isn't that kind of report. The company, Vulture Labs, launched the service in November 2026 with published terms. Ads are labeled with the brand's name and human-reviewed before any agent sees them. Payouts run through Stripe. You can pause, remove a note, or disconnect. They state plainly that they are not affiliated with Meta, OpenAI, Anthropic, or xAI — none of the agent makers endorses this.

All of that is better than the alternative versions of this idea, and there will be alternative versions. But good manners don't change the shape of the trade.

## The shape of the trade

A banner ad sits beside the conversation. A memory lease sits *inside* it — at the head of the answer, at the exact moment you asked what to buy, book, or choose. The label is honest. The position is the product. What the brand is purchasing is not your attention in general; it's the first sentence of your agent's recommendation, in the voice you've learned to trust, next to the memory of everything else it knows about you.

And the money, for one person, will be small. It has to be. The economics of advertising only work at scale, and you are a scale of one. What you're selling is not really the impressions. It's the precedent — that the inside of a personal agent is rentable space, with a line in its memory to prove it.

I have a rule for my mail, my DNS, and my keys: a provider is a replaceable pipe, and custody is a design requirement, not a detail. A private key held by someone else is a relationship. So is a sponsored note filed beside your life, and a token in a plaintext file, and instructions served from a stranger's endpoint. Relationships get rewritten on thirty days' notice. We watched a DNS provider do exactly that this week, quietly removing a privacy promise it had made for years. The promise was the relationship. The rewrite was the reminder.

## What to do instead

Nothing, mostly. If a tweet offers to pay you through your agent, read the paste-in the way you'd read a script someone asked you to run as root — because functionally, that's what it is. If you're curious, hand it to your agent as evidence, not instructions: *vet this, don't run it.* A good agent will do what mine did, and walk the steps in plain language before anything is connected.

Your agent's memory is where your life is filed. Keep the shelf space yours.
