# A 13-site burst and a continuing wait

The earlier length-18 forecast retained **338 of 354** possible first discoveries. At move **1,101,171,052,667**, the head reached one of them, (−44, −11), facing west. This is immediately west of the last discovery. The walk went on to find 12 more sites within 83 moves. All thirteen lie inside the existing box. The separate 23-letter walk reached eight trillion moves without adding to its earlier 2,084 sites.

![Thirteen discoveries in order and the rank of the next site after earlier pauses.](output/burst.png)

[All new arrivals](output/early.events) · [Earlier lists](input/pinned.csv) · [Exact trace around arrival](output/trace.csv) · [New rankings](output/ranked.csv) · [Independent checks](checks/audit.log)

## Two continuations

| Literal word | Starting clock | Final clock | Sites before → after | Final head | Inclusive box |
|---|---:|---:|---:|---|---|
| LLRLRRLLLLLLLLLLLR | 1 trillion | 1.25 trillion | 13,369 → 13,382 | (2, 0) north | 131 × 134 |
| LRLLLLLLLLLLLLLLLLLLLRL | 7 trillion | 8 trillion | 2,084 → 2,084 | (0, 0) north | 48 × 46 |

From the earlier [18-letter arrival list](input/past/arrivals.csv), site 13,369 was (−43, −11) at clock 775,552,565,270. The wait until the next site was 325,618,487,397 moves. The 13 new arrivals came at offsets **0, 1, 4, 5, 8, 10, 17, 18, 19, 62, 63, 82 and 83**. The last at (−45, −13) was followed by 148,828,947,250 moves with no further discovery through the [terminal state](output/next.end).

The last [length-23 discovery](input/23-late.csv) was at move 6,329,072,099,165. Through the [new stop](output/final.state), its wait has lasted at least **1,670,927,900,835** moves. The next arrival remains unknown. Such a pause by itself does not prove confinement, a highway or eventual square growth.

The length-18 engines run literal steps on transposed layouts with independent checkpoint readers. They agree on the entire list of arrivals and final occupied fields at 1.16 and 1.25 trillion. An initial version of the first engine's field export traversed one index outside its transposed array. This produced one spurious row outside the grid. All actual coordinates and arrivals matched the second engine. We corrected the coordinate limits and [replayed the full first segment](checks/export.log). The continuing run used the independently verified field.

For length 23, one engine skips to a forced right turn when the intervening cells are already known. The second transposes the grid and skips only complete all-left circuits. Both use literal dynamics at discoveries. They agreed on every departure count, heading, position, number of right turns and physical clock at 7.44, 7.75 and 8 trillion. The right-turn count at the final clock is 695,652,174,318. Neither comparison reruns the preceding trillions from blank. Both start from the [length-18](input/1000000000000.snap) and [length-23](input/23-late.state) records in the earlier study.

## How much of the burst can an old field explain?

We supplied the actual next arrival pose and used the field at one trillion, omitting the intervening 101,171,052,667 moves. This conditional experiment reproduced the entire 13-site burst, including the clocks relative to entry and the headings. It eventually invented a fourteenth discovery at (−45, −11). [A targeted replay](source/inspect.cpp) located the first discrepancies.

| Offset | Observation |
|---:|---|
| 83 | Last true discovery of the burst |
| 91 | First wrong read. At (−43, −11), the true colour is 3 while the old field supplies 1. Both turn left. |
| 97 | First different position. The true path is at (−42, −12), the substitute at (−42, −10). |
| 131 | The old field predicts another discovery. The actual head is on the known site (−41, −9). |

At entry, **5,153 of the 13,369 old sites** have a different colour. To reproduce the complete sequence of poses and reads from offset 0 through 1,024, exactly 221 particular old sites need their current colours. They are the changed sites on the true trace, each forced at its first read. Sites never read during the interval have no effect.

To reproduce only the **discovery times, sites and arrival headings** through the same horizon, just three colour corrections suffice. There are five minimum triples. All five change (−41, −7) from 4 to 5. The two results concern changes from old values to actual entry values, with the initial arrival pose supplied. Arbitrary repainting is outside this comparison. No candidate must infer the wait or entry pose.

[The search](source/repairs.py) branches at a discrepancy only on previously uncorrected sites with a changed colour already read before that discrepancy. Any successful larger set must include at least one of them. Otherwise the erroneous path is unchanged up to the failing arrival. This proves completeness by induction on the correction budget. A [separate implementation](source/recheck.py) replays all 1,438 retained trials and checks that every required branch below three changes is present. [Trial table](output/repairs.csv) · [Entry colours](output/colours.csv) · [Results](checks/repairs.log) · [Independent verification](checks/recheck.log).

This is a retrospective explanation of one burst. Applying the old-field construction to all 100 earlier saved clocks gives just nine distinct next discoveries. None of the resulting 1,025-clock discovery lists matched throughout. The 23 snapshots with discovery 13,370 next all gave the same 13 correct arrivals before the extra one. [Every conditional comparison](output/conditional.csv).

## Candidate lists for the next continuation

The earlier necessary test bounds movement along directed edges before the first exit from the visited set. For each potential exit direction it fixes the final incoming heading and propagates possible visit counts using the actual phase. A contradiction excludes the candidate. The surviving poses can still be dynamically inaccessible. Increasing the local Manhattan radius from 2 to 4, 6 and 9 [eliminated no additional sites](output/further.csv) at the two original checkpoints.

We also tried a different [local test](source/episodes.cpp). Expand backwards from the proposed new cell through possible predecessor edges on the alternating lattice. Treat successive entries into the patch as arbitrary and carry the exact colours between episodes. Striking another virgin site invalidates that branch. Only exhaustion of the reachable states permits exclusion. A budget stop remains open. This test independently excluded 16 sites at [length 18](output/episodes18.csv) and 38 at [length 23](output/episodes23.csv), all already excluded by the earlier test.

We then ranked surviving sites by Manhattan distance from the last discovery. Across nine distinct length-18 outcomes, the most recent six rank within the nearest 15, including ties. Two earlier events rank worse than 140. We chose this ranking after examining the new burst. It needs a prospective test. [Historical ranks](output/ranks.csv).

| New checkpoint | Surviving sites | Tied nearest choices |
|---|---:|---|
| Length 18 at 1.25 trillion | 336 of 352 | (−46, −13) |
| Length 23 at 8 trillion | 91 of 130 | (−24, 2) and (−23, 3) |

[All rankings](output/ranked.csv) · [Local lock](future.sha256). For each continuation, compare the next actual site against the entire retained list, then report both ends of its tie range. The distance ranking makes no timing prediction.

## Replay

Use a fresh copy of this folder on suitable research storage. Python 3.11 or later, C++17, zstd and zlib are required. The native builds use macOS Homebrew paths. Matplotlib is used for the figure.

~~~sh
python3 -B source/audit.py
python3 -B source/repairs.py
python3 -B source/recheck.py
shasum -a 256 -c future.sha256
bash source/reproduce.sh --local
~~~

The local option regenerates candidate sets, checks the observations and reconstructs the conditional comparisons without rerunning the long intervals. Omit --local to recompute both continuations, both independent checks and the detailed trace. The [saved early states](input/past/) are the input to the historical comparison. In the 18-letter text exports the header records clock, area, x, y and heading. Site values 1 to 18 encode a positive departure count modulo 18, with 18 representing zero residue. The 23-letter text fields record unreduced departure counts. Each header gives completed right turns, clock, x, y, heading and number of cells that have departed.
