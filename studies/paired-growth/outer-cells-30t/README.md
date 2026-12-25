# Which exposed cell changes first?

RLLLLRRRRR · 29–30 trillion physical moves · Liam Welsh (lcww1) · 25 December 2026

[Explore the cases](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/outer-cells-30t/report/explore.html) · [Six examples](report/examples/README.md) · [Methods](report/notes/methods.md) · [Predecessor proof](report/notes/predecessors.md) · [Previous public result](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/first-change-29t/)

**The ant finished 30 trillion moves on side 152.** The outstanding 570-move prediction is still conditional. Inside the rectangle, a visit to the western square shows how to remove impossible first switches. There is also a practical distinction between reaching a cell and changing its turn. Predicting the first event well can make the second prediction worse.

## A western approach with a compulsory predecessor

At 29,783,697,461,883 the ant read 6 heading east at (46,11). One move later it read 6 heading south at (46,10). Both advanced to 7. While the current protection holds, arrivals at the second cell require the first. If the visits continue undisturbed, on the fourth further pass the northern cell switches and the western square cell follows one move later. The [732-move trip](report/data/western-trip.csv) shows the order directly.

More generally, if the upstream cell needs at most as many departures to switch, the downstream one cannot switch first. The [Lean argument](report/lean/Forced30.lean) uses the excluded arrival heading and the unchanged upstream turn. Applying this test to the original sets [eliminates 88 of 191 outer approaches and four of 18 local ones](report/data/forced-approaches.csv). These are conditional exclusions, developed after seeing the trip. They leave 103 and 14 possibilities, some of which may still be inaccessible. All observed first visits and switches on 587 eligible forecast boards survived the filter. In the 205 supplementary control switches at C, the filter rejected 24 traffic predictions. Taking the next surviving choice corrected 19, lifting the retrospective count from 90 to 109. No gains were seen on the eight supplementary switches after observed separation. Keep this comparison separate from the original scores.

## Prospective replay test

Follow passages P and Q from a home at which the corresponding digits agree. The [original side rule](report/data/forecast.csv) was correct on 25 of 26 scored primary cases with separate circuits at opening. Four other new placements started on one circuit and later separated. At separation the side forecast was right on three of four. The first circuit to change was correctly forecast in all three cases with a unique first change. The fourth was a reunion. Updating the wait at the first changed home improved two of four estimates. The median error factor fell from 26.53 to 2.76 in that comparison. See the [individual histories](report/data/race.csv) and [summary](report/data/stats.csv).

At that first changed home, C, two of the four new cases qualified for the exact-cell test. The ant used the stored turn before each write. Digits 0 and 4 change the turn for the next reader.

| New case | What happened at or after C |
| --- | --- |
| 49 | First visit (−6,7) on Q. The first switch came 371 moves later at (1,7) on P. The connection survived and P won on the next trip. |
| 87 | Q linked at (4,25). P joined three moves later. Both lost the link three moves after that, leaving a shared circuit of 56 poses. No separate pair at C. |
| 94 | First visit (−2,3). First switch (−1,3) 107 moves later. P held the link and won on the next trip. |
| 95 | P was already connected to home at C and won on the next trip. No detached pair at C. |

Traffic means earlier departures during 26–27 trillion moves. For a switch divide by the visits still needed to change that turn. The route rule estimates the cost of reaching the required heading on a frozen board. These were saved before advancing the corresponding replays. The physical walker could already have passed the event.

| Group at C | First visit by traffic | First visit by route | First switch by traffic per required visit | First switch by route |
| --- | ---: | ---: | ---: | ---: |
| Observed separation, new main | 0/2 | 1/2 | 2/2 | 1/2 |
| Observed separation, supplementary | 1/9 | 6/9 | 5/8 | 0/8 |
| Separate at opening, new main | 6/23 | 11/23 | 9/23 | 12/23 |
| Separate at opening, supplementary | 92/208 | 111/208 | 90/205 | 126/205 |

The main test is the first row. Two cases cannot establish which forecast generalises. The larger controls show a benefit for the route estimate on both events, while the supplementary cases after observed separation point in opposite directions for visits and switches. On the [second-half comparison](report/data/order-summary.csv), breaking equal costs by fewer moves took first visits from 60 to 82 correct out of 99 in the supplementary controls. Switches fell from 62 to 59 correct out of 96. Test step order for visits separately in fresh data.

The [outcomes](report/data/outcomes.csv) show why predicting a side is easier. In the 205 supplementary controls at C with an observed switch, 67 first visits and switches used the very same cell, but 199 used the same circuit. The switching circuit won 201 times. Its connection survived to the next home just 18 times. A cut can be followed by reconnection. There were 189 cuts, with median delay six moves. The samples come from a single walk. Some windows overlap and some placements share a home. See the [protocol](report/input/protocol.md), [scores](report/data/site-summary.csv) and [full table](report/data/site-cases.csv).

Two separate-at-opening supplementary cases, 177 and 239, triggered the previous eight-pose diagnostic. Reversing the call would have corrected both, but the circuits had changed again by the winning trip. The [two trigger records](report/data/triggers.csv) are outside the main separation test. The original side rule remains unchanged. Two unfinished waits after separation subsequently ended with P winning, after 67,275,441 and 71,667,121 trips. The [extensions](report/data/longer/race.csv) do not enter the one-billion-move scores.

## Exact short predictions

[Read30](report/lean/Read30.lean) gives the first different position for boards differing in one digit with the same current turn, if reached. [Frozen30](report/lean/Frozen30.lean) proves when a circuit traced without writing still predicts the writing walk. In case 44 the origin is read immediately and switches on the second pass four moves later. The first position differing from the frozen path is at move nine. The [diagnostic](report/data/prefix-summary.csv) could certify 26 visits and four switches on 209 eligible supplementary control boards at C. It abstains when the walk can deviate too soon. These post-observation checks leave all initial forecasts untouched.

## Physical audit and next targets

* The Ryzen continued from (2,−2,S), eight moves after the preceding home. It ended at (8,4,N), 16 moves past the home at 29,999,999,999,984. There were 73,252,421,140 returns in the interval, including the one completing the trip already underway. The two machines have identical [restart files](report/resume/state.sha256).
* Every [ten-billion block](report/data/blocks.csv) matched. The Cartesian replay checked 2,508 selected home boards in addition to the block endpoints. Across all 352 gates there were eight departures and zero outward exits. There were no departures from the perimeter, western edge or reverse route. [All 101 checks](report/data/checks.csv) saw the same 570-step reverse path.
* The actual digit at (−55,75) remains 1. On [101 separate copies](report/data/conditional.csv), a specified 152-move approach prepared 2 there. From (−56,76,N) all 570 reads, turns and the endpoint (77,−77,S) then matched. Side 153 was never reached on the physical walk.
* Only (43,1,S) among the [191 registered approaches](report/data/guard-score.csv) was visited. It read 9 and now stores 0. No approach switched. Four of the [18 local approaches](report/data/junction-score.csv) were visited, also without a switch. The paired digits at (47,10) and (47,9) stayed zero. The western approaches at (46,9) and (46,10) now need five and four visits respectively.
* The [new protection set](report/data/next-loops.csv) at the final home includes an 84-pose circuit through (43,1,S). The site now lies inside that set. Of 205 newly enumerated approaches, 189 also belonged to the original 191. The predecessor test excludes 91, leaving 114. The [lowest bound](report/data/next-bounds.csv) is 33 trips at (36,6,S), second visit, read 0, phase 4. The [local minimum](report/data/junction.csv) is 42 at (46,14,S), one visit, read 0, phase 4. These are conditional lower bounds. They do not forecast arrival times or identify the next cell with certainty.

## Verification

[Six short examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-outer-cells-30t-20261225/outer-cell-examples.zip) · [Complete reproduction archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-outer-cells-30t-20261225/ryzen-thirty-trillion.tar.gz) · [Checksums](release-sha256.txt)

From this directory, check the examples with Python 3.10 or newer. Lean 4.35.0 rechecks the proofs and their dependencies.

```sh
python3 -B report/examples/check.py
(cd report && shasum -a 256 -c reference/locked.sha256 && shasum -a 256 -c reference/order.sha256)
sh report/lean/check.sh
```

For the following full checks, first extract the complete reproduction archive.

From the parent of `report`, run `sh report/verify.sh` with Python 3.10+ and shasum. For the six short examples alone use `python3 report/examples/check.py`. Optional modes below use a sibling `work` directory. An empty directory forces fresh replay caches.

| Option | Check |
| --- | --- |
| `--waits` | Replay waiting histories, separation and control cases, cell rankings and the longer follow-up using C++20 |
| `--vector` | Reproduce all [100 physical blocks](report/data/vector-blocks.txt) with a Cartesian vector stepper and compare selected home boards, full ledgers and final poses |
| `--search` | Search the main placement windows and check the sampled boards |
| `--lean` | Rebuild 61 modules and run leanchecker with Lean 4.35.0 |

The [proof log](report/data/proof.log) records the checks. See also the [raw files in the release](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-outer-cells-30t-20261225), [locked forecast manifest](report/reference/locked.sha256), [supplementary rule](report/reference/order.sha256), [methods](report/notes/methods.md) and [retrospective exclusions](report/data/filtered-summary.csv). Tim McNamara’s [census](https://github.com/timClicks/turmite-autoresearch) motivated this study.

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/outer-cells-30t/) · [Attribution and reuse](../../../REUSE.md)
