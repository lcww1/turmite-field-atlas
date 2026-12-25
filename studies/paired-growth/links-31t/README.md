# Which link to home survives?

**RLLLLRRRRR · 30–31 trillion physical moves · Liam Welsh (lcww1) · 25 December 2026**

[Open the illustrated summary](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/links-31t/) · [Replay four examples](report/examples/README.md) · [Methods and limits](report/notes/methods.md) · [Original protocol](report/input/protocol.md)

**Side 152 persisted through 31,000,000,000,000 moves.** The ant stopped at (0,−2,S), eight moves after home. It did not reach side 153. A natural 153→154 crossing in 570 moves is still an open prediction. The separate test on copies succeeded at all 101 checkpoints.

## One real arrival and two near misses

A link means a tracked heading lies on the frozen home circuit at that instant. It can vanish before the ant uses it. [All centre events](report/data/links.csv) give three fresh joins to (44,0,S) in this interval.

| First read that joins the centre | Outcome |
| --- | --- |
| 30,046,536,955,474 at (43,1,S) | The link survived home. The ant read 8 at the centre 354 moves later, at 30,046,536,955,828. |
| 30,409,573,240,015 at (42,1,E) | The opposite heading at the first switch detached after three moves. The centre stayed linked until move eleven, when (45,1,S) turned outward. Seven cells then confined the centre to eight poses. |
| 30,434,217,077,861 at (43,0,E) | Three consecutive switches changed the centre circuit from 8 to 408 to 416 to 20 poses. It was linked for just two moves. |

The 3- and 11-move lifetimes describe **different headings in one trip**. Neither a local opening nor a positive six-move check promises arrival. The [small replay](report/examples/check.py) includes seven starting boards. It also demonstrates the earlier one-move loss on a different circuit. [Square31](report/lean/Square31.lean) and [Eight31](report/lean/Eight31.lean) give local proofs of isolation under explicit turn conditions.

## The first switch on a forced path

Before a turn changes, exposed cells can force consecutive departures. On a path of these cells, count how many visits each initial digit needs to switch. The **earliest minimum** is the only possible first switch on that path. Later tied minima switch on the same pass. The ant uses its pre-write turn. This determines the order conditional on the winning path, leaving its identity and arrival time open.

* The [starting register](report/reference/chains31.csv) shrank from 205 outer candidates to 114 using only earlier cells and 112 using the full path. The local register went from 18 to 14 to 13. None of the 18 local sites was visited. The upper register and the lower reflected reads are separated in the checks.
* The [first visit](report/data/first-visits.csv) was at (36,5,E) at 30,009,426,791,315. The [first switch](report/data/guard-openings.csv) was at (37,4,E) at 30,010,160,977,797 on the second visit, reading 0 at home phase 4. The next read, at (37,3,S), switched as well and isolated (37,4,W) on a four-pose loop. The best lower bound was 33 trips at (36,6,S). The winner's bound was 35 and 744,321,539 trips had elapsed. Lower bounds cannot be read as waiting-time estimates.
* Across 460 eligible placement and stage combinations, the path rule left 10,325 potential first switches out of 15,684, compared with 11,418 using preceding cells alone. The route test removed another 1,210, leaving 9,115. More general capacity cuts removed none beyond that. All 455 observed first visits and 446 observed first switches survived the relevant exclusions. Missing outcomes remain unscored. See [paths](report/data/chain-paths.csv), [route exclusions](report/data/graph-extras.csv) and [capacity tests](report/data/capacity-cases.csv).

## What improved the predictions?

There were 101 main placements, 32 of them new relative to prior searches. Another 210 came from the denser supplementary search. A placement can yield several observation stages. Shared homes and overlapping windows mean the pooled counts are not independent replications. Calls were generated at pauses in replay. The physical run could be ahead of those pauses.

**Only one new main placement qualified at the designated stage C after an observed separation.** Trial 41 had 20 candidates, 16 after predecessor checks, 15 after full paths. The first visit at (−14,15) and switch at (−14,14) matched the calls. The upstream rule also got the switch right. The link broke after 16 moves. Inclusive main hit 4/4 visits and 2/4 switches, additional placements 11/13 and 8/13. See the [separate cohort scores](report/data/chain-summary.csv).

| Across all eligible stages | Exact outcomes | Comparison |
| --- | ---: | --- |
| First visit | 345/455 | Traffic alone gave 187. Route order already gave 345 before root pruning. |
| First switch | 252/446 | Traffic per required visit gave 238. The upstream rule already gave 252. |
| Still connected at home | 406/446 | Always predicting loss gave 410. Of 36 connected at home, six had first lost contact. |
| Still connected, using the six-move observation | 232/434 | Always predicting loss gave 407 on the same still-open trips. |

In the [later ranking test](report/data/refined.csv) from 30.50 trillion, excluding impossible routes corrected all five changed switch choices. That took exact hits from 131 to 136 out of 224. Averaging traffic over a path gave 135. First visits stayed at 171/230. These exploratory improvements need another interval.

**Immediate membership is an easier question.** Given the winning path, the reduced circuit matched the full sequence of links after switches in 313/313 [later cases](report/data/splice-cases.csv) from 30.30 trillion, including 21 with multiple switches. Simply keeping the first side connected scored 313/313 as well. Two earlier cases distinguished these rules. In 289 of the 313 later cases the tracked membership at closing home differed from the last on-path prediction. The reduction has a [conditional proof](report/lean/Collapse31.lean). Its physical assumptions are tested separately.

The [two longer follow-ups](report/data/longer/race.csv) resolved both unfinished separations. In main 59 and supplementary 95 the revised side was right in both. The remaining-wait error factors fell from 102.01 to 1.89 and from 10.32 to 2.77 respectively. They stay outside the original one-billion-move scores.

## Physical audit and next test

* The 100 [ten-billion-move blocks](report/data/blocks.csv) matched. A Cartesian replay also checked 2,003 [selected boards](report/data/vector-blocks.txt). The interval included 73,252,327,978 home returns and 940 twelve-trip runs in the long-run tally. [Both restart files](report/resume/state.sha256) matched on the Ryzen and M5.
* Of 16 departures at the 352 gate sites, four took the designated outward turn, two each at (45,1,S) and (45,−1,S). No perimeter or reverse-route departure occurred. The [reverse path](report/data/checks.csv) was identical at all 101 checks.
* The actual digit at (−55,75) stayed 1. On separate copies a 152-move approach starting at (−56,0,N) prepared the entry at (−56,76,N). All [570 following moves](report/data/conditional-trace.csv) matched the predicted digits and turns, ending at (77,−77,S). The forced approach was never applied to the physical checkpoint.
* At the [last home](report/data/next-seeds.csv) the new register has 193 outer candidates, 102 after full paths. The smallest bound is 33 trips at (48,10,S), on its third visit with read 0 and phase 4. This is the opposite heading from the tracked (48,10,N). Among the 13 surviving local candidates the smallest bound is 30 at (45,12,E), second visit, read 0, phase 4. Test each family only to its first switch. A useful next test would distinguish a local partner's loss from the target's loss by following the cuts that separate those two headings.

## Reproduction

[Four small replays](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-links-31t-20261225/forced-chain-examples.zip) · [Full archive with raw data](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-links-31t-20261225/ryzen-thirty-one-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

In this directory, run `python3 -B report/examples/check.py` for the short examples or `sh report/lean/check.sh` for the proofs. For the full checks below, extract the complete archive into a fresh directory first.

From the directory containing `report`, use Python 3.11 or later and `shasum`. The example script alone needs only Python. The optional native checks use a C++20 compiler and create scratch files under `work`. The vector replay covers a trillion moves and can take substantial time on an empty cache.

```sh
python3 report/examples/check.py
sh report/verify.sh
sh report/verify.sh --waits --search --vector
sh report/verify.sh --lean
```

The Lean command requires Lean 4.35.0. It rebuilds 68 modules and runs leanchecker. See the [kernel log](report/data/proof.log), [locked files](report/reference/locked.sha256), [later comparison](report/reference/holdout.sha256) and [ranking refinement](report/reference/refinement.sha256). The proofs concern implications under stated assumptions. They do not formalise the whole simulation.

Liam Welsh conducted this work following [Tim McNamara’s slow-grower census](https://github.com/timClicks/turmite-autoresearch). The preceding [30 trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/outer-cells-30t/) is public.

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/links-31t/) · [Attribution and reuse](../../../REUSE.md)
