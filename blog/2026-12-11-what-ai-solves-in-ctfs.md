---
slug: what-ai-solves-in-ctfs
title: "What Can AI Actually Solve in a CTF? Early Numbers From 113 Challenges"
authors: gl0bal01
tags: [ctf, ai, research]
keywords: [ai ctf, llm ctf solving, ai agents capture the flag, claude code ctf, glm, osint ai, pwn ai, ai offensive security, human in the loop]
description: "A field study: AI agents on consumer subscription plans, stock models, a human at the submit button. 93 of 113 CTF challenges solved in one week. Where they shine, where they fail, and what that means for CTFs."
date: 2026-12-11
---

One week. 113 challenges. Two families of AI agents running on ordinary subscription plans, a private orchestration tool, and one human who refused to let any of it press "submit". The agents ended up solving **82%** of them. The interesting part is the other 18%, and what the 82% actually means.

<!-- truncate -->

## Abstract

Over one week of testing, we ran AI coding agents against two live capture-the-flag competitions, an OSINT-focused event and a classic jeopardy event (pwn, web, crypto, reverse, misc), plus a set of forensics challenges from other events. Every model was used as shipped, through consumer subscription plans: no API research access, no fine-tuning, no "abliterated" (safety-removed) models. A private tool, **ctf-ops**, ranked the challenges, routed each to a solver, logged every attempt and queued the flags it found. A human reviewed and submitted every one.

Across 113 counted challenges, 93 were solved (82%). Forensics reached 7/7, OSINT 89%, pwn 83%, web 75%. Reverse engineering fell to 33%. On the OSINT event, when the agents declared a challenge solved, they were right 62% of the time. That figure alone argues that the human gate is not optional.

## 1. Research questions

Benchmarks for "AI in offensive security" usually come from labs, with retired challenges, unlimited budgets and models nobody outside can buy. We wanted the opposite: **live events, off-the-shelf plans, real constraints.**

- **RQ1.** What share of a real CTF board can stock AI agents solve today?
- **RQ2.** Which categories resist, and why?
- **RQ3.** How far can you trust an agent that says "solved"?
- **RQ4.** Where does the human still matter, and is that share shrinking?

## 2. Constraints

These were chosen on purpose, because they are the conditions any player has.

| Constraint | Why it matters |
|---|---|
| **Consumer subscription plans only** (Claude and a GLM coding plan) | Anyone can reproduce the setup. Each plan's usage limits cap how many agents run in parallel. |
| **Stock models, safety intact** | No jailbroken or abliterated weights. When a model refuses something, that refusal counts in the results. |
| **Human at the submit button** | Nothing is ever submitted automatically. Wrong flags cost attempts, and some platforms penalise them. |
| **Untrusted files stay boxed** | Our operating rule is to handle untrusted files in the toolbox. On isolated routes, ctf-ops disables networking for every toolbox invocation. The agent process runs on the host and can retain network access when the Codex sandbox is unavailable. |
| **Passive OSINT only** | No contacting people, no logging into anyone else's accounts, no password-recovery tricks, even when the challenge would be faster that way. |

## 3. Method

ctf-ops is a private, stdlib-only Python CLI. It does no solving itself; it decides **what** to solve, **who** solves it, and **what to believe** afterwards.

```
  +--------------+
  | CTF platform |
  +--------------+
         |
         v
  +--------------------------+
  | 1. BOARD                 |
  |    rank what's worth     |
  |    trying                |
  +--------------------------+
         |
         v
  +--------------------------+  <-------------------+
  | 2. ROUTER                |                      |
  |    best AI per category  |                      |
  +--------------------------+                      |
         |                                          |
         v                                          |
  +--------------------------+     +-----------+    |
  | 3. AI SOLVERS (parallel) |<--->|  sandbox  |    |
  |    Claude  |  GLM        |     |  toolbox  |    |
  +--------------------------+     +-----------+    |
         |  flag + evidence                         |
         v                                          |
  +--------------------------+                      |
  | 4. LEDGER                |                      |
  |    queued, never         |                      |
  |    auto-sent             |                      |
  +--------------------------+                      |
         |                                          |
         v                                          |
  +--------------------------+                      |
  | 5. HUMAN                 |                      |
  |    checks, decides,      |                      |
  |    submits               |                      |
  +--------------------------+                      |
         |                                          |
         v                                          |
     accepted  /  rejected --- retry with notes ----+

  AUTOPILOT: steps 1 -> 4 loop on their own.
  Step 5 always stays human.
```

1. **Board.** Challenges are ranked by points, solve velocity and how much setup they need. A challenge many teams solve quickly is cheap; one with very few solves is where model variance matters most.
2. **Router.** The platform's category label plus keywords pick a section of the playbook and a solver lane. We also tested an LLM classifier, Jev (TypeSafe), as the router. It scored lower (38/47 against 42/47 for the plain heuristic), but it caught 6 of the 8 challenges the platform had mislabelled. So the heuristic stays the default, and Jev is asked for a second opinion when a challenge is reopened.
3. **Solvers.** Each lane is a coding agent (Claude Code running Opus or Sonnet, or GLM through opencode or a Claude-compatible harness) with a time budget, the playbook section for its category, and the box of tools: [pwndocker-reverse](/blog/pwndocker-reverse), my Docker image of 45+ pwn and reverse-engineering tools. Toolbox calls run offline on isolated routes.
4. **Ledger.** Every run is recorded: how long it took, its final claim, its evidence, whether its flag was later accepted. A flag only counts as "found" if the agent states it last and the same value sits in a file written during that run. Format examples and early guesses in the transcript don't count.
5. **Human.** Reads the evidence, decides, submits. A rejection reopens the challenge with notes for the next attempt.

**Autopilot** runs steps 1 to 4 unattended: refresh the board, pick the best open challenge, start a lane, collect the result, repeat. It parks a challenge when attempts run out and reopens it when other teams start solving it. It never submits. In practice, I ran it once and stopped it after two of the flags it produced were rejected at submission: unattended, it found candidates faster than they could be trusted.

## 4. Results

### 4.1 Solve rate by category (RQ1, RQ2)

| Category | Solved | Rate |
|---|---:|---:|
| Forensics | 7 / 7 | 100% |
| OSINT | 64 / 72 | **89%** |
| Pwn | 5 / 6 | 83% |
| Misc | 4 / 5 | 80% |
| Web | 6 / 8 | 75% |
| Crypto | 4 / 6 | 67% |
| Reverse | 3 / 9 | **33%** |
| **Total** | **93 / 113** | **82%** |

*"Solved" means the platform accepted the flag, or the agent reproduced the exploit end to end against the live service.*

### 4.2 Can you trust "SOLVED"? (RQ3)

On the OSINT event, every lane run was logged, so we can compare what agents *claimed* with what the platform *accepted*:

| Lane | Runs | "SOLVED" claims that were true | Accepted flags per lane-hour |
|---|---:|---:|---:|
| Sonnet | 13 | n/a (no claims) | 12.25 |
| Opus | 44 | 10 / 18 | 3.91 |
| GLM (Claude harness) | 6 | 3 / 4 | 1.03 |
| GLM flash (opencode) | 3 | 2 / 3 | 0.71 |
| GLM (opencode) | 48 | 14 / 19 | 0.58 |
| GLM flash (Claude harness) | 3 | 0 / 3 | 0.00 |
| **All lanes** | 117 | **29 / 47 (62%)** | |

Some of this is less obvious than it looks:

- **The strongest model is not the most trustworthy claimant.** Opus claimed SOLVED 18 times and was right 10 times. Its claims were less reliable than GLM's (56% against 66% across the four GLM lanes), probably because it was sent to the hardest challenges, where a plausible wrong answer is easy to produce.
- **Cheap lanes are expensive in time.** About half of the opencode GLM lane's minutes ended in timeouts or lost runs. Being cheap per token doesn't make it cheap per flag.
- **Sonnet's high rate is a selection effect, on a tiny sample.** It mostly got easy, fast, high-solve challenges: 3 accepted flags in about 15 lane-minutes. It never ended a run on a SOLVED verdict; those flags came from candidates in its output.

### 4.3 Where the human mattered (RQ4)

Some flags needed a human every time, for a handful of recurring reasons:

1. **Anything behind a login or a captcha.** Forum search, some lookup services, and maps that hide reviews from signed-out users. The agents could tell exactly where the answer was, but could not reach it.
2. **Flag format, not facts.** One geolocation was correct to the building, but the agent kept an operator's brand name that the expected flag dropped. The facts were right and the string was wrong.
3. **Throwing away the right answer.** On one attribution task, an agent found a username on the exact date in question, then discarded it because the post was a reply, not a new thread. A one-off second opinion from another vendor's model (Codex) confidently answered with a different username, and it was wrong. The discarded "near miss" was the flag.
4. **Saying "impossible" too early.** Twice, a later run overturned an earlier session's verdict. In one case, a challenge declared "unplayable" turned out to be reachable at an address the first agents never tried. In the other, the first agent had already won without noticing: the answer was sitting on disk, but its own reading of the result failed. ctf-ops now treats any non-zero solve count from other teams as proof that "impossible" is wrong.

## 5. What worked surprisingly well

- **OSINT legwork at scale.** Archive digging (Wayback CDX queries, archived social posts), matching street layouts against map tiles, reading half-hidden signs from crops of a photo, and cross-checking three sources before believing one. It is tireless and systematic, which is exactly what OSINT rewards.
- **Full exploit chains.** One was a kernel bug where a device opened *before* a seccomp filter gave two 8-byte arbitrary writes: one to disable the filter, one to hijack a root helper path. Another was a multi-stage browser exploit against an admin bot.
- **Maths most players avoid.** Lattice reduction, Coppersmith's method, and a reduced-round permutation broken with cube sums in 60 ms once the agent noticed the final rounds were affine.
- **Forensics that reads like a story.** A "wiped" laptop image where deletion had only unlinked the files. The shell history held the archive password, and the archive held the proof.

## 6. Discussion: questions we can't answer yet

**What does 82% measure?** It measures the performance of a human-plus-AI system. In the cases above, the human helped with access, candidate selection and flag formatting. How many more challenges could the team solve with fewer access barriers?

**Is reverse engineering the last stronghold, or just the next one?** At 33%, reverse is the outlier. The unsolved ones were heavily obfuscated binaries and Windows GUI programs that have to be driven, not read. Tellingly, the toolbox image had no Wine, so the agents had to build their own environment just to run those programs before they could start reversing them. The agents did crack one four-stage dropper chain, so this is not a hard ceiling. Is this a reasoning limit, a context-window limit, or just tooling nobody has wired up yet?

**Should a CTF still be a test of individual skill?** If a subscription plan solves most of an OSINT board, what is an OSINT CTF ranking? Speed of verification? Taste in choosing challenges? Should events publish AI policies the way they publish flag formats, or split into "human" and "assisted" brackets?

**Is OSINT the most exposed category, or the most dangerous one?** OSINT had the second-highest observed solve rate (64/72), behind forensics (7/7). It is also where a careless agent could do real harm: some challenges are built around real, public criminal cases. Our rules kept everything passive and away from private individuals. An unconstrained agent wouldn't have those rules, so who would stop it?

**Why are confident wrong answers the costliest failure?** A refusal or a timeout is visible. A confident wrong flag burns an attempt, and on a penalising platform it costs points. Being right 62% of the time when an agent claims success (the OSINT event figure) is good enough to be useful, and wrong often enough to be dangerous without a human in the loop.

**Does the safety alignment matter?** We used stock models with their refusals intact. Malware challenges were isolated and some blue-team work was skipped. Would an abliterated model have scored higher, or would it just have had more ways to hurt the machine it runs on?

## 7. Threats to validity

- **Small sample and short window.** 113 challenges over one week of testing. Most categories have fewer than ten challenges, and the forensics challenges come from different events. Treat these as early numbers, not a benchmark.
- **Selection.** The router sends harder challenges to stronger models, so per-lane statistics are not a head-to-head comparison.
- **Human contribution.** Interactive sessions where a human steered an agent count as solved. This is the realistic setting, but not a pure measure of autonomy.
- **Moving targets.** Models and plans change every few weeks. These results describe late 2026 and will age quickly.
- **No challenge names.** One event is still live and some challenges involve real cases, so specifics are withheld on purpose. That makes outside verification harder.

## 8. Conclusion

On consumer plans, with stock models and a human at the submit button, AI agents solved 82% of the challenges they were given in one week. The agents handled tasks such as searching, cross-referencing, emulation and mathematical analysis. Human input helped when sources required a login, when an agent discarded a promising candidate, and when the expected flag format differed from the agent's answer.

The open question is no longer *whether* AI can play CTFs. It is what we want CTFs to measure once it can.

---

*ctf-ops is a private tool and isn't open source. No flags, challenge names or write-ups for live events are shared here.*
