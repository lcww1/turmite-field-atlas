# The first clock failure and a 60-move loop

17 December 2026 · [Method](METHOD.md) · [Reproduction](REPLAY.md) · [Scores](output/results.json)

The two predicted durations for the 19-letter rule **LLRLRRLLLRLLLLLLLLL** first failed at **x = 135,608**. That lies inside the [original window](prior/next.md) of 134,767 through 137,715. It is two columns before the centre of the [supplementary window](plan.md), which allowed a margin of 500. The clock failure occurred while every measured geometric and area prediction continued to hold.

The extension reached column **138,000** on move **189,374,153,779**. The visited set contained **19,040,498,808** sites including the arriving head at (138,000, −137,959) east in the fixed half-turned frame. No guard fired. This is a finite result. Whether the blank walk ever reaches a highway is still open.

## The result on unseen columns

A crossing begins at first arrival in column x and ends at first arrival in x+1. The earlier study tested what happens after a doubling column b = 90 + 3·2ᵏ. Set D = b(k)−b(k−1) and j = x−b. At k = 15, b = 98,394 and D = 49,152. Let d be the number of moves in the crossing. The two candidate values are

    d(x−D) + 16D    or    d(x−D) + 20D.

The earlier record covered j = 1 through 17,710. It correctly chose one exact value on each of those crossings. The extension tested all 21,895 subsequent crossings through x = 137,999. The pair succeeded on **19,503 more consecutive crossings** and failed on **all 2,392** from x = 135,608 onward. Its full successful prefix therefore has length 37,213. Within the original break window itself the pair succeeded 841 times in 2,949 crossings.

![Cross-scale duration differences and exact forecasts before the first failure.](output/break.png)

| Forecast | Before the registered window, 18,662 | Before the observed break, 19,503 | All new crossings, 21,895 |
|---|---:|---:|---:|
| Either duration accepted | 18,662 | 19,503 | 19,503 |
| Linear selector | 17,977 | 18,760 | 18,760 |
| Median selector | 17,570 | 18,337 | 18,337 |
| Always shorter | 16,732 | 17,481 | 17,481 |
| Previously successful inherited duration | 1 | 1 | 1 |

The [frozen linear selector](output/predictions.csv.gz), fitted on two earlier scales, hit 96.19% before the observed break. It chose the longer duration correctly on 1,822 of 2,022 long crossings and incorrectly on 543 short ones. The older median selector missed more long crossings but made fewer false calls. The panel ending at the observed break is a diagnostic subset. The fixed 18,662-crossing panel avoids choosing an endpoint after the result.

The **single inherited formula failed immediately**. It doubles the increment measured between the previous two scales. The failure on scale 14 had already made that increment unsuitable at j = 17,711. On the first new crossing it predicted 2,147,250 moves. The measured value 2,147,370 was exactly the shorter option. On only one new row, x = 116,586, did this single formula even propose one of the two candidates. It was correct there. See the [row residuals](output/scores.csv.gz) and the [independent arithmetic check](checks/crosscheck.log).

## What broke first

The last successful crossing, x = 135,607, took 2,719,026 moves. Its read counts had already departed from the ordinary prediction by one extra read of old 4 and one fewer of old 5. Both colours turn right. At x = 135,608 the ant took **2,710,090** moves, 34,188 above the short option and 162,420 below the long one. It made 16,778 more right turns than expected, and its maximum distance behind the front exceeded the prediction by 2,814. All three measurements first broke together. The earlier scale had changed duration and right turns one crossing before reach changed.

| Scale k | First offset F | First failing column | Duration error against short option | Right-turn error | Reach error |
|---:|---:|---:|---:|---:|---:|
| 13 | 9,304 | 33,970 | −8 | −2 | 0 |
| 14 | 17,711 | 66,953 | −60 | −18 | 0 |
| 15 | 37,214 | 135,608 | +34,188 | +16,778 | +2,814 |

F = 37,214 is close to 4 × 9,304. An exact recurrence would miss by two, and the earlier two-scale differences vary considerably. Across [all eleven observed breaks](output/breaks.csv), the first failing histogram was closest in absolute error to profile B. The scale-15 prefix had 14,753 A and 14,753 B labels, with A immediately before the break. All three [secondary boundary checks](boundary.md) succeeded.

## A square in the current colour populations

![The four observed colour-population states and their transitions in a short sample.](output/square.png)

At each scale compare the change since the reset in the number of sites of colour 7 with the corresponding change on the previous scale. Do the same for colour 9. Dividing both differences by D gives two coordinates. On scales 5 through 15 they occupy the four corners of the unit square from j = 2 through F−1 and change one coordinate at a time. Moving up selects the longer duration. The first departure from this square coincides exactly with F on all eleven scales.

A stricter test adding the populations at colours 5 and 11 gave a one-crossing warning eight times. In the other three cases it failed at F. On the latest scale the warning at j = 37,213 was exactly the value +2 in the earlier [inventory prediction](inventory.md). The core square survived because the exceptional read transfer changes neither of its coordinates.

With the three early exceptions at j = 1, 2, 9 and the final transfer at j = 37,213, **37,209 of 37,213** crossings matched one of four exact histogram changes. A/B and C/H each alternate over the exact matches, and the classified prefix agrees with all 17,710 labels of the preceding scale. Omitting reads at old 8 and 10 from the measured duration makes the difference a constant 15D from j = 10 through F−1. Alternatively, correcting elapsed time by twice the change in the colour-9 and colour-12 populations gives the [endpoint identity](link.md) from j = 9 through F−1. Both relations first fail at F on all eleven scales.

[Inventory.lean](proof/Inventory.lean) proves the physical population-count identity and the clock and transition consequences of the four profiles. Its local results allow a transfer between 5 and 4. The profiles and the range on which the population coordinates stay on the square remain empirical. These are diagnostics of completed crossings, so their success cannot be counted as advance prediction.

## Why the previous scale lost exactly 60 moves

At j = 17,711 we recorded every old read on three crossings. All three had the same westward reach of 10,692 columns. Their fixed pieces and lower excursions agree under the usual insertions. The difference lies in the first upper excursion.

| x | Whole crossing | First upper excursion |
|---:|---:|---:|
| 42,377 | 967,782 | 374,162 |
| 66,953 | 1,360,938 | 423,254 |
| 116,105 | 2,147,370 | 521,558 |

The [exact string comparison](checks/join.log) shows how a change of contact produced the defect. At upper offset 302,933 the smaller crossing reads 5, the larger two read 4. All turn right. At offset 316,122 the larger trips insert 12,288 or 36,864 copies respectively of the four-read descent 5, 7, 7, 5. Each copy drops two rows.

After allowing for that descent, the smaller trip returns at offset 316,437 to the site it read at offset 302,933. Its old colour is now 6. It executes a 60-move loop on 24 cells and returns to that site facing the opposite way, reading 7. The taller trips keep the two contacts on separate rows, read 5 instead, and depart south immediately. Removing the loop and making the two indicated label changes reproduces both larger upper read strings exactly with their respective descents. The loop contains 19 right turns. Replacing 7 by 5 restores one, accounting for the net loss of 18.

[Return.lean](proof/Return.lean) verifies this local 60-move loop by kernel reduction and proves the translated result for any tape with those 24 specified colours. The [captured traces](output/capture.bin.gz) supply the actual entry. Comparing 66,953 to 116,105 directly, five insertions reconstruct the full 2,147,370-byte result. No equivalent cause has yet been demonstrated for the much larger defect at x = 135,608.

## Geometry, exceptional strips and limits

All **137,860** crossings starting at x = 140 or later met the earlier gate, area, pose, confinement, 8g ≤ d ≤ 14g and two lower passage tests. The second upper trip took 18 moves at even x and 6 at odd x except for the eleven specified doubling columns. [Detailed definitions](METHOD.md)

All eleven previously stored exceptional read-string hashes matched. Four strings had already been measured. The seven others, totalling **3,436,554** read bytes, had previously been predicted from the tile programme and checked only by colour totals. Reconstruction of the gate field matched all **589,613** specified site values across the eleven strips. The [chronological and site checks](output/tiles.csv) leave unspecified cells unconstrained.

The from-blank replay used a wider guarded version of the earlier packed implementation. The first 116,105 crossing records agreed in every common field. This checks storage and instrumentation consistency. It is one implementation family, with no independent simulation beyond 68,000. The largest observed lag was 32,731 against a guard of 46,976, and 11 against 128 below row −128. Peak resident memory was 4,118,183,936 bytes. [Run receipt](checks/elapsed.log)

The most useful next test is to capture the paired upper passages around x = 135,607 and 135,608, plus their smaller-scale partners. Compare the first changed turns and reused sites after removing the simple vertical repetitions. This would test whether another contact change explains the new failure. For the all-time highway question the main open premise remains the identity of the first exit from the old-site pocket.

