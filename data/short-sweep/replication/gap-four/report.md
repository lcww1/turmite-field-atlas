# The gap-four test

**The proposed growth boundary failed on 11 of 21 new forecasts.** All 29 starting colours were observed. There were 27 direct finishes at 100 billion moves, two independently certified period-52 highways and no resource stops. The six earlier square exclusions and both highways were kept as controls.

Three of the five growing starts in the forecast panel now have [blank-start square proofs](SQUARE.md). The other two grew in bursts. Forecasting a crossing's internal offset was harder still. All three rules with a frozen offset provided later opportunities, but not one of 239 completed crossings passed the full test at that offset.

[![Phase outcomes and inset diagnostics](gap-four.png)](gap-four.svg)

## What was predicted

The [earlier census](https://github.com/lcww1/turmite-field-atlas/blob/a2151e358eb8c44a4665e0f94de58a948829fbbe/data/short-sweep/eight-trillion/census/report.md) fitted the boundary n ≥ 4g − 1 to 169 of 170 measured starts that initially had finite evidence only. The shorter cyclic distance between the two minority turns is g. A new gap-four panel asks whether every finite-only start changes from growing at length 14 to slow at 15. The [starting list](pre/gap-four-phases.csv) and [design](pre/PLAN.md) were frozen together before further outcomes.

The canonical length-n word is n−5 lefts followed by RLLLR. Start at colour K by rotating left K places. When marked, reflect the whole word, exchanging L and R. The resulting literal starts on a blank grid at the origin facing north. Read the current colour, turn, increment it cyclically and move one. Count the origin and final position among all visited sites, including any whose colour has returned to zero. S is the larger inclusive dimension of that visited box.

Let b = log₁₀(S₁₀₀ / S₁₀), using billions of completed moves. Slow means b < 0.20. The exact test uses S₁₀₀⁵ < 10 S₁₀⁵. At the boundary the label is growing. The two sensitivity thresholds use equivalent integer powers. These labels concern a single decade of observations. They imply neither permanent confinement nor an asymptotic exponent.

| Length | Forecast | Direct | Slow | Growing | Correct |
|---|---|---:|---:|---:|---:|
| 14 | Growing | 10 | 8 | 2 | 2/10 |
| 15 | Slow | 11 | 8 | 3 | 8/11 |
| Combined | | 21 | 16 | 5 | 10/21 |

Every label survives moving the threshold to either 0.15 or 0.225. The starts share two cycles, so treating the 21 outcomes as independent trials would overstate the evidence. A single contrary endpoint suffices to refute the proposed deterministic rule at this horizon. It fails at both lengths.

- [All 29 rows](tables/panel.csv) give the starting phase, reflection flag, prior status, forecast, measurements, sensitivity labels and board check. [Scores](tables/scores.csv) separate the two lengths and three prior statuses.
- [Physical samples](tables/samples.csv) contain area, dimensions, head and inclusive extrema. Every finite-only forecast was scored from a direct run, including the three cases for which we subsequently proved square growth.
- The [six excluded controls](data/atlas-roster.csv) all gave b near 0.5. The two [highway controls](tables/highways.csv) each translated by (−2,−2) in 52 moves. Checking began at move 1,000,000. Independent backward reconstruction gave positional onset 78 and pose and read onset 79 for both.
- With the older board limits [−16,383,16,384] on each axis, **18 of 27 direct finishers** fit. The nine overflows are exactly the six square controls and three newly proved squares. Both known highways had also exceeded that board by their detector checkpoints. Restricting a growth test to that board would have removed every one of these squares.

## Five growing endpoints, two kinds of timing

| n | K | S₁₀ → S₁₀₀ | b | Evidence |
|---:|---:|---:|---:|---|
| 14 | 9 | 384 → 750 | 0.29073 | Burst, then no further side increase for 60,792,991,676 moves |
| 14 | 10 | 35,359 → 111,807 | 0.49997 | Square from a checked entrance at 512,319 |
| 15 | 6 | 181 → 306 | 0.22804 | Burst, then no further side increase for 26,073,391,075 moves |
| 15 | 10 | 35,340 → 111,802 | 0.50018 | Square from a checked entrance at 12,434,411 |
| 15 | 11 | 35,359 → 111,807 | 0.49997 | Square from a checked entrance at 519,304 |

At (14,9) the first arrivals at 441 and 750 are only 2,876,258 moves apart. At (15,6) the first arrivals at 193 and 287 are just 524,786 moves apart. Continued visits to new sites inside the current dimensions remain possible. No permanent-growth claim follows for either walker.

A retrospective measure quantifies this distinction. Count the largest number of side increases inside a 900-million-move interval wholly within the scored decade, one percent of its duration. The two burst cases put 312 of 366 and 95 of 125 increases in such a window, respectively. The three square proofs give shares close to 2.04% each. With very few increases this statistic can mislead. For instance (14,5) puts both of its only two increases together. [Timing table](tables/onset.csv) and [extra first passages](tables/passage-events.csv).

These timing summaries were chosen after observing results. The wider panel of nine comprises the four LRR words, the two additional proved squares, plus three further independent single-step replays. We selected (14,5) for the nearly flat endpoint, (15,6) for proximity to the highest threshold, and (15,8) as the last still-running small finite-only case. All six power-of-ten observations for each of those three agree with the original runs.

## Three square certificates

All three previously finite literals are absent under both reflections from the pinned [non-highway roster](https://github.com/lcww1/turmite-highway-atlas/blob/13592433df3f1826b88122579bf0bfdd78a60628/data/coverage/evidence/non-highway-roster.csv) and from the earlier 83-entrance comparison. This identifies the change from that evidence base without claiming priority elsewhere. Their historical coverage depths were one billion, ten million and one billion moves in table order. In particular (15,10) reached the sufficient entrance after its earlier cutoff.

For each literal, four strips through the sides of a finite reference block can be lengthened indefinitely. The walker can double back across a strip seam. Checking two independently writable copies against the complete ordered list of exterior interactions establishes the substitution. A separate finite closure calculation verifies every required field label, including unreduced counts and first-visit flags. The written induction with executable checks gives area per move tending to **1/8** and box fill tending to **1** in each case. It has not been formalised in Lean.

The two words beginning LLL share their first nine turns. Their prepared shell blocks use only that shared prefix. The total moves and newly visited sites of corresponding blocks agree exactly. Yet the first longer-side gap in every block differs by 24 moves. That discrepancy precludes agreement of the eventual paths even allowing a time shift and lattice isometry. [Proof, queries and finite-seed consequences](SQUARE.md).

## Opportunity before offset

The four LRR literals alone qualify for the earlier two-write crossing test. T(s) denotes first arrival at side s. A crossing goes from odd s to s+1. Its candidate timing is 4s−4d−2 moves at inset d. A full match also requires the ordered raw reads and turns, pose, entry span, colour strips, exact landing and two precisely located prior writes with no other writes on the required support. [Full definitions](pre/earlier-plan.md).

We fitted d only from the last full match available by ten billion, saving [predictions](data/predictions.csv) before extending any of these four words. All four were at even sides at the cutoff and again at 100 billion. All reached the next odd side and its successor. There were no straddling or censored odd-to-even pairs. Each final wait for another odd side is [right-censored](tables/opportunity-censoring.csv).

| n, K | Next odd s | Moves after cutoff to s | Whole prior wait | Frozen d | Completed pairs | Full at d | Full at other d |
|---|---:|---:|---:|---:|---:|---:|---:|
| 14, 9 | 385 | 546,216,358 | 855,113,784 | 28 | 183 | 0 | 0 |
| 14, 13 | 343 | 835,215,338 | 1,017,797,953 | 83 | 43 | 0 | 9 |
| 15, 10 | 35,341 | 463,287 | 989,864 | None | 38,231 | — | — |
| 15, 14 | 143 | 4,006,067,739 | 4,466,394,173 | 37 | 13 | 0 | 3 |

Among eligible pairs the frozen test scored 0/226 at length 14 and 0/13 at length 15. Averaging the proportions equally by word or by family also gives zero. None of the 12 other-offset matches linked to a matching predecessor at the same inset. The no-forecast case is excluded from the 239-pair denominator and had no full match at any inset.

Two fixed timings passed, at (14,13) side 361 and (15,14) side 153. Both even followed the expected turns and landed correctly. Their ordered reads failed. The departure ledger recorded 11 and 5 writes, respectively, on the forecast support instead of two. This distinction matters because several colours can produce the same turn.

The no-forecast case gives a stronger warning. At (15,10) **every odd side from 77 onward** has the right timing for d = 5, yet every one fails the required raw prefix. The [marker calculation](SQUARE.md#the-same-crossing-time-can-come-from-a-different-mechanism) proves this continues indefinitely. The observation pass confirms it on all 38,231 late pairs. This is a retrospective mechanism result, with no change to the frozen forecast.

The first dense logger reached a grid guard on that rapidly widening trajectory. We restarted from blank on the tiled engine before freezing any later offset. The dense and tiled records agree through side 1,024. From there, an incompatible eight-read prefix suffices to rule out the full match at every admissible d. The early tiled pass continued through ten billion. The later full pass agrees on all shared arrivals and on 111,546 exact side markers from the proved entrance through 100 billion. The guard did not censor the analysis.

[Opportunities](tables/opportunities.csv) · [Per-rule outcomes](tables/crossings.csv) · [Fixed tests](tables/fixed-tests.csv) · [Compact pair ledger](tables/compact-pairs.csv)

## What to test next

1. Replay the two burst cases beyond 100 billion while retaining every first passage and centre of the visited box. Record separately when growth resumes and when a candidate strip interaction first closes. A long pause and a proved square are different kinds of evidence.
2. Port the two-copy substitution and finite support closure to the existing square proof framework. The 512,319-move approach gives a short first target. Use the pair with equal block costs and unequal clocks as a regression test.
3. Use independent colour and waiting-write evidence to predict insets. A timing-only rule already has an infinite counterexample here. Freeze any replacement on different cycles before seeing their outcomes.

In the separate [clockwise study](CENTRE.md#site-1859-and-the-forced-departure), site 1,859 was reached at move 5,422,266,453,993 without any change to the bounding box. [Reproduction](REPRODUCE.md) documents the archived observations, independent checks, limitations and code.
