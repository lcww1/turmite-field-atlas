# RLLLLRRRRR through 27 trillion moves

**Liam Welsh (lcww1) · 25 December 2026 · Ryzen physical walk with M5 Pro checks**

[Explore the waits](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/waits-27t/report/waits.html) · [Inspect the original pair](report/notes/prepared.md) · [Run five small examples](report/examples/check.py) · [Reproduce the checks](report/notes/replay.md)

**Side 152 held.** The original pair completed a full cycle of digits. At the 27-trillion checkpoint each cell had received ten visits. The digits were unequal for only 22 individual states and were equal at every home. The latest visits closed a new square which helps explain why a next visit is difficult. On other placements of the same pattern, earlier traffic on the two circuits predicted the order of the waits much better than distance alone.

The [26-trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/retreats-26t/) and [release](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-retreats-26t-20261225) are public at revision [57f2a54](https://github.com/lcww1/turmite-field-atlas/commit/57f2a5477a1b0c51286034f227353434c881cd04). This study extends those results. The starting point for this line of research was Tim McNamara’s [slow-grower census](https://github.com/timClicks/turmite-autoresearch). Coordinates and clocks follow our study’s conventions.

## 1. The preparation at the original pair

At moves **26,738,158,958,461** and **26,738,158,958,462**, A (47,10) and B (47,9) read 9 and advanced to 0. Both digits still mean right. Each cell immediately west read 3 then 4 during this trip, ending at 5. Those two changes closed a four-pose circuit through the incoming headings just used. The trip began at 26,738,158,958,220 and lasted 588 moves.

[The ten-trip history](report/data/pair-history.csv) has four A-first visits with a one-move separation and six B-first visits with a three-move separation. The first A visit was at 7,988,597. The full counts are ten each at the final checkpoint. The [proof and reconstruction](report/notes/prepared.md) distinguish the empirical equality at home from the exact conditional restriction on a next visit.

[Prepared27.six](report/lean/Prepared27.lean) proves that while the two original circuits remain intact at successive homes, a trip reaching A or B requires **six earlier trips through (46,9,E) or six through (46,10,S)**. The two counts cannot be added together. Another original circuit change would end that test. Neither the phase-zero first switch nor the first digit split has happened at the original placement since the reference home. Its post-switch forecast clock has therefore not started.

## 2. What accounts for the waiting times?

[The registered forecast](report/notes/prediction.md) uses previous traffic divided by visits still needed to change turn, maximised over exposed sites on the two circuits. [The mechanism](report/notes/waiting.md) has two exact ingredients. The first link occurs at a turn change on a disconnected circuit. For the first digit split, the number of intervening trips missing both upward passages must be even under the measured starting phase. [Budget27](report/lean/Budget27.lean) and [Wait27](report/lean/Wait27.lean) formalise these statements. The numerical waiting time remains an estimate.

The new search found 91 placements at 59 distinct sampled homes. Nine placements repeated an earlier position and orientation. The stricter sample begins at 26.2 trillion after the forecast was fixed and excludes all 99 placements from the preceding interval. Every placement received a billion moves from its sampled home.

| Sample | Placements | First switches | Completed splits | Still equal after switch | Rank agreement | Correct side calls | Median factor error |
|---|---:|---:|---:|---:|---:|---:|---:|
| Development, 25–26 trillion | 99 | 63 | 58 | 5 | 91.6% | 50/52 | 1.50 |
| All new interval | 91 | 67 | 59 | 8 | 94.3% | 55/55 | 1.50 |
| Later and previously unseen | 70 | 54 | 49 | 5 | 94.6% | 47/47 | 1.46 |

In the stricter group the forecast ranked 1,328 pairs correctly, reversed 76 and tied one. It abstained on two of the 49 completed side calls. Of those 49 waits, 36 estimates were within a factor of two. Distance to the nearer circuit scored 89.8% for order and 3.52 for median factor error. Summed adjusted traffic scored 93.7% and also got 47 of 47 side calls. [All eight measures](report/data/comparison.csv) and the [four historical backtests](report/data/historical-scores.csv) show why traffic matters more than the small difference between traffic measures.

Across the 59 completed waits the gap ranged from **one to 61,165,655 trips**, with median 77,071. In 53, neither digit was visited on an intervening trip. One wait began with a passage already linked. In the remaining 58, the first new change used a top-ranked site 33 times and a top-three site 54 times. Typically about 58% of the total wait had passed before that first change. The [small example](report/examples/cases.json) separates the temporary link on trip 108, the enduring link at the end of trip 126 and the split on trip 127.

The largest timing error, a factor of 18.33, involved two passages sharing one circuit. In an [exploratory follow-up](report/notes/restart.md) across all six intervals, recomputing the estimate when the circuits first separated improved **20 of 22** estimates of the remaining gap. This is the leading candidate for the next prospective test. All intervals belong to a single walk and observation windows can overlap.

## 3. Centre reconnection and retreat

The first switch on the original 227 approaches occurred at (38,1,E) on move **26,085,278,653,771**, on visit four, reading 0 in phase 4 as predicted for that site. The centre circuit moved from radius 38 to 36. The lowest bound in the original table belonged to a different approach. The bound did not select the winner.

There were 58 temporary or lasting joins in 39 relevant centre trips. Thirty-three trips joined and lost the connection before the next home. Two openings lasted into the next trip and produced four physical hits at **(44,0,S)**. The marker (48,10,N) was never reached.

| Opening trip starts | Opening read and offset | First hit | Second hit | Radius after second hit trip |
|---:|---|---:|---:|---:|
| 26,128,437,782,900 | 4 at +1 | 26,128,437,783,136 | 26,128,437,783,588 | 43 |
| 26,143,517,108,156 | 0 at +5 | 26,143,517,108,416 | 26,143,517,108,932 | 42 |

The first opening was preceded by a miss at radius zero. A route can reach (0,−1) without reaching (0,0,N). The low inlet (42,1,E) occurred twice. The high inlet (42,22,S) did not occur.

The [ordered radius tests](report/data/prospective.csv) accounted for 32 of the 33 misses, with 30 final cuts and two detours. The one unclassified trip began at 26,128,316,481,244. A four-step shortcut replaced eight old steps. The old minimum at (24,−3,W) was reached after 107 steps instead of 111. [Shortcut27](report/lean/Shortcut27.lean) proves a sufficient condition developed after seeing this case. It does not alter the prospective score.

The translated search recorded 19 formations of the exact eight-pose shape. Four missed connections ended further from home, as in the two published examples. The new poses and radii were (−10,12,S) 11→12, (−2,14,S) 12→14, (5,19,S) 17→19 and (1,6,E) 5→6. [Independent replays](report/data/independent.log) checked the enclosing blocks. These examples occur away from the original marker.

## 4. Physical endpoint and next observations

The [block audit](report/data/blocks.csv) matched all 100 ten-billion-move blocks, 1,119,896 outer events and 73,252,301,640 home departures. A further vector-based implementation verified 11 selected blocks. The [53 Lean modules](report/data/proof.log) passed kernel checking. Of 915 runs of twelve long trips, 775 touched height four. At most eight consecutive initial trips reached that height, at most four had one excursion each, and at most two matched the prescribed entries and landings.

The 352 monitored gates recorded 72 departures on 32 sites, including 20 outward moves across five home trips overall. No departure occurred on the perimeter, reverse path or western approach. All 101 frozen copies reproduced the [conditional 152-move approach and 570-move crossing](report/data/conditional.csv). **Neither side 153 nor side 154 occurred naturally.** The natural test still requires the landing (−56,76,N), then 570 moves to (77,−77,S) with the prescribed reads and turns.

The [restart checksums](report/resume/state.sha256) agree on the two machines. The walker is at (2,2,N) four moves into the trip from **26,999,999,999,996**. This record ends at 27 trillion moves.

1. Track the [four local circuits](report/data/junction.csv) and both six-trip counters. Eighteen exposed headings remain. The smallest computed bound is trip 31 at (46,14,S), on the second visit, reading 0 in phase 4. If (47,10,E) makes the first original switch, its bound including the new square is trip 40. These are earliest allowed trip numbers from the final home.
2. Run the [proposed prospective reset test](report/notes/restart.md), scoring the remaining wait from the first separation and keeping the original forecast fixed.
3. Continue the centre, both inlets, marker and side monitors. The rebuilt [radius-34 family](report/data/next-seeds.csv) contains five circuits with 820 poses, 796 sites and 194 approaches. Its least bound is 34 completed trips at (48,10,S) on visit three in phase 4. The south heading differs from the marker heading.

## Check the results

[Five examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-waits-27t-20261225/five-examples-27t.zip) · [Full run and reproduction package](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-waits-27t-20261225/ryzen-twenty-seven-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

From the study directory in a checkout, the first two commands check the examples and the frozen specification. The last requires Lean 4.35.0. The full native and numerical checks require the release archive, including its original directory layout.

```sh
python3 -B report/examples/check.py
(cd report && shasum -a 256 -c reference/registered.sha256)
sh report/lean/check.sh
```

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/waits-27t/) · [Reuse and attribution](../../../REUSE.md)
