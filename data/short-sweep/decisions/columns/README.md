# A predictable clock inside an irregular turmite

16 December 2026 · [Method and proof boundaries](METHOD.md) · [Reproduction](REPLAY.md) · [Forecast scores](output/test15.json)

The 19-letter rule **LLRLRRLLLRLLLLLLLLL** was the unresolved start in the [earlier selected growth study](https://github.com/lcww1/turmite-field-atlas/tree/4cd95bac23cceff39930fbfdaf13c739da95187b/data/short-sweep/advance/growth). The area acquired per column looked simple. The waiting time did not. Extending the walk exposed a repeated sequence of short and long crossings. **Every one of 17,710 exact duration forecasts succeeded** on the next scale, spanning 33,398,922,216 physical moves. An earlier test also located a clear failure of the rule when the comparison is pushed too far.

The infinite behaviour from blank remains open. The main theoretical advance is a precise exit question that would settle it. Separately, a five-column strip of old colours explains why certain crossings cost exactly 16 extra moves per doubling. The local strip mechanism is proved in Lean. Its repeated production by the blank walk is conjectural.

## What was measured

The head starts north on blank. Turn on the old colour, advance it modulo 19 and move one square. Report all positions after a fixed half-turn, so the initial direction in the tables is south. Write T(x) for the number of physical moves to the first arrival in column x. A(x) counts all visited sites including the arriving head. For the crossing starting at x let d be the change in T and g the change in A.

| Column reached | Moves T | Visited A | Arrival |
|---:|---:|---:|---|
| 140 | 1,789,227 | 33,838 | (140, −99) east |
| 60,000 | 35,832,480,211 | 3,598,487,808 | (60,000, −59,959) east |
| 68,000 | 45,912,843,391 | 4,622,283,808 | (68,000, −67,959) east |
| 116,105 | 134,614,755,369 | 13,477,428,152 | (116,105, −116,064) east |

All **115,965** measured crossings from x = 140 through 116,104 matched the proposed entry (x, 41−x) east, the following gain and area formulas, and 8g ≤ d ≤ 14g. Across the whole record d/g ranged from 8.001473… at 98,396 to 13.668337… at 11,281. This is a finite range.

    g(x) = 2x − 28 + 7(x mod 2)
    A(140+n) = 33,838 + 251n + n² + 7⌊n/2⌋

The [original test](plan.md) froze x = 30,000 through 59,999. All 30,000 fresh crossings passed every stated geometry, gain and clock check. Their d/g range was 8.002945… at 49,244 to 13.659250… at 42,505. All 30,000 prior entries and all 60,000 entries of two separate physical replays matched. The [edge](pilot.md), [intermediate](middle.md) and [six-phase](gates.md) tests used different pilots. All 11 additional edge checks passed on 57,000 crossings. The intermediate cuts passed on 59,487 crossings and the final cuts on 57,000. See [scores](output/results.json).

## How to isolate the unresolved motion

![Two observed crossings share the same gate formulas yet make very different trips through previously visited sites.](output/gates.png)

Every observed crossing from x = 140 has a prescribed initial climb, an irregular passage over old sites and a prescribed 181-move ending. The thickly visited interior is confined to a finite polygon. Its first exit was always at (x−10, 16−x) south. A reference trajectory with that passage omitted has an exact six-phase schedule. Its reduction uses bounded integer checks and a proof by shifting ordered visit lists.

[FiniteExit.lean](proof/FiniteExit.lean) proves the ant must leave the polygon. If the actual first exit keeps using that particular pose, the exterior propagates, area follows the formula above and the walk can never become a highway. This implication requires no upper bound on d. Two old reads at each crossing give a second proof via the [companion memory theorem](proof/north-lib/TurmiteLean/Highways/Memory/Remote.lean) and a [proved translation of coordinates](proof/North.lean). The [method](METHOD.md) separates the finite calculations, formal implications and open hypothesis.

## Forecasting the duration across scales

Set b(k) = 90 + 3·2ᵏ, D = b(k)−b(k−1) and j = x−b(k), starting at j = 1. Compare d(x) to d(x−D). Before a scale-dependent break, the difference appears to be exactly **16D or 20D**, and the choice repeats the preceding scale’s choice wherever both apply.

![Moves per new cell and differences between scales, with the 6,000-crossing test and the first failure shown.](output/clock.png)

* At k = 14 the [two-choice test](scale.md) succeeded on all 6,000 crossings from x = 60,000. Changes in the number of right turns were exactly 6D, and the maximum distance west of the front repeated exactly. A local median classifier picked the correct individual duration 5,601 times, versus 5,378 for always choosing the shorter one.
* In the following 2,000 crossings just 954 matched the two choices. The first failure was x = 66,953, or j = 17,711, inside the registered break window. The right-turn count broke there too. Westward reach first broke one column later. The first failure had duration 60 moves below the smaller choice and 18 fewer right turns than forecast. [Scores and failures](output/scale-results.json)
* At k = 15 an inherited choice allowed a single exact forecast from two earlier scales, d(x) = 3d(x−D) − 2d(x−3D/2). [All 17,710 values](output/next.csv.gz), the two alternatives and [scoring rules](next.md) were frozen before the new walk. All [17,710 individual scores](output/scores15.csv.gz) matched at x = 98,395 through 116,104. Rights, reach, gain and pose all agreed. Always taking the smaller branch would have hit 15,879 of them and missed 359,989,248 moves in aggregate. The new panel ends at the last previously successful offset. It does not reach the next predicted break.

The [second scorer](source/independent.py) sums 20 departure counters to reconstruct every duration and uses the literal word to recount right turns. It independently checks all frozen columns, references and alternatives. There was one blank integration beyond 68,000, with complete agreement on the overlap and no guard violations. The [verification log](checks/independent.log) lists all three profile exceptions. The largest measured lag behind the front was 32,731 columns against a guard of 34,176, and 11 below row −128 against a guard of 128. [Replay details](REPLAY.md)

### Three exceptions in a separate read-count test

The [supplementary profile model](profile-plan.md) classifies changes in the number of departures at each old colour. It distinguishes virgin sites from old colour zero, yielding 20 counters. Multiply the proposed profile by D and compare with the observed change since the corresponding column one scale earlier. A, B and C give the smaller duration. H adds 2D each at old colours 8 and 10 compared with C, both left turns.

At k = 15 the [profile assignments](output/forecast15.csv.gz) give **17,707 exact vectors out of 17,710**. The table lists every nonzero error as observed minus proposed, indexed by physical old colour. All three preserve the total number of moves and right turns.

| x | j | Label | Exact duration | Old colour and count error |
|---:|---:|---|---:|---|
| 98,395 | 1 | B | 1,574,466 | 4 +2, 5 −2, 7 −49,152, 8 +49,150, 10 +2 |
| 98,396 | 2 | C | 1,574,402 | 5 +2, 9 −2, 10 +49,149, 11 −49,150, 12 +1 |
| 98,403 | 9 | H | 1,968,030 | 10 −2, 11 −2, 12 +2, 13 +2 |

These offsets were exceptional on earlier scales. The normalised sequence assigns the first two labels by convention and rounds the other vectors. Its 17,710 label matches should not be counted as exact vector predictions. Reusing the earlier exceptional slopes and residuals repairs all three retrospectively. In the [earlier records](output/profiles.csv), the A/B subsequence and the C/H subsequence both alternate, and the sequence is nested up to the first failure at each scale. This is a descriptive constraint on histograms, with no assertion of identical time order.

For k = 5 through 14 the [first breaks](output/scales.csv) were j = 36, 70, 142, 283, 593, 1,104, 2,359, 4,426, 9,304 and 17,711. Only the last equals a Fibonacci number, F₂₂. Neither a Fibonacci recurrence nor exact fourfold growth every two scales fits these data. [Checks](checks/profiles.log)

## The cost of a marker

![Three patterns of old colours and the paths through them. One marker costs 40 moves and two plain pairs cost 24.](output/tiles.png)

After the initial climb, measure the time from first touching row −4 until reaching the next column. Its usual value is 6x + 117 + 20(x mod 2). At b(k), k = 5 through 15, there is an extra delay of 12·2ᵏ + 16k − 40 moves. These 11 columns are the only exceptions in the observed panel. The recorded full paths at four of them localise the delay to a second upper excursion. A tile fits across just five columns. Each marker adds a 16-move detour on the ascent. A stack with k−1 markers gives the exceptional clock

    d(b(k)) = 20b(k) + 16k − 370.

The construction reproduces all 511,176 stored chronological reads of the four complete exceptional traces at k = 5, 6, 7 and 13. The full 20-component count vectors match through k = 15. The [supplementary prediction](resetpath.md) for the last count vector was recorded during the new walk while it was still at x = 94,222. The [additional clock predictions](reset.md) at x = 98,392 through 98,394 and the later rare-colour prediction at x = 98,394 were recorded separately. At x = 98,394 the 393,416-move delay, 1,967,750 total moves and 786,961 right turns all agreed. At x = 98,396 the predicted d−8g = 290 agreed. The counts alone leave the order of the reads unresolved. [Detailed check](checks/resetcheck.log)

[Stack.lean](proof/Stack.lean) proves the durations for every order of the two repeating tiles with the same cap, including their tape changes between passes. It also proves a conditional obstruction to an eventually affine duration on every residue class of any fixed width. The result targets individual crossing clocks. Separately, the [finite second-difference check](checks/independent.log) found no width q from 1 through 57,932 satisfying d(x) + d(x−2q) = 2d(x−q) on all of the final 100 crossings. A later onset or wider schedule remains possible. Whether the input tiles always form is open.

## Positive control and next decisive tests

Appending one L gives **LLRLRRLLLRLLLLLLLLLL**, the established 78-column example. Starting at 608,405 moves, its block durations are 366,272 + 136,968n and its limiting discovery rate is 91/878. Both walkers matched all 49 available block starts through x = 4,000 including the area and pose. The [control replay](checks/control.log) matched all 18,078,518 captured post-entry labels, including 14 full blocks. The [polygon verification](checks/polygon.csv) reproduces 175,395,705 bounded read checks. [Control.lean](proof/Control.lean) proves descent for the sector map and exclusion of a translating tail given the visit-list certificate. The polygon comparisons are external.

1. At the exceptional columns, test the five-column **input tape** directly and the predicted [chronological digests](output/resetpath.txt). Trace the origin of each marker backwards. Even a count of the marker tiles would suffice for the clock if the cap and lower paths hold.
2. For general columns, find an invariant forcing the first lower exit. The [two upper passages](METHOD.md) reduce the area requiring investigation, with their stronger exit conditions. A proof here would answer the highway question even if the timing forecasts later fail.
3. The frozen next break window is 0.37 through 0.40 times 98,304 in j, or x = 134,767 through 137,715. No result here reaches that window. Extend the guarded walk through the window before attempting a new fit. Independently verify the part beyond x = 68,000 where this study has one physical integration.

