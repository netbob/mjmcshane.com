---
layout: post
title: "What It Would Actually Take to Break Bitcoin"
date: 2026-12-03 07:00:00 -0800
categories: [Tech]
tags: [Bitcoin, Quantum Computing, Cryptography, Security]
author: netbob
---

On December 3, Bitcoin fell about 12–14% in a day, to roughly $50,800 — its lowest price since August 2024, and below the average price at which every coin last moved (about $52,860). About $200 billion came off the crypto market in 24 hours, and more than $1 billion in leveraged long positions were liquidated. A one-day fall that size has happened in only 20 of 4,459 daily closes since September 2014 — the company it keeps is Covid, Celsius, and FTX.

The trigger was a chain of warnings about encryption. The question I want to answer is the one the market didn't stop to ask: what would it actually take?

## What was actually said

The chain has four links, and each one matters less than the last one made it sound.

**November 30.** Anthropic published four theoretical papers on lattice cryptography — the mathematics behind NIST's new post-quantum standards. The main paper is 283 pages, machine-checked in Lean 4, and its own words carry the qualifier the headlines dropped: the algorithms are "galactic," and "not practical for the parameter sets of ML-KEM and ML-DSA." The Cryptography Incident Review Group — 21 cryptographers including Dan Boneh and Yael Tauman Kalai — put a number on it: even 2¹⁰⁰⁰ quantum operations would fall "far short" of breaking the smallest parameter sets. The papers attack lattice cryptography. Bitcoin uses no lattice mathematics at all.

**December 2.** The NSA issued an advisory telling owners and operators of national security systems to "immediately accelerate" their move to post-quantum cryptography, citing recent discoveries that AI companies had privately disclosed to the government. No company, discovery, or algorithm was named. The same day, a joint statement from the NSA, CISA, and the White House Office of the National Cyber Director said the advances "do not present an immediate and widespread threat." Eight tech companies, including Anthropic, Cloudflare, and OpenAI, backed the guidance.

**December 2, late night.** Cloudflare CEO Matthew Prince posted on X: "Do not ignore this. Do not underestimate it. Yes, we were briefed on something. Yes, it's a big deal." Asked which systems were affected, he replied: "Assume anything that uses RSA or Elliptic Curve cryptography." Bitcoin's signatures are elliptic-curve cryptography. That single reply is the link that turned a government advisory into a Bitcoin sell-off. The NSA itself never mentioned Bitcoin and never named elliptic-curve cryptography as affected. Prince later deleted a reply — "There are things worse than that" — and softened his message: "We're not doomed… but this is no longer a drill." What Cloudflare was briefed on, and by whom, is still undisclosed.

So the honest version of the trigger: a theoretical result about lattice cryptography, a government advisory about migrating national-security systems, and one CEO's post. Nothing published demonstrates a break of Bitcoin. As CoinShares' James Butterfill put it: "There has been no demonstrated attack that compromises Bitcoin, nor any evidence that its cryptographic security has suddenly failed. The price dump treated a longer-term engineering problem as an immediate threat."

## The wargame, part one: what breaking it takes

Bitcoin signs with ECDSA — and since Taproot, Schnorr — on the secp256k1 curve, a 256-bit elliptic curve. Shor's algorithm, from 1994, can derive a private key from a public key in polynomial time, *if* run on a large fault-tolerant quantum computer. The question is how large, and the answer has been falling fast — which is itself part of the story.

The estimates, in order:

- **2017, Roetteler et al. (Microsoft Research):** 2,330 logical qubits to break a 256-bit elliptic-curve key. Logical qubits are the error-corrected kind; a physical qubit is the raw hardware, and it takes hundreds to thousands of physical qubits to make one logical qubit at today's error rates.
- **2022, Webber et al.:** 13 million physical qubits to break it in one day — or 317 million to do it in one hour — assuming a 0.1% error rate and a one-microsecond code cycle.
- **2023, Litinski (PsiQuantum):** roughly 6.9 to 9.4 million physical qubits.
- **March 2026, Babbush et al. (Google Quantum AI, with UC Berkeley, the Ethereum Foundation, and Stanford):** fewer than 1,200 logical qubits, fewer than 500,000 physical qubits — and minutes, not days. Eighteen to 23 minutes unprimed; about 9 to 12 minutes "primed," where half the work is done in advance and finished once the key is revealed, with about a 41% chance of beating a 10-minute block.

That is roughly a 20× fall in three years, driven by better circuits and arithmetic, not by better hardware. A July 2026 benchmark cut the cost of one critical step by 86%. Treat every figure as conditional on its assumptions — error rate, cycle time, connectivity, and how long the attacker can wait change the answer by orders of magnitude.

The time window matters as much as the qubit count. If a public key is already sitting on the blockchain — and about a third of all bitcoin is in that position — the attacker has no deadline; days or a month is fine. But if the key is only revealed when the owner broadcasts a spend, the attacker has to finish inside the confirmation window, about 10 minutes on average. That is the fast-clock versus slow-clock distinction: a superconducting machine might do the on-spend attack; a slower ion-trap or neutral-atom machine, even a large one, could only attack keys already at rest. Which coins are at rest, and which are not, decides who is actually exposed — more on that below.

For comparison, RSA-2048 — the standard everything else uses — took 20 million physical qubits and 8 hours in the classic 2019 estimate (Gidney and Ekerå), and under a million in under a week in Gidney's May 2025 update. On 2017 circuits, elliptic-curve cryptography looked like the easier target; on 2025–26 circuits, the ranking has flipped back and forth and is not settled. What is settled is that both need on the order of a thousand logical qubits — the same scale of machine.

## The wargame, part two: where the hardware is

The largest gate-model quantum computers in late 2026:

- IBM's Condor, 1,121 physical qubits (a scaling demo, not the production workhorse).
- Google's Willow, 105 qubits — the important one, because in December 2024 it demonstrated the first below-threshold error correction: the logical error rate fell as the code grew, and one logical qubit lived about twice as long as its best physical qubit.
- Quantinuum's Helios, 98 trapped-ion qubits, with the highest two-qubit fidelity in service.
- IonQ's Tempo, 64 qubits.

The logical-qubit count is where the counting gets slippery, and it is worth being exact about it, because this is where the gap lives. Dozens of logical qubits have been *encoded*. Single-digit numbers have been error-corrected without discarding failed runs. Google's Willow demonstrated exactly one logical qubit, properly error-corrected. The most generous counting gives about a hundred logical qubits; the strict counting gives single digits. Either way, about 1,200 are needed to break secp256k1.

So the gap, even against the most aggressive 2026 estimate of under 500,000 physical qubits, is roughly 400 to 500× today's largest chips. Against the conservative 13-million estimate for a one-day attack, it is roughly 10,000×. And the gap is not just raw qubits — it is fault-tolerant scale. No machine has run Shor's algorithm at any cryptographically relevant size. The largest public demonstrations are on toy-sized keys, hundreds of bits short of Bitcoin's 256.

The roadmaps, for what they are worth — and a roadmap is a promise, not a result:

- IBM's Starling, about 200 logical qubits, planned for 2029. Even if it arrives on time, that is six times short of the 1,200 needed. Blue Jay, 2,000 logical qubits, 2033 and later, is the first vendor system that would in principle be in range.
- Google's roadmap aims at roughly a million physical qubits around 2029, with milestones three through six still unmet.
- Microsoft's topological route, PsiQuantum's photonic route, IonQ's trapped-ion route — all converge on "hundreds of logical qubits around 2029" in published plans.

No vendor has a credible demonstrated path to 1,200 logical qubits before about 2030.

## The wargame, part three: which coins are actually at risk

The rule is simple: a quantum attacker needs your public key. Bitcoin addresses hide it — until they don't.

- **Pay-to-public-key (P2PK), 2009–2010, including coinbase rewards:** the public key is permanently in the output script. Highest risk, unlimited time for the attacker. More than 1.7 million bitcoin sits here, including roughly 1.0 to 1.1 million attributed to Satoshi, unmoved for over 15 years.
- **Taproot (P2TR, since 2021):** the public key is directly in the output, by design. Exposed at rest.
- **Reused addresses:** spend from an address once and the public key is revealed; whatever balance stays behind is exposed at rest. This is the largest *operational* exposure.
- **Pay-to-public-key-hash (P2PKH), the legacy `1…` addresses, never spent from:** only the *hash* of the public key is on-chain, and Shor's algorithm cannot invert a hash. These coins are safe until spent — and then only inside the roughly 10-minute window while the transaction waits for confirmation.

Add it up and the estimates cluster at about a third of the supply — 6.0 to 7.2 million bitcoin depending on method and date — of which about 2.3 million is irreducibly dormant or lost, coins whose keys are gone and can never migrate. Glassnode's breakdown: about 1.92 million structural exposure (Satoshi, other early-era coins, Taproot) plus about 4.12 million operational exposure, mostly address reuse. The number has been drifting up through 2026, mainly on Taproot adoption and reuse.

Satoshi's coins deserve a sentence of their own. About a million bitcoin, in P2PK outputs with permanently visible keys, unmoved for over 15 years. If the keys are lost — generally assumed — they cannot be migrated, and they would be the first target of an at-rest attack. A sudden move of those coins would itself be the market's tripwire. On the morning of December 3, sixteen Satoshi-era mining rewards — 800 bitcoin — moved after 17 years of dormancy. That is 0.004% of the supply, and there is no proof any of it was sold. But it shows the tripwire works: the chain is public, and everyone is watching.

## When, if ever

Nobody will give you a single year with confidence, and anyone who does is selling certainty. Here is the range of serious opinion:

- The Global Risk Institute's Quantum Threat Timeline Report 2025 (Mosca and Piani, 26 experts, March 2026) asks for the probability of a machine that can factor RSA-2048 in under 24 hours. Within 10 years: 28–49%. Within 15 years: 51–70%. Within 20 years: 92% of experts put it at 50% or better.
- A Monte Carlo study (Gershteyn and Alber, June 2026) that folds hardware scaling, falling resource estimates, and expert surveys into one distribution: about 1-in-6 by 2035, about 30% by 2040, about 60% by 2050. Expert surveys centre around 2038–2040; bottom-up hardware models centre around 2052. That ten-year gap between the two methods *is* the disagreement.
- The outliers: Blockstream's Adam Back puts a real threat 20 to 40 years out; one industry "doom clock" names March 2028 as an early possible window, which is not a consensus view.

What drives the disagreement: whether the resource estimates keep falling (they have, about 20× in three years) or plateau; whether new error-correction codes cut the overhead tenfold or prove unbuildable at scale; and whether progress is public or classified — a cryptographically relevant machine would plausibly appear inside a classified programme years before any announcement.

## The fix, and the hard part

There are real proposals, and none of them is activated, and there is no agreed roadmap as of December 2026. That is the part the market should have been pricing.

**BIP-360** (Hunter Beast, Ethan Heilman, Isabel Foxen Duke; merged as a draft February 2026) creates a new output type, Pay-to-Merkle-Root, with `bc1z…` addresses. It takes Taproot's script tree and removes the quantum-vulnerable key-path spend, so no classical public key is ever exposed while funds sit unspent. It deploys as a soft fork, like SegWit and Taproot, and migration is voluntary — users move funds at their own pace. It does *not* by itself add a post-quantum signature; that is step one, and the signature scheme comes later. The candidates are the NIST standards: ML-DSA (a 2,420-byte signature), Falcon-512 (666 bytes), SLH-DSA (7,856 bytes) — against 64 bytes for Schnorr today. That size is the throughput problem: ML-DSA would cut capacity to roughly 84 transactions per block, a 97% loss.

**BIP-361** (Jameson Lopp and five co-authors; draft, April 2026) is the migration plan with teeth. Phase A, about three years after activation: no new sends *to* quantum-vulnerable address types. Phase B, about five years after activation, a well-publicized flag day: legacy ECDSA and Schnorr signatures stop verifying, and unmigrated coins are frozen. Phase C, still under research: a zero-knowledge-proof rescue for holders who still have their seed phrase. Lopp wrote it, in his words, because he likes the alternative even less. Critics call it confiscation by consensus; supporters say a silent quantum drain-and-dump is worse. It cannot deploy until a post-quantum signature proposal exists.

**SHRINCS** (Blockstream Research, Jonas Nick and Mikhail Kudinov) takes a different route: a hash-based signature whose security rests only on SHA-256 — the same hash Bitcoin already relies on for mining and addresses — so it needs no new mathematical assumptions, which matters now that Anthropic's work has lowered confidence in lattice schemes. Its signatures are 548 bytes at smallest (the August 2026 draft; an earlier design was 324 bytes), against about 1,750 transactions per block versus 84 for ML-DSA and about 4,200 today. It is, in its authors' own words, "prototype cryptography, still in need of peer review," and it needs a soft fork for mainnet. It has run on the Liquid sidechain since March 2026.

How long would migration take? BIP-360 co-author Ethan Heilman estimated about seven years for a full migration if started immediately — and it has not started. Lopp has warned it could take close to a decade. The mechanical floor is about 76 days of full blocks just to move every exposed output, and that is the floor, not the coordination time. Blockstream's Jonas Nick expects a concrete proposal in 2026 letting users move to quantum-resistant addresses.

Then there is the question nobody has a clean answer for: the coins that can never move. Three options, and each one is ugly in a different way. Do nothing, and whoever builds the first capable machine takes roughly 2.3 million dormant bitcoin — including Satoshi's — and can sell them. Freeze them, as BIP-361's Phase B does, and the attacker gets nothing, but owners who miss the deadline — or are dead, or lost their keys — lose everything. Or throttle them, as Hunter Beast's "Hourglass" proposes: old P2PK coins can move, but only about one bitcoin per block, so theft is possible but slow enough for the market to absorb. The debate is philosophical as much as technical — property rights and immutability, not just cryptography — and there is no consensus.

There is also a stopgap that needs no fork at all. StarkWare's Quantum-Safe Bitcoin and Fireblocks' Post-Quantum Bitcoin, released December 1, lock a single UTXO behind a hash-based puzzle that works under today's rules. The cost of the computation behind it fell from about $320 in August to about $66 in September to about $3 in December — but that is compute only, before network fees, the code is unaudited research, the transactions are non-standard and must go direct to a miner, and it cannot protect a public key that is already exposed. It protects a fresh UTXO going forward. Fireblocks itself calls a soft fork adding post-quantum signatures the best long-term fix.

## The one thing people get wrong

"Harvest now, decrypt later" is the threat model behind the NSA's urgency, and it largely does not apply to Bitcoin — and the distinction is the single most clarifying point in the whole episode.

The model works on encrypted communications: an adversary records traffic it cannot read today and decrypts it years later, once the machine exists. It works because the data has to stay secret for a long time. The NSA's warning is primarily about this.

Nothing on the Bitcoin blockchain is encrypted. Every transaction, amount, and revealed public key is already public by design. There is no ciphertext to harvest and no secret message waiting to be decrypted. As Swan Bitcoin's Cory Klippsten put it: "You can already read a Bitcoin payment from 2009. The question for a Bitcoin holder is whether somebody can forge the signature to spend your coins."

Bitcoin's threat is forgery, not decryption — and forgery only pays off at the moment the machine exists, not retroactively. The timing consequence is real: encrypted-data owners must migrate *years before* a capable machine arrives, because data sent today is already compromised in advance. Bitcoin holders with unspent, hash-hidden coins need a working post-quantum signature scheme *by the time* the machine arrives — plus the roughly seven-year migration lead time, which is why the debate is about starting now, not about data already lost. Privacy chains that encrypt recipients and amounts on-chain are the exception; they *are* exposed to the harvest model.

## The honest version

So what actually happened on December 3? A theoretical result about lattice cryptography, a government advisory about migrating national-security systems, and one CEO's post were read by a fearful market as "Bitcoin's encryption is broken." Nothing published substantiates that. The cryptographer Nadim Kobeissi said it plainly: "None of this precludes the possibility of an undisclosed advance against 256-bit curves. But nothing published today substantiates that conclusion." That undisclosed briefing is the central unresolved fact, and until a named source publishes, every "elliptic-curve cryptography is broken" claim is unverified rumour.

The real story is slower and less cinematic. The paper cost of breaking Bitcoin has fallen about 20× in three years, and the hardware is still roughly 400 to 500× short of even the most aggressive estimate — a gap measured in fault-tolerant scale, not in press releases. About a third of the supply sits behind exposed public keys, and about 2.3 million bitcoin can never move at all. The fixes exist on paper — BIP-360, BIP-361, SHRINCS — but none is activated, none has an agreed roadmap, and a full migration would take on the order of seven years from a starting gun that has not been fired. As Butterfill put it, "the difficult part is therefore likely to be governance and migration rather than an absence of technical solutions."

That is the thing to watch. Not the price on a panic day — the price will do what prices do — but three quieter signals: whether Satoshi's coins ever move, whether BIP-360 or its successor gets activated, and whether any vendor or government ever demonstrates a machine with a thousand logical qubits. Until one of those happens, Bitcoin is not broken. It is, as 21shares put it, a deep-tech investment whose value depends on solving hard technical problems — and this one has a deadline nobody can name, a fix nobody has agreed on, and a clock that is already running.

## Sources

- Babbush et al., Google Quantum AI, "Securing Elliptic Curve Cryptocurrencies against Quantum Vulnerabilities," arXiv:2603.28846, March 2026 — https://arxiv.org/abs/2603.28846v2
- Roetteler, Naehrig, Svore & Lauter, "Quantum resource estimates for computing elliptic curve discrete logarithms," ASIACRYPT 2017 — https://iacr.org/archive/asiacrypt2017/106240342/106240342.pdf
- Webber et al., "The impact of hardware specifications on reaching quantum advantage in the fault tolerant regime," AVS Quantum Science 4, 013801 (2022) — https://arxiv.org/abs/2108.12371
- Gidney & Ekerå, "How to factor 2048 bit RSA integers in 8 hours using 20 million noisy qubits," 2019; Gidney, "How to factor 2048 bit RSA integers with less than a million noisy qubits," May 2025, arXiv:2505.15917
- Gershteyn & Alber, "Quantum Horizon," arXiv:2606.14484, June 2026 — https://arxiv.org/pdf/2606.14484
- Global Risk Institute, Quantum Threat Timeline Report 2025 (Mosca & Piani), March 2026 — https://postquantum.com/security-pqc/quantum-threat-timeline-report-2025/
- IBM Quantum Roadmap — https://www.ibm.com/roadmaps/quantum/
- 21shares, "Can quantum computers break Bitcoin? What Anthropic's research found," December 3, 2026 — https://www.21shares.com/en-us/insights/bitcoin-quantum-computing
- CoinDesk, "Bitcoin slid on a cryptography warning that never said which systems were at risk," December 3, 2026 — https://www.coindesk.com/business/2026/12/03/bitcoin-slid-on-a-cryptography-warning-that-never-said-which-systems-were-at-risk
- CoinDesk, "Bitcoin sinks to lowest since 2024 as NSA and Cloudflare warnings stoke cryptography fears," December 3, 2026 — https://www.coindesk.com/markets/2026/12/03/bitcoin-sinks-to-lowest-since-2024-as-nsa-and-cloudflare-warnings-stoke-cryptography-fears
- NSA, "NSA advises immediate transition to post-quantum cryptography," December 2, 2026 — https://www.nsa.gov/Press-Room/Press-Releases-Statements/Press-Release-View/Article/4662430/nsa-advises-immediate-transition-to-post-quantum-cryptography-to-protect-nation/
- BIP-360 and BIP-361 — https://nuri.com/glossary/bip-360 and https://hadamard.com/c/bip-361-explained-quantum-bitcoin-freeze/
- Blockstream, SHRINCS — https://blockstream.com/quantum
- Fireblocks Post-Quantum Bitcoin — https://unchainedcrypto.com/fireblocks-releases-quantum-resistant-bitcoin-format-it-says-costs-about-3-to-spend/
- Reuters, "Why the race is on to protect encryption from AI and quantum computers," December 3, 2026 — https://www.reuters.com/legal/litigation/why-race-is-protect-encryption-ai-quantum-computers-2026-12-03/
