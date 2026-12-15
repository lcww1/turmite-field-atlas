# The 69 held-back phases at eight trillion moves

15 December 2026 · [Frozen design](freeze/README.md) · [Exact predictions](freeze/predictions.csv) · [All outcomes](analysis/tables/stops.csv) · [Numerical results](analysis/tables/endpoint.csv)

**Pooling produced smaller errors on the other phases.** At 8T, across all 21 represented cycles, the pooled forecast missed by 0.3156% on average and the fixed ⅔ forecast by 0.3838%. The difference favoured pooling in every single-cycle deletion. The earlier advantage of fixing the exponent did not replicate.

Of 69 starts, **67 stayed compact** by the prespecified test. One entered a highway. One hit the two-billion-site guard. The primary run added 409,591,934,437,888 physical moves. A separate continuation showed that including the stopped phase would leave the conclusion unchanged.

## What the comparison measures

The [original 22 walks](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/eight-trillion/#forecast) had one representative per cycle of turn letters. The [reserve](https://github.com/lcww1/turmite-field-atlas/tree/a2151e358eb8c44a4665e0f94de58a948829fbbe/data/short-sweep/eight-trillion/depth/analysis/reserve) contains every other compact phase from two trillion moves. The 69 starts span 21 cycles. One cycle, `LLLLRRLR`, had no second compact phase. The groups share rules with the earlier study. This tests transfer between phases of related walks.

Count distinct sites including the origin and the current head. For each forecast multiply area at 2T by (horizon / 2T) raised to the chosen slope. Here T means a trillion physical moves. **Fixed** uses ⅔. **Pooled** uses the mean previous doubling slope across all compact words outside the target cycle. **Own** uses the target’s own previous doubling. **Earlier decade** uses the outside-cycle mean from 100 billion to 1T. All estimates stay at their 2T values at both scoring horizons.

The signed percentage error is 100 × (prediction / observed − 1). The score uses absolute errors, averaged first within each cycle and then across represented cycles. The primary difference is **pooled minus fixed** for walks still compact at both horizons. Positive favours ⅔. The strong replication criterion requires more than +0.03 percentage points at 8T and a positive result after each single-cycle deletion. This is a practical threshold, with no significance level implied.

## Scores

| Walks | Time | Count | Weight | Fixed ⅔ | Pooled | Own | Earlier decade |
|---|---:|---:|---|---:|---:|---:|---:|
| Compact | 4T | 68 | Cycle | 0.3372% | 0.3042% | 0.4978% | 0.3084% |
| Compact | 8T | 67 | Cycle | 0.3838% | 0.3156% | 0.8808% | 0.3455% |
| Compact | 4T | 68 | Word | 0.3487% | 0.3139% | 0.4744% | 0.3153% |
| Compact | 8T | 67 | Word | 0.4235% | 0.3406% | 0.8538% | 0.3633% |
| All known | 4T | 69 | Cycle | 2.6826% | 2.6447% | 2.8040% | 2.6475% |
| All known | 8T | 68 | Cycle | 2.7599% | 2.6820% | 3.1778% | 2.7092% |
| All known | 4T | 69 | Word | 1.7724% | 1.7381% | 1.8964% | 1.7395% |
| All known | 8T | 68 | Word | 1.8850% | 1.8033% | 2.3090% | 1.8257% |

[![Forecast errors at each cycle](analysis/models.png)](analysis/tables/cycle_scores.csv)

At 8T, pooling won in 13 cycles and the fixed exponent in 8. By word the split was 39 to 28. Dropping each cycle in turn produced a difference from **−0.0918 to −0.0499 percentage points**. All 21 cycles retained at least one compact phase. At 4T the difference was already −0.0331 points.

The original 22 representatives had a difference of +0.0601 points. Restricting them to the 21 shared cycles gives +0.0542 points. The reserve gives **−0.0682** on precisely those same cycles. The change of sign therefore persists when the cycles are identical. Averaging all 88 compact phases within the shared cycles, including the earlier representatives, gives −0.0366 points.

[All model errors and medians](analysis/tables/scores.csv) · [Paired wins](analysis/tables/paired.csv) · [Every omitted cycle](analysis/tables/omissions.csv) · [Original panel on the shared cycles](analysis/tables/panels.csv)

## A highway after 3.624 trillion moves

[![Visited territory and the first complete cycles of LRRLRLLR](analysis/exit.png)](../exit/README.md)

The word `LRRLRLLR` looked compact at 2T. Its previous doubling exponent was 0.66459. At move **3,623,949,267,462** the path began repeating, eight east and eight south every 1,580 moves. The complete events, including incoming heading and old colour, repeated from the following move. Detection came 3,556,602 moves after the positional onset when the walker approached the grid margin. The ant was still inside the grid.

The full independent run from blank agreed at 91 endpoint records. It compared the whole rectangular field, including the virgin/departed distinction, at 2T, 3.6T and detection. The final array held 1,560,698,534 entries. Reconstructing the last eight million moves gives the same final failures of position, heading and colour. A separate 3.6T restart checked all 23,952,824,064 remaining moves and recovered the same onset. The [compact witness](../exit/README.md) and [Lean verification](https://github.com/lcww1/turmite-lean/tree/311e11f12348f532ba13474dce2472d72ba96df5/studies/short-sweep/exit) establish continuation once the recorded hypotheses hold. Lean does not certify the entire approach from blank.

Each period adds 196 sites. The exact counts are 47,272,716,825 at 4T and 543,475,248,449 at 8T. The latter count is over 500 times the fixed forecast. It is essential to distinguish forecast quality within compact growth from the much larger error caused by a change of regime.

## Censoring, warnings and sensitivity

`LRLRLRRL` reached the site guard at 7,967,981,613,824 moves. The periodic guard check recorded 2,000,000,030 sites. Its exact 4T area remains eligible. Its missing 8T area stays out of the main test. In a [separate continuation](analysis/guard/PLAN.md) the scalar engine covered the remaining 32,018,386,176 moves and reached 2,005,039,921 sites. The stop was preserved and the main results were computed without this area.

With the extra area included, the measured doubling exponent was 0.66839, and fill was 0.7433. It passed the compact test. The [sensitivity analysis](analysis/guard/sensitivity.csv) gives 0.3186% for pooling and 0.3886% for ⅔ across 68 compact phases. The gap is −0.0700 points and the range after dropping a cycle is −0.0937 to −0.0519.

The [warning rule](analysis/tables/warnings.csv) uses the slope between successive samples spaced every eighth of a doubling. It flags slopes outside [0.50, 0.85] or fill below 0.55. Observations end at the physical stop. A true warning must precede the positional onset. The highway had no such warning. Its last scheduled observation before the exit was at 3,363,585,661,015.

There were **zero warnings at 1,162 scheduled checks**, including the 2T baselines. On the 67 matched walks the mean absolute departure of the doubling slope from ⅔ was 0.00598 at 2T, 0.00483 at 4T and 0.00373 at 8T. The mean percentage change in area divided by t^(2/3) was +0.2054% and then +0.1064%. Across the two doublings 27 walks rose both times and 4 fell both times. Averaging within each cycle over those same 67 walks gives 10 cycles up both times and 0 down both times.

[Signed changes by phase](analysis/tables/direction.csv) · [Cycle statistics](analysis/tables/stats.csv) · [Changes by cycle](analysis/tables/cycle_changes.csv)

## An exploratory question

Does a phase predict its relatives? Copying the measured growth factor of the earlier representative gave 0.5139% error at 8T. Borrowing from other cycles gave 0.5261% on average. The difference, other minus same, was +0.0122 points. It ranged from −0.0057 to +0.0599 under deletion of one target cycle.

The advantage changed sign when one target cycle was omitted. Matching by cycle alone gave no consistent improvement. This separate analysis uses already recorded 4T and 8T results for the original representatives. Its ratios were fixed after simulation began, before new 4T outcomes. It was outside the primary comparison. Each comparison uses the matching representative and all 20 alternatives among the shared cycles. The mismatch score averages the 20 individual errors. [Design and limitations](analysis/explore/README.md) · [Scores](analysis/explore/summary.csv)

## How much did the choice of representative matter?

This additional check was designed **after seeing the reversal**. Hold the 88 compact phases from the 21 shared cycles fixed. Choose exactly one per cycle and weight each possible panel equally. In 18 cycles the sign of the comparison depends on which phase is chosen. Across **2,407,897,497,600 possible panels**, 29.95% favour ⅔. Only 17.26% clear the original +0.03 threshold, and 10.00% give ⅔ a larger advantage than the actual original selection on these cycles.

The selection rule in the earlier study used hashes. This is a sensitivity calculation conditional on observed survival, without a sampling model or a significance claim. For this panel bank every individual absolute gap is less than 0.63 points. A mean above 0.03 on 21 cycles gives a total above 0.63, so dropping any one phase must leave a positive sum.

The [counter](analysis/src/panels.py) uses the stored decimal predictions and integer areas. It splits the cycles into two groups, lists the partial sums in each and counts pairs by binary search. It uses exact fractions for every pair near a rounding boundary. [Per-cycle ranges](analysis/explore/panel_members.csv) · [Exact counts](analysis/explore/panel_count.csv)

## Checks and limits

The [protocol](freeze/PROTOCOL.md) carries forward the [earlier physical tests](freeze/PLAN.md). A direct endpoint is compact if the last doubling exponent is between 0.58 and 0.76 inclusive and the fraction of the box visited is at least 0.45. A square veto requires fill at least 0.90, fourth-moment ratio below 2 and fourth angular amplitude at least 0.10. Physical stops and certified highways are classified separately. These are finite tests. They cannot establish an asymptotic exponent or exclude all longer highways.

- The study froze the roster, SHA-256 digests, schedules and forecasts before continuing the walks. Every saved input passed file checks and an overlap test spanning 250,000 moves on each side of 2T. The accelerated simulator was compared with literal updates, split runs and the classical 104-move positive control.
- No second stage began until every 4T outcome was recorded and the surviving 4T snapshots passed the integrity and extended heading checks. The second-stage run used only the original forecasts. Terminal observations and every 200-billion-move receipt are supplied.
- The online screen tests candidate translations through period 65,536. A separate period calculation on 2,097,152 outgoing headings at each endpoint would catch every immediate repeat with period at most 1,048,576. A positive needs a proof on all future sites. The [detected case](analysis/src/exitproof.py) checks both colour and visited status over all 337 relevant forward sites, including cells whose colour has wrapped to zero.
- The area recount uses four position parity classes, colour sums and turn counts. Boundaries come from four-neighbour flood fill starting outside the box. For large rectangles a [64-bit collector](analysis/src/frontier64.cpp) handles boxes above 2.1 billion entries. Its smaller-box output matched all 299,363 boundary sites in a 4T comparison. This change only affects shape extraction.
- [Golly 5.0 and the pinned TurmiteCore](analysis/src/bridge_check.py) agreed with the simulator at 16 offsets through 4,096 moves from each local starting field. The primary check covered 69 baselines, 68 physical 4T endpoints, 67 physical 8T endpoints and one detection state, or **3,280 state comparisons**. The separate guard continuation adds another 16. Only sites read within the verification window were needed to initialise each field. These checks cover the pose and colours on that projection. Historical territory was counted separately.
- The primary cohort, score and every deletion were independently recomputed from baseline areas and the new raw receipts. The [interim tables](analysis/interim/decision.csv) preserve the four-trillion decision point. `all` in the score tables means every area known to the primary experiment, including the proved highway. `matched` requires compact survival up to the stated horizon. The statistic `compact_all` uses the final matched cohort at every time.

## Reproduction

Run from this folder using Python 3.11+ and NumPy, with assertions enabled. These operations check existing evidence without replaying trillions of moves.

~~~sh
python3 -B analysis/src/review.py 8
python3 -B analysis/src/independent.py analysis/tables
python3 -B analysis/src/transfer.py --check
python3 -B analysis/src/supplement.py
python3 -B analysis/src/panels.py --check
python3 -B analysis/src/onset.py analysis/exit/blank-tail.zlib
~~~

With Matplotlib, regenerate the figures using `python3 analysis/src/display.py analysis` and `python3 analysis/src/model_plot.py`. A fresh rendering can differ in font metrics across machines.

The [forecast generator](analysis/reserve/forecasts.py) is preserved alongside its original input layout. The short reference to `forecasts.py` in the frozen design refers to that path. In [the decision table](analysis/tables/decision.csv) the field `stable` specifically tests whether every omitted-cycle gap is positive. A consistently negative result is coded zero.

The raw simulation uses C++17, zlib, Zstandard and the [driver](runs/src/supervise.py). It uses separately retained binary checkpoints. [preflight.py](analysis/src/preflight.py) checks the 69 input sizes and hashes using `freeze/inputs.csv` and calls the overlap test. Use that script for preparation. The old `runs/src/joins.py` is retained in the original source manifest and assumes a different input schema. The fresh start, measurement and Golly scripts require the external archive and local bridge. Do not write reruns into the signed evidence directories.

The [blank replay](blank/blank.cpp) takes [89 original sample records](blank/samples.txt), a fresh binary tail output, and the 2T, 3.6T and detection snapshots for comparison. It starts on an empty plane and uses none of those three snapshots as input state. The final eight million encoded steps are supplied losslessly compressed. [Execution log](blank/run.log) · [Exact stop proof](analysis/src/exitproof.py) · [Reproduction of the exit checks](../exit/Reproduce.md)
