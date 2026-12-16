# Which diagonal highway periods can a single rule support?

16 December 2026 · [Proof ideas and derivations](METHOD.md) · [Reproduction](REPLAY.md) · [Counts](data/counts.csv) · [Exact matches](data/matches.csv) · [Frozen scores](data/scores.csv)

**One 12-letter rule, `LLRLRRLLLRLL`, supports a highway of every period divisible by four from 872 onwards.** For the 16-letter rule `LLRLRRLLLRLLLLRR` the result starts at 808. These are least periods of positional translation by two cells along each coordinate. Each choice can require a different finite painted start. Neither threshold is known to be optimal.

The results came from three unexplained or partly explained blank-grid records at periods 424, 552 and 908. All three now have exact constructions. The most useful change was to let a pattern seen near the end of the 908-step route lead back to an earlier part of the construction. This fills the two remaining period classes in the graph. A second discovery, a pair of interchangeable rows, also works for highways moving twice as far per period.

**Prediction from blank remains open.** Two prospective comparisons covered 144 further literal rules. They yielded 130 certified blank-grid highways. The original nine-decision graph reproduced 117 of those exact turn orders and read sequences. The enlarged models added **zero** prospective matches. All thirteen misses can now be reproduced after examining the data. The [frozen comparisons](#testing-new-blank-starts) retain their original scores.

![Period coverage from 128 to 1084 by residue modulo 64. The joined graph gains residues 20 and 36. Its last gap is 868.](periods.png)

In this chart a colour marks the first graph that has an order at the stated period. Matching the period alone is relatively easy. The blank highway can follow a different order at that same period. The narrower 16-decision family fills 868 outside the three graphs shown.

## What is proved

An opening specifies the first decisions when the finite palette is repeated indefinitely from colour zero. For example, repeating `LLRLRRLLLRLL` supplies the opening `LLRLRRLLLRLLLL`. Each theorem holds for **every** nonempty palette with its specified opening. Turning follows the old colour, then the colour advances by one modulo the palette length.

Periods below refer to displacement $(-2,+2)$ in the south-facing proof frame unless shown otherwise. A different turn order means a different chronological sequence of left and right turns even after a cyclic change of starting point. Reflections and time reversals are never used to obtain a match. Two distinct painted boards with the same cyclic turns count only once.

| Required opening | Result | Evidence |
|---|---|---|
| `LLRLRRLLLRLLLL` | For $P\ge872$ a least period $P$ exists exactly when $4\mid P$. | [Lean spectrum](lean/Parity.lean) |
| Same 14 decisions | At least $64\cdot16^{\lfloor(P-872)/128\rfloor}$ orders at each such period. | [Lean multiplicity](lean/Cofinite.lean) |
| Same 14 decisions | At least $\lceil64\cdot5.3746^{(P-872)/64}\rceil$ orders at each such period. | [Mathematical argument](METHOD.md#weighted-returns) with [executable exact-integer checks](gain.py) |
| `LLRLRRLLLRLLLLRR` | For $P\ge808$ a least period $P$ exists exactly when $4\mid P$. In particular 868 has at least 4,096 orders. | [Lean spectrum at 808](lean/Earlier.lean) |

The stronger exponential bound uses several kinds of return trip. Its base exceeds the 5.36633461… asymptotic growth factor of the earlier nine-decision graph per 64 steps. The new bound concerns a narrower palette class. It gives no ratio between neighbouring counts and no growth estimate for the total number of possible highways. The independent Lean proof uses the smaller uniform bound.

## Recovering the original blank observations

The independent scalar checker reproduced all three [input certificates](inputs/) byte for byte. For each we extracted a periodic layer pattern, rebuilt a finite north-facing seed and compared every cyclic turn and old colour. The blank start and the painted start share a travelling order. Their initial evolutions differ.

| Blank rule | Period | First positional clock | First full read clock | Cut | Rank in the indicated graph |
|---|---:|---:|---:|---:|---:|
| [`LLRLRRLLLRLLLRRLLR`](seeds/LLRLRRLLLRLLLRRLLR.json) | 424 | 914,368 | 914,583 | 157 | 365 of 728, first |
| [`LLRLRRLLLRLLLLLLRL`](seeds/LLRLRRLLLRLLLLLLRL.json) | 552 | 346,999 | 347,262 | 184 | 41 of 20,412, second |
| [`LLRLRRLLLRLLLLLRRL`](seeds/LLRLRRLLLRLLLLLRRL.json) | 908 | 638,083 | 638,084 | 748 | 3,454,229 of 5,257,932, third |

Cuts are offsets from the recorded screen clock. Ranks start at zero and are local to the listed graph. The 908 record also has a different rank in the earlier direct 512-order construction. Its former broad lower bound of 1,722,368 used another set of choices. We do not add overlapping lower bounds.

The earlier 908 construction needed at most 14 departures per lane. In the two shorter observations a lane has **16**. At period 424 the necessary right turn on colour 13 also disagrees with the 908 opening. The missing ingredients are two different endings, both compatible with the earlier nine-decision machinery up to the point where they branch.

| Graph | Required opening | New feature | Selected counts, proved in Lean |
|---|---|---|---|
| [First](lean/FirstCounts.lean) | `LLRLRRLLLRLLLRRL` | 149-move ending at interface 9 | 728 at 424, 20,412 at 552, 16,818,635 at 808 |
| [Second](lean/SecondCounts.lean) | `LLRLRRLLLRLLLLLL` | 181-move ending at interface 32, plus 908 routes | 726 at 424, 20,412 at 552, 16,818,635 at 808 |
| [Third](lean/ThirdCounts.lean) | `LLRLRRLLLRLLLL` | Twelve entrances to the 908 return | 8 at 368, 48 at 480, 5,257,932 at 908 |
| [Joined](lean/JoinedCounts.lean) | Same 14 decisions | Four new rows return to interface 31 | 6,656 at 852, 7,083,628 at 908, 8,192 at 932 |

The two new endings are linked. Starting at interface 32 with gap 10, two familiar rows reach interface 9 with gap 8. Their cost is 32, exactly the difference between the endings. Any old approach to the 181-move ending therefore gives an equally long construction on the other palette by using the two rows and the 149-move ending.

## Testing new blank starts

The [first frozen plan](protocol.md) specified the primary and secondary samples for length 19. The [second plan](next.md) targeted three openings at length 20 after the first seven misses were studied. The timestamps and digests are local sequencing records. Each comparison tested the exact order and old colours of certified blank-grid highways. Neither comparison forecast which rules would reach a highway from blank.

| Sample | Literal starts | Certified highways | Earlier matches | Enlarged matches | Distinct orders matched / certified | Guard stops | Finite stops |
|---|---:|---:|---:|---:|---:|---:|---:|
| 19 primary | 16 | 12 | 10 | 10 | 5 / 7 | 3 | 1 |
| 19 secondary | 48 | 46 | 41 | 41 | 14 / 19 | 1 | 1 |
| [All 19](fresh.csv) | **64** | **58** | **51** | **51** | **17 / 24** | **4** | **2** |
| 20, first 15 of the 424 opening | 32 | 32 | 31 | 31 | 13 / 14 | 0 | 0 |
| 20, first 15 of the 552 opening | 32 | 25 | 23 | 23 | 13 / 15 | 5 | 2 |
| 20, 16-decision opening ending `RR` | 16 | 15 | 12 | 12 | 6 / 9 | 0 | 1 |
| [All 20](twenty/fresh20.csv) | **80** | **72** | **66** | **66** | **22 / 28** | **5** | **3** |

Orders can recur in several groups. Totals count distinct forward cyclic turn words in each full sample. All sampled rules within each length give distinct cycles under rotation and simultaneous interchange of L and R. The forecasts always use the literal rule phase.

The screen clock was at most four billion moves. The nine guarded walks were replayed on a wider grid, checking the earlier logged observations through each guard. All reached four billion with no candidate within the final 2,097,152-step probe. Those observations preserve the initial classification in the table. Separate expanding-path certificates address the long-term behaviour of these fourteen walks. [Length-19 guard replay](wider.log) · [Length-20 guard replay](twenty/wider.log)

## The switch and its four-lane version

The 372 and 1,092 observations share a pair of rows costing 40 moves. There are two possible states at each join and every input permits either output. A longer middle therefore gives independent binary decisions. Copying each row two cells to the left turns this into an 80-move pair suitable for a four-cell displacement in both coordinates. Three of the six new length-20 misses use these pairs after separating the two clusters horizontally. These explanations were obtained **after** the respective comparisons.

Every row below holds for all integers $n\ge0$ and every palette with the indicated opening.

| First observed period(s) | Required opening | Least period | Orders at least | Drift in proof frame | Lean |
|---|---|---|---:|---|---|
| 372 and 1,092 | `LLRLRRLLLRLLLLL` | $332+40n$ and $380+40n$ | $8\cdot2^n$ each | (−2, +2) | [Forty](lean/Forty.lean) |
| 1,584 | `LLRLRRLLLRLLLLRR` | $1104+80n$ | $2^n$ | (−4, +4) | [First doubling](fourlean/FProof.lean) |
| 588 | `LLRLRRLLLRLLLLRR` | $388+40n$ | $2^n$ | (−2, +2) | [Gate588](lean/Bridge.lean) |
| 808 | `LLRLRRLLLRLLLLLRRL` | $808+40n$ | $2^n$ | (−2, +2) | [Gate808](lean/Bridge.lean) |
| 2,236 | `LLRLRRLLLRLLLLLRR` | $1916+80n$ | $2^n$ | (−4, +4) | [Second doubling](longlean/GProof.lean) |

The 592-step miss exposed a restriction in the second classifier. Its last nine rows cost 104 moves. The classifier had used them only in certain branches, although their own decisions require just 13 letters. Attaching them throughout the 14-decision graph recovers the whole 592 order. The [executable count](data/counts.csv) at 592 rises from 1,008 to 1,952 and at 908 from 7,083,628 to 12,341,560. These later counts have separate row checks in [stretch.py](stretch.py). They are outside the frozen scores and the compiled Lean graph.

[All sixteen witnesses](data/matches.csv) include the remaining fixed endings and connectors. Each has a [portable painted seed](seeds/) and a blank certificate at [length 18](inputs/), [length 19](tests/) or [length 20](twenty/tests/). The ranks and literal comparisons are executable results. The Lean theorems justify the indicated prepared-start families independently of any blank-grid run.

## What to test next

1. Derive the weakest decision constraints for each row and gate automatically. A recogniser should carry those constraints through composition. This would have exposed the unnecessary restriction on the 104-move ending.
2. Freeze a recogniser built from those constraints and the separated switches. Test a disjoint length or a reserved set of cycles, with an independent baseline and separate denominators for rules and orders. Keep fixed endings learned from individual records visible as a distinct class.
3. Investigate blank entry itself. A recogniser for an already periodic order does not identify the finite configurations that lead into it. Use the first positional, pose and colour clocks to compare the earliest common local conditions. No positive lower bound on blank entry follows from the multiplicity calculations.

