---
layout: post
title: "They Did It Because It Was Fun"
date: 2026-12-03 07:00:00 -0800
categories: [Tech]
tags: [Quantum Computing, Cryptography, Charles Bennett, IBM, History]
author: netbob
---

On March 18, 2026, the ACM announced the 2025 Turing Award — computing's highest honour, a million dollars, funded by Google — to Charles Bennett, a physicist at IBM, and Gilles Brassard, a computer scientist at the University of Montréal. The citation reads: "for their essential role in establishing the foundations of quantum information science and transforming secure communication and computing."

The work was 41 years old. The paper that started it, BB84, was published in 1984. And when Brassard was asked why two young researchers spent years on quantum cryptography when nobody was asking for it, his answer was: "We did that because it was fun."

Eight months later, in December 2026, the same physics frightened the market into a 12% Bitcoin sell-off. The ideas behind today's quantum computers — and behind the cryptography panic — were worked out in the 1970s and 1980s by a handful of people, centred on IBM's Thomas J. Watson Research Center, asking one question: what does physics say about information?

## The question

It starts with heat. In 1961, Rolf Landauer at IBM argued that erasing a bit of information must dissipate heat — at least *kT* ln 2, about three billionths of a billionth of a joule at room temperature, per bit erased. Landauer believed logical irreversibility was essential to useful computing, so this looked like a floor under all computing: every computation must pay to forget.

In 1973, Charles Bennett — a chemical physicist Landauer had recruited to IBM in the early 1970s because they shared an interest in the physics of computation — showed the floor wasn't there. Any ordinary Turing machine, he proved, can be simulated by a reversible one: run forward, saving every intermediate result on a history tape instead of erasing it; copy the output onto blank tape; then run the whole computation backwards, consuming the history and restoring the machine to its starting state. Nothing is erased, so Landauer's bound never applies. It didn't prove a practical zero-energy computer exists — only that there is no *in-principle* thermodynamic floor per logical step. But it established the move that defines the whole field: information is a physical thing, and the laws of physics set the rules for what you can do with it.

Bennett went on to settle a 150-year-old argument the same way. Maxwell's demon — the tiny being that sorts fast molecules from slow ones and seems to break the second law of thermodynamics — had been explained since the 1920s as paying for its *measurements*. In 1982 Bennett showed the cost is elsewhere: the demon can measure for free, in principle. It pays when its finite memory fills and it must *erase* the record of one measurement to make room for the next. The cost is forgetting, not measuring.

The slogan for all of this — "information is physical" — is Landauer's, from a 1991 paper, and it is frequently misattributed to Bennett. The idea, though, is theirs jointly: computation is done with real physical degrees of freedom, obeying the laws of physics, using parts available in our actual physical universe.

## The rejected paper

The second thread starts with a paper nobody would publish. Around 1970, Stephen Wiesner — Bennett's classmate at Brandeis — wrote "Conjugate Coding." His idea: encode information in single photons, using one of two mutually incompatible properties — polarisation in the rectilinear basis or the diagonal basis. Anyone who measures a photon without knowing which basis was used disturbs its state and leaves a trace. So a banknote carrying a serial number in trapped photons cannot be counterfeited, and a channel can carry two messages of which the receiver can read only one.

Wiesner submitted it to the *IEEE Transactions on Information Theory*. It was rejected — Brassard's guess is that it was "probably deemed incomprehensible by the editors and referees because it was written in the technical language of physicists." It circulated informally for over a decade and was finally published in *ACM SIGACT News* in 1983. Bennett, who had known of it since student days, "mentioned [it] occasionally to various people in the subsequent years, invariably meeting with very little sympathy until…" he met Brassard.

Wiesner mostly worked on other things afterwards, reportedly fearing the field might be classified, and died in 2021. He cannot receive a Turing Award posthumously, and the ACM's citation names Bennett and Brassard as the founders — but ACM's own announcement calls Wiesner their inspiration, and any honest telling of this story puts him at the front of it.

## The beach

In late October 1979, at a computer science symposium in San Juan, Puerto Rico, Brassard — 24 years old, fresh PhD, assistant professor at Montréal — was swimming off the hotel beach. Bennett swam up and started telling him about Wiesner's unforgeable banknotes. Brassard, quoted years later: "This complete stranger swims up to me and tells me that a friend of his has found a way to use quantum theory to make unforgeable banknotes. Had I been on firm ground, I would have run for my life, but I was in the ocean, so I listened."

Their first joint paper, in 1983, was about the banknotes and subway tokens, and it went nowhere — the idea was impractical, because only the issuing bank could verify a note, and quantum information had to be *stored*. The breakthrough, in Brassard's words: "The main breakthrough came when we realized that photons were never meant to store information, but rather to transmit it."

That realisation became BB84 — Bennett and Brassard, "Quantum Cryptography: Public Key Distribution and Coin Tossing," presented in Bangalore, India, in December 1984. The name is just the authors' initials and the year. It opens with a sentence that tells you exactly what kind of paper it is: "Conventional cryptosystems such as ENIGMA, DES, or even RSA, are based on a mixture of guesswork and mathematics."

Here is BB84 in plain language. Alice wants to share a secret key with Bob. She encodes random bits in single photons, randomly choosing one of two polarisation bases for each one. Bob measures each photon in a randomly chosen basis of his own. Afterwards, over an ordinary public channel, they announce only *which basis* they used for each photon — never the bit value. Where their bases differ, about half the time, they throw those bits away. Where the bases matched, Bob's measurement equals Alice's bit. That is the raw key.

The eavesdropper's problem is physics. If Eve intercepts a photon, she must guess a basis. Half the time she guesses wrong, measures in the wrong basis, and *changes* the photon's state — and she cannot copy it first to cover her tracks, because an unknown quantum state cannot be cloned. She resends something, but it is now wrong in a way that shows up when Alice and Bob publicly compare a random sample of their sifted bits. Too many mismatches, and they know Eve was there, throw the whole key away, and try again.

That is the difference in kind from RSA and elliptic-curve cryptography, and it is the whole point of this story. RSA and ECC rest on a *mathematical bet* — that factoring large integers or solving discrete logarithms is hard — and no one has proved it is. A cleverer algorithm or a new kind of computer voids the bet. BB84 rests on a *law of physics*: an unknown quantum state cannot be copied or measured without disturbance. It holds, in the ACM's words, even against adversaries "with unlimited computational power and technological sophistication such as a quantum computer" — provided the physics is as quantum mechanics says and the implementation is faithful. The theorem is about the ideal protocol; real devices leak through side channels, and implementation security is a separate, active field. But the *kind* of security is different, and that difference is what December 2026 was about.

## 32.5 centimetres

Ten years to the month after the beach, in late October 1989, Bennett and his summer student John Smolin — with Brassard's students François Bessette and Louis Salvail on software — built the first quantum-cryptography apparatus in Bennett's office at Yorktown Heights, out of mirrors, polarisers and photon detectors, a custom device about two metres long, with essentially no special budget and black velvet from a fabric store to block stray light. It transmitted history's first secret quantum key over 32.5 centimetres of open air.

The flaw became folklore. The power supplies for the Pockels cells — which rotate photon polarisation — hummed differently at different voltages, so, as Brassard wrote, "we could literally hear the photons as they flew, and zeroes and ones made different noises. Thus, our prototype was unconditionally secure against any eavesdropper who happened to be deaf!"

## The other thread

While Bennett and Brassard were working on cryptography, a parallel thread was building the computer itself.

Paul Benioff at Argonne, in 1980, constructed the first quantum-mechanical model of a Turing machine — a Hamiltonian whose Schrödinger evolution describes a computation — building explicitly on Bennett's 1973 reversible machines. It was a proof of possibility, not a design for a useful machine. Yuri Manin suggested quantum automata in a Russian book the same year, in a few pages almost nobody in the West read.

Then, in May 1981, a conference at MIT's Endicott House — the Physics of Computation Conference, organised by Edward Fredkin and Landauer — put the physics-of-computation people and the quantum-foundations people in one room for the first time. About 46 to 50 attendees: Feynman, Freeman Dyson, Konrad Zuse, John Wheeler, Benioff, and Bennett, who took the famous group photograph on the lawn — which is why he is not in it. He did not organise the conference; he attended it, and photographed it.

Feynman, invited to keynote, at first refused, unconvinced computing and physics had much to say to each other, and agreed only on condition he could speak about whatever he wanted. What he said, in the paper published the next year, was that a classical computer simulating *N* quantum particles must track a wavefunction of *N* variables, at exponentially exploding cost — and therefore the computer itself should be built of quantum-mechanical elements. His closing line: "Nature isn't classical, dammit, and if you want to make a simulation of nature, you'd better make it quantum mechanical." He gave no technical design for such a machine. Popular accounts say Feynman "called for a quantum computer" at Endicott; Bennett disputes that phrasing. Feynman proposed a quantum *simulator*. The distinction matters, and Bennett is the one who insists on it.

The formal model arrived four years later. In July 1985, David Deutsch at Oxford published "Quantum theory, the Church–Turing principle and the universal quantum computer" in the *Proceedings of the Royal Society*. Deutsch argued the Church–Turing hypothesis conceals an implicit *physical* assertion, which he stated as a principle: every finitely realisable physical system can be perfectly simulated by a universal model computing machine operating by finite means. Classical physics plus the universal Turing machine do not satisfy this; he defined a quantum generalisation of the Turing machine — the universal quantum computer — and showed quantum theory is compatible with the principle. It turned Feynman's simulator sketch into a formal model of computation, with a machine definition and a complexity claim. It is the launchpad for everything after: Deutsch–Jozsa in 1992, and then Shor.

One more piece, from 1982: the no-cloning theorem. Wootters and Zurek, and independently Dieks, showed that linearity of quantum mechanics forbids a device that copies an *arbitrary unknown* quantum state. Known states can be copied; that is why classical information, encoded in orthogonal states, *can* be copied. No-cloning is the physical fact BB84's security leans on: Eve cannot copy the photons in transit and measure the copy at leisure. (The priority is contested — James Park proved something close in 1970, and Ghirardi had it in a referee report — but the 1982 papers are the ones the field cites.)

## Teleportation, and the bill coming due

Bennett and Brassard were not finished. In 1992, Bennett and Wiesner published superdense coding: if Alice and Bob share an entangled pair in advance, Alice can send two classical bits by transmitting only one qubit — she applies one of four operations to her half of the pair, sends her qubit, and Bob measures both together to read the two bits. It does not violate the rule that a lone qubit carries at most one bit, because the pre-shared entanglement is part of the resource. Nothing is free; entanglement is the thing being spent.

In 1993, Bennett was first author on the teleportation paper — Bennett, Brassard, Crépeau, Jozsa, Peres and Wootters, *Physical Review Letters*, March 1993. An unknown quantum state can be disassembled into purely classical information and purely nonclassical EPR correlations, and reconstructed elsewhere: Alice makes a joint measurement on her entangled particle and the unknown state, sends Bob the classical result — two bits — and Bob converts his particle into an exact replica of the state Alice destroyed. Nothing travels faster than light, because the two classical bits travel at light speed or slower. No matter moves. The paper itself: "We call the process we are about to describe 'teleportation,' a term from science fiction meaning to make a person or object disappear while an exact replica appears somewhere else." Bennett's gloss, years later: "Quantum teleportation is a way of moving data around inside a quantum computer, not passengers or cargo as the fanciful name might suggest." Peres, asked whether it teleports body or soul, said: "Only the soul." The discovery, by Brassard's account, took about 24 hours of brainstorming in his office — a recollection, not a paper, but consistent across tellings.

Then, in 1994, Peter Shor showed that a large quantum computer could factor integers — and break RSA and elliptic-curve cryptography — in polynomial time. That is the moment the whole arc bends toward December 2026. Bennett and Brassard built BB84 in 1984, a decade *before* Shor gave anyone a reason to worry, because it was fun. The infrastructure it was meant to protect is only now being rebuilt, under pressure.

And the December panic is best understood as a panic about *assumptions failing*, not about physics failing. The rumour that an AI lab had broken RSA-2048 produced no evidence. Anthropic's November 30 papers described a theoretical quantum attack on the lattice problems behind the new NIST post-quantum standards — and Anthropic itself said the results have no practical consequences for today's systems, with the speedup appearing only at key sizes far beyond anything in use. The NSA's December 2 advisory told national-security systems to accelerate their migration, citing privately disclosed discoveries; the same day, a joint statement from the NSA, CISA, and the White House said those advances "do not present an immediate and widespread threat." Bitcoin fell to about $50,800 on December 3 — a market reaction, not evidence of a break.

The real, underlying risk — unchanged by the week's news — is "harvest now, decrypt later": an adversary can record RSA- or ECC-protected traffic *today* and decrypt it once a capable quantum computer exists. That is why migration deadlines matter even though no quantum computer today can factor RSA-2048. BB84's promise is precisely an escape from this trap: a key whose secrecy does not depend on any assumption surviving the next 30 years of mathematics. Its price is dedicated quantum hardware — and that is why, today, the largest QKD deployment in the world is China's: a Beijing–Shanghai backbone of over 2,000 kilometres of fibre, a satellite network that has distributed keys over 12,900 kilometres, and a national network of more than 10,000 kilometres serving government and banks. The honest limits: long-distance QKD mostly relies on trusted relay nodes, key rates are low, and QKD distributes keys only — it does not replace encryption, authentication, or the rest of the stack. The NSA and the UK's NCSC have historically been sceptical of QKD for general use, favouring post-quantum cryptography instead. The two are complements, not substitutes.

## Watson

None of this happened in a vacuum, and the vacuum's absence is the point. The Thomas J. Watson Research Center at Yorktown Heights — Eero Saarinen's building, completed in 1961, 38 miles north of New York City — put fundamental physics of hardware next door to the mathematics of computing. Mandelbrot, Chaitin, Winograd, Coppersmith; Frances Allen, John Cocke, Mark Wegman; Landauer, Bennett, Esaki, Garwin. Bennett, on that environment:

> "IBM was an ideal place to do this kind of research because you had people working on the fundamental physics of computing and hardware, and in the same building people focused on the mathematics of computing. I could wander down the hall and talk to many people about fundamental ideas and in fields that, at that time, scarcely overlapped."
> "That environment made it possible to grow the field of quantum information science into what it is today."

And: "The lab was one of the few places where you could seriously explore questions like that with people who were all thinking about information in fundamental ways."

The honest caveat: this is IBM's own telling of its culture, and a large, profitable monopolist in the 1970s could afford a research lab that behaved like a university. That model has thinned since. But the *mechanism* that mattered was specific, not generic curiosity: Landauer hiring a chemical physicist to think about the thermodynamics of computation; physicists and computer scientists literally sharing a corridor; and a house journal — the *IBM Journal of Research and Development* — that would publish Landauer in 1961 and Bennett in 1973 when outside journals rejected Wiesner. Reversible computing, quantum banknotes, teleportation: none of it was anyone's day job, none of it had a product or a deadline, and the 1989 prototype was built with essentially no special budget.

## The line to Condor

The line from Bennett's work to IBM's quantum hardware today is intellectual and institutional, not a straight engineering descent. Bennett built no hardware; the 1989 apparatus was a benchtop optics experiment, not a computer. The defensible line runs like this: the theory of the 1970s and 80s; IBM researchers in the 1990s and 2000s on quantum error correction and entanglement distillation; in 2001, IBM Almaden factoring 15 with a 7-qubit NMR quantum computer — the first demonstration of Shor's algorithm; in 2016, the IBM Quantum Experience, a 5-qubit superconducting processor at Watson put on the public cloud, the first quantum processor anyone could use from a browser; then the processors — Eagle, 127 qubits, 2021; Osprey, 433, 2022; Condor, 1,121, 2023, the first chip past a thousand qubits, a scaling test rather than the production direction; Heron, 133 and then 156 qubits, the production workhorse; Nighthawk, 120 qubits, November 2025. The roadmap, which IBM labels as goals that may change: Starling, 200 logical qubits, 2029; Blue Jay, 2,000 logical qubits, 2033 and later.

Bennett's own line on the cloud hardware: putting real equipment in people's hands "helps to be doing it on a piece of real equipment" for building quantum intuition. And IBM's Jay Gambetta, director of IBM Research: "When many researchers saw quantum mechanics as a problem to solve for shrinking electronic components rather than a tool to be developed, he recognized the same physics could become a powerful new way to process and transmit information."

## The prize

The Turing Award, announced March 18, 2026, is unusual in at least four ways. It is the first Turing Award associated with quantum research — quantum information had never before been recognised by computing's highest honour, and the award effectively admits a physics-born field into computer science. A physicist won computing's top prize, for showing that information obeys physics. The work honoured was more than 40 years old and done for fun, with no application in sight and no one's day job. And it lands in the middle of the live policy fight over post-quantum migration, in the UN's International Year of Quantum Science and Technology.

Bennett is the seventh IBM-associated Turing recipient, after Backus, Iverson, Codd, Cocke, Brooks, and Frances Allen. He plans to donate part of his share of the million dollars; Brassard plans to sponsor a classical-music composition for the Orchestre symphonique de Montréal. Bennett, on what the award means: "This award establishes the importance both in theory and in practice of studying the physics of information processing. The idea that computing and communication and storage of information are an important field of science, which you should understand for its own right and for its applications, most of which are probably yet to be discovered." And: "I think everybody should have an understanding of quantum information at the level that they do of relativity and of black holes."

Whitfield Diffie — who won the Turing himself in 2015 for Diffie–Hellman — put the Bennett–Brassard achievement in one line: the two took Wiesner's brilliant but infeasible idea and turned it into an alternative to Diffie–Hellman, with security depending on physics rather than mathematics.

## The honest version

So here is the shape of it. A field was built by a handful of people asking what physics says about information, in a lab that gave them the time and the corridor to ask it, with no application in sight. A rejected paper about unforgeable banknotes became, through a conversation in the ocean off San Juan, the first quantum key-distribution protocol. A 1973 proof about reversible computation became the foundation for the idea that information is physical. A 1985 paper about the universal quantum computer became the machine IBM is still trying to build, one bird-named chip at a time. And the prize arrived 41 years after the paper, in the same year the market panicked about the very assumptions BB84 was built to escape.

The December panic was the bill coming due for a bet — that some maths problems stay hard — and the escape hatch was built in 1984, by two people who did it because it was fun. That is the thing worth remembering the next time someone tells you curiosity-driven research has no return on investment. It took 41 years to collect, and it arrived in the form of computing's highest honour, in the middle of the week the world discovered it needed the work.

One coincidence, for the record: Deutsch's paper was published in July 1985. The same year, on a different kind of machine entirely, two teenagers were dialing each other across an ocean on a phone line — and the conversation they were having was, in Deutsch's sense, a physical process too. But that is another story.

<div style="background:#0a0f0a; border:1px solid #1f3d1f; border-radius:.5rem; padding:1rem 1.25rem; margin:1.5rem 0;">
<pre style="margin:0; color:#33ff33; font-family:ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-size:.95rem; line-height:1.6; background:transparent; border:0; padding:0;">LDA DARK   ; load the dark
STA SPACE  ; store it in the space
NOP        ; nothing</pre>
</div>

## Sources

- ACM, 2025 Turing Award: https://awards.acm.org/about/2025-turing
- ACM press release, March 18, 2026 (PDF): https://awards.acm.org/binaries/content/assets/press-releases/2026/march/turing-award-2025.pdf
- IBM Research blog, "IBM's Charles H. Bennett earns ACM Turing award": https://research.ibm.com/blog/2025-turing-award
- IBM Newsroom, March 18, 2026: https://newsroom.ibm.com/2026-03-18-ibm-fellow-and-quantum-pioneer-charles-h-bennett-receives-a-m-turing-award-computings-highest-honor
- CACM, "A Quantum Leap in Information Science," May 22, 2026: https://cacm.acm.org/acm-turing-award/a-quantum-leap-in-information-science/
- Bennett, "Logical Reversibility of Computation," *IBM Journal of Research and Development* 17(6), 525–532 (November 1973)
- Bennett, "The Thermodynamics of Computation — a Review," *International Journal of Theoretical Physics* 21(12), 905–940 (1982)
- Bennett & Brassard, "Quantum Cryptography: Public Key Distribution and Coin Tossing," *Proceedings of the IEEE International Conference on Computers, Systems and Signal Processing*, Bangalore, December 1984, pp. 175–179
- Bennett, Bessette, Brassard, Salvail & Smolin, "Experimental quantum cryptography," *Journal of Cryptology* 5(1), 3–28 (1992)
- Bennett, Brassard, Crépeau, Jozsa, Peres & Wootters, "Teleporting an unknown quantum state via dual classical and Einstein-Podolsky-Rosen channels," *Physical Review Letters* 70(13), 1895–1899 (March 1993)
- Bennett & Wiesner, "Communication via one- and two-particle operators on Einstein-Podolsky-Rosen states," *Physical Review Letters* 69(20), 2881–2884 (November 1992)
- Deutsch, "Quantum theory, the Church–Turing principle and the universal quantum computer," *Proceedings of the Royal Society of London A* 400(1818), 97–117 (July 1985)
- Feynman, "Simulating Physics with Computers," *International Journal of Theoretical Physics* 21(6/7), 467–488 (1982)
- Benioff, "The computer as a physical system," *Journal of Statistical Physics* 22(5), 563–591 (May 1980)
- Wootters & Zurek, "A single quantum cannot be cloned," *Nature* 299, 802–803 (October 1982)
- Wiesner, "Conjugate Coding," *ACM SIGACT News* 15(1), 78–88 (1983)
- Brassard, "Brief History of Quantum Cryptography: A Personal Perspective," arXiv:quant-ph/0604072
- IBM Quantum hardware: https://www.ibm.com/quantum/hardware
