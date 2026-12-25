# RLLLLRRRRR through 26 trillion moves

**Liam Welsh (lcww1) · 24 December 2026 · Ryzen physical walk with M5 Pro checks**

[Step through the two retreats](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/retreats-26t/report/retreats.html) · [Inspect the low crossing and seven-cell history](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/retreats-26t/report/inspect.html) · [Replay the checks](#verification)

The unedited walk produced two examples of a circuit briefly reaching home and then withdrawing into the same eight-pose shape as the earlier edited example. Both are at different locations from the original marker. The original edits violate a new necessary condition for a blank start. The shape itself is possible on the natural walk.

The physical walk remains on **side 152**. The 570-move prediction still awaits a natural arrival at side 153. A separate computer-assisted argument gives a lower bound of **trip 19** for the specified thirteenth height-four contact.

## Background and credit

The [25-trillion atlas entry](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/memory-25t/) and [archived evidence](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-memory-25t-20261224) are public at revision [98fd068](https://github.com/lcww1/turmite-field-atlas/commit/98fd0682ce6dc3f16c760029ac3c409a097fe2fd). This study extends those results. The starting point for the slow-grower investigation was Tim McNamara’s [turmite-autoresearch census](https://github.com/timClicks/turmite-autoresearch). The rule, observations and coordinates below use this study’s conventions.

## 1. The natural retreats

Freeze the turns at a given instant and trace the circuit through the specified position **and heading**. A connection means that this circuit includes (0, 0, N). During a trip the walker changes the board and can both make and lose that connection before reaching the target. Distance is measured from the central pair of rows by max(|x|, y, −1−y). Each example ends with a greater minimum distance than it began with.

| Marked pose | Starting home | Trip length | Join offset | Cut offset | Circuit size | Radius |
|---|---:|---:|---:|---:|---:|---:|
| (−13, 13, S) | 25,310,647,906,424 | 364 | 59 | 63 | 40 → 8 | 11 → 13 |
| (−5, 10, W) | 25,760,044,104,076 | 148 | 16 | 18 | 24 → 8 | 7 → 8 |

Times and offsets refer to the read before the write. Each join and cut reads 0. The second case needs only 123 initial digits to verify all the transitions and the change of radius. The [small checker](report/witness/check_retreats.py) reads [one plain JSON file](report/witness/retreats.json). The [independent replay](report/code/independent.cpp) uses a Cartesian direction vector to replay two full ten-billion-move blocks from their raw Ryzen ledgers. It matched the start and finish boards of both short trips, every cell count, every last-write stamp and each ending pose.

### How they were found

The [scan](report/notes/access.md) tested 99 placements and orientations with the same two local circuits and equal digits. It used the first eligible sampled home for each placement and a billion-move observation window. These are overlapping observations of one physical walk. This search was exploratory.

| First event observed in a window | Placements |
|---|---:|
| A visit to a site on either circuit | 80 |
| A switch on one circuit | 63 |
| Different digits on the two cells at home | 58 |
| Different turns | 55 |
| Left above, right below in local coordinates | 51 |
| The exact eight-pose shape at home | 17 |

All 63 switches obeyed the predicted phase, read 0 and left the pair equal at the next home. All eleven permitted approaches occurred. The excluded approach never occurred first. Among the 58 observed splits, 25 used the upper passage alone and 33 the lower alone. The difference in trip numbers between first switch and first split ranged from 47 to 26,679,505, with median 408,213. This is conditional on seeing both events.

Of the 17 first formations, nine came after a physical visit to the marked pose. The other eight were transient connections. Three moved the circuit closer, three kept its minimum distance and **two retreated**. These are findings about first formations in this sample. They do not measure a retreat rate for the original marker.

[99 windows](report/data/translated.csv) · [138 decisive trips](report/data/analogues.csv) · [Direct replay](report/witness/analogues.py)

### What is still excluded

The [column argument](report/notes/marker.md) rules out the original edited board at every blank-start home, even at arbitrarily late times. Two compensated boards pass the new filter and still retreat on the same 588-move trip. Their reachability is unknown.

At the original marker (48, 10, N), the two neighbouring digits have remained equal at home through 26 trillion moves. Across **all** physical clocks, the needed pair of turns coincided for just four clocks. At each of them the third required turn at (47, 8) was wrong. This excludes that particular loop at that marker over the observed history. It says nothing about later times or different loops. The reconstruction uses 2,671 intervals, 13 full active replays totalling 90,002,305,608 moves and 73 writes to the seven sites.

## 2. Physical run and the 570-move test

[Protocol](report/protocol.md) · [Ryzen ledgers in the full archive](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-retreats-26t-20261225) · [Checks](report/data/checks.csv) · [Restart in the full archive](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-retreats-26t-20261225)

From the 25-trillion home, the physical walk completed **73,252,504,119** trips and made another twelve moves. It stopped at (0, 2, N) after exactly 26,000,000,000,000 moves, with 20,064 visited cells. The 100 ten-billion-move blocks were replayed on the M5. The 101 boundary ledgers passed the restart and count checks. The saved restart hashes agree on the Mac and Ryzen.

There were no departures from layers 0–16, the 352 gates, western watch, perimeter or reverse route. The reverse route was unchanged. On copies of all 101 boards a controlled start at (−56, 0, N) completed the 152-move approach, including the change at (−55, 75) two moves before arrival. It then followed the predicted **570 reads and turns** from (−56, 76, N) to (77, −77, S). The physical walker never took this approach during the interval. [Control results](report/data/conditional.csv) · [Last trace](report/data/conditional-trace.csv)

## 3. When the centre connects

The first registered switch at (43, 4, E) occurred on visit four, with read 0 in a phase-four trip at 25,166,847,100,065. It matched the conditional prediction for that approach. The least-cost approach on the west did not win. After each switch the test was rebuilt.

The centre (44, 0, S) had **11 connections on five trips**, with no physical hit. Its nearest radius went 42 → 41 → 39 → 39 → 39 → 38. The original marker had no connection. Across the longer record, the last-cut and unchanged-prefix tests cover all 47 marker failures and 200 of 208 centre failures. The [new detour argument](report/lean/Detour26.lean) explains seven of the eight other centre cases. The remaining centre case really did retreat. The new test was developed on these cases and awaits a fresh sample.

* The first trip prepared matching zeroes at (41, 1) and (41, 0). The next passage at (41, 1) came 405,072,024,572 moves later. The paired reads of zero took the westward detour. Just 432 moves later paired ones sent the walker east. [Side choice in Lean](report/lean/Bypass26.lean)
* At 25,571,919,125,083 the predicted read of 0 at (42, 1, E) connected the centre for 22 moves. The cut at (39, −2, W) left the centre two radii closer.
* At 25,900,535,127,332 the write at (40, 2, S) separated the low inlet onto its own eight-pose circuit. The centre retained radius 39. [Separation check](report/witness/separate.py)
* On the last trip with a centre connection, beginning at 25,989,590,995,564, the two links lasted three and two moves. The last cut at (38, −3, W) left radius 38. The higher inlet at (42, 22, S) still reads 0.

[Five trips](report/data/openings.csv) · [Every join and cut](report/data/links.csv) · [Retained prefixes](report/data/detours.csv) · [Sampled circuits](report/data/circuit-samples.csv)

## 4. The thirteenth height-four contact

The [statement and proof](report/notes/contact.md) require the specified inlet and landing sequence, one excursion per trip on the first twelve consecutive trips and a shared pose on contacts 12 and 13. The new bound allows arbitrary exterior travel and has no edit budget. Lean reduces the earlier candidates to trips 15 and 17. A hand-justified 24-cell encoding and independently verified Boolean refutations exclude both. The reduction itself is outside Lean. Six controls pass direct assignment of every Boolean variable at trip 19. The three repaired examples also pass the new column restriction. The [49 Lean modules](report/data/proof.log) passed kernel checking.

There were [966 runs of twelve long trips](report/data/twelve.csv) in this trillion. Of those, 843 touched height four. At most six trips in a row from the start of such a run reached that height, at most four had one excursion each, and at most two matched the prescribed entries and landings. This is [an empirical check](report/data/observed.csv) of how often the hypotheses occur. Blank-start attainment of 19 remains open.

## Prospective tests from the final home

The reference clock is 25,999,999,999,988. Trip one is already twelve moves under way at the checkpoint.

1. Record the first change at the original pair’s [eleven possible approaches](report/data/pair-gates.csv). The earliest allowed trip is 36, via (47, 10, E) or (47, 11, S), on the second visit. The switching trip has phase zero, reads zero and leaves both digits equal. Track the first unmatched upward passage separately. This is a necessary bound without a timing forecast.
2. The [radius-34 family](report/data/next-seeds.csv) now contains 32 circuits, 1,208 poses, 1,058 sites and [227 possible approaches](report/data/next-bounds.csv). The lowest bound is 29 completed trips at (39, 27, S), on visit two with read 0 in phase zero. Record the winning approach and rebuild after it switches.
3. Keep the centre, both inlets, 352 gates and natural side-153 arrival under observation on the next extension. Score the intact-prefix and detour tests before looking up the new radius. For side 153 record the preparation and landing clocks, then score the complete 570 moves to side 154.

## Verification

[Small standalone example](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-retreats-26t-20261225/two-natural-retreats.zip) · [Evidence and proof bundle](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-retreats-26t-20261225/evidence-26t.zip) · [Full ledgers and restart](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-retreats-26t-20261225/ryzen-twenty-six-trillion.tar.gz) · [Release checksums](release-sha256.txt)

From this directory use Python 3.10 or later. The first command needs only the checker and its neighbouring JSON file. The second checks the saved witness boards, clocks, detours, numerical tables, Boolean refutations and 74 constructive replays. Lean 4.35.0 is required only for the final command.

```sh
python3 -B report/witness/check_retreats.py
python3 -B report/code/review.py --partial
sh report/lean/check.sh
```

The full archive includes separate instructions for checking the ledger endpoints, recreating the search windows and replaying the two physical intervals. The two compact files in the small reproduction establish the local dynamics. The evidence for provenance is in the larger release.

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/retreats-26t/) · [Reuse and attribution](../../../REUSE.md)
