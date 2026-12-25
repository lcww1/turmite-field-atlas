# RLLLLRRRRR at 28 trillion moves

Liam Welsh (lcww1) · 25 December 2026 · Continuation from the [published 27-trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/waits-27t/)

**Side 152 held to the stopping point.** The first expansion to 153 has yet to occur. The reverse path stayed intact. The main new result concerns a different clock, the wait for two neighbouring digits to split. Lean proves that its parity restarts when the tracked circuits first separate. Recomputing the numerical estimate at that home improved 3 of 3 primary comparisons. The sample is small.

[Open the case explorer](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/separation-28t/report/separation.html) · [Run the two small examples](report/examples/README.md) · [Read the methods and proofs](report/notes/methods.md) · [See the original protocol](report/input/protocol.md)

## Does updating help?

Both estimates refer to the same remaining wait measured in complete home trips. An error factor of 1 is exact. The strict primary sample excludes positions and rotations observed across the six earlier intervals. The “All main” row includes the strict sample. The supplementary search found 393 distinct placements outside the six earlier studies. Removing the 28 that also appear in the main sample left 365. It comes from the same trajectory, with overlapping windows.

| Sample | Placements | Opened | Shared | Separated | Scored | Improved | Median error | Correct side |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| Primary | 63 | 47 | 3 | 3 | 3 | 3 | 7.27× → 1.65× | 3/3 |
| All main | 85 | 60 | 4 | 4 | 4 | 4 | 6.99× → 1.65× | 4/4 |
| Supplement | 365 | 342 | 20 | 18 | 17 | 16 | 4.18× → 1.48× | 15/17 |

| A and local up | Trips before separation | Remaining wait | Fixed | Updated | New error | First solo |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| (15, 6) · S | 100,354 | 12,889 | 36 | 7,829 | 1.646× | A |
| (25, 12) · N | 19,431,492 | 6,195,417 | 852,104 | 3,764,186 | 1.646× | A |
| (-17, 6) · S | 1,709,712 | 160,907 | 837,478 | 164,875 | 1.025× | B |

The supplement had two shared starts without a separation by the deadline and one separation without an observed split. None of those was counted as a forecast win. The projected side was scored only for completed outcomes with a call. [Summary](report/data/forecast.csv) · [Comparisons](report/data/separations.csv) · [Every search window](report/data/windows.csv)

## Which event matters?

Two four-move warnings at A = (15,6) are the clearest example. The first loss left a 12-move route. The second left the two passages on distinct circuits. The circuits later rejoined for 4,500 trips. Four moves between the passages guarantees equality through the next trip. Losing that short route alone cannot tell us when the digits will split.

* [Separation28](report/lean/Separation28.lean) proves that each old arc must lose a successor. If neither passage was used, two different sites must each have changed on a single departure from digit 0 or 4. Either kind of separation puts both passage labels in phase with home. The number of subsequent missed trips before the split must be even.
* [Four28](report/lean/Four28.lean) gives the two-turn test in every rotation. A four-move route must be absent at separation. The [earlier 27 shared starts](report/data/earlier-local.csv) had 20 losses of the short route, eight without separation at that home. In this interval [across both searches](report/data/local.csv), 8 of 19 losses were similarly temporary warnings or left a longer route.
* [All 22 new separations](report/data/arcs.csv) and [24 earlier ones](report/data/earlier-arcs.csv) passed the arc and label checks. In the new interval 3 were silent. Reconstructing the first return to each old circuit after a changed edge reproduced the lengths of the two resulting circuits.
* In both incorrect side calls the predicted circuit changed first. At (16,20) it shrank from 32 poses to 8 after 336,166 trips. The other circuit first changed after 3,650,632 trips and its passage was used alone on trip 3,708,295. The [follow-up](report/data/follow-up.csv) is exploratory.

The numerical estimates were recorded before continuing each paused replay. They are empirical. Lean certifies the conditional statements about circuits and parity. [Kernel check](report/data/proof.log)

## The physical walk

The Ryzen continued from 27,000,000,000,000 and stopped exactly at 28,000,000,000,000. The final pose was (0, 0, 0) with heading codes 0,1,2,3 for N,E,S,W. The last home was at 28,000,000,000,000. The [checksummed restart pair in the full archive](report/resume/state.sha256) contains every count and last departure stamp plus the pose.

There were **73,252,393,857 complete trips** counted from the last home at 26,999,999,999,996. That clock precedes the interval by four moves. Exactly 73,252,393,856 departures from home occurred inside the trillion moves. The endpoint itself is a home. In [100 replayed blocks](report/data/blocks.csv) the independent scan matched 1,120,440 outer departures. The [vector replay](report/data/vector-blocks.txt) independently checked 19 whole ten-billion blocks containing the 22 separating trips and the centre event, including both boards for every trip.

* The first switch among the 194 registered approaches occurred at move 27,261,814,163,544 at (42,2,S). Its second visit read 0 on home phase 4, as required. The lowest bound in the table belonged to a different site. [Three connections](report/data/links.csv) to the centre within the same trip lasted **1, 4 and 7 moves**. Each was cut before the next home. The last cut at (41,−3,N) accounts for the change in the nearest radius from 42 to 40. Neither the centre nor the marker was visited.
* The two [western approaches](report/data/watches.csv) at (46,9,E) and (46,10,S) each read 5 once. Both now hold 6. While the original circuits remain intact, the square still needs five visits to one of these approaches to change its turn. The counts cannot be pooled. Neither digit of the pair (47,10) and (47,9) was touched. Both remain zero. Six of the [18 approaches](report/data/junction-score.csv) were used, with no switch. The low inlet read 5, 6, 7 and 8. The high inlet was untouched.
* The 352 gates saw 20 departures, including two outward ones on the same trip at (46,6) and (46,−7). [No departures](report/data/checks.csv) occurred on the perimeter, western edge or reverse path. The 570-move prediction for 153→154 is still conditional. The unmodified board lacks one required increment at (−55,75), from 1 to 2. On copies of [all 101 checkpoints](report/data/conditional.csv), forcing the specified approach supplied this increment and reproduced the 570 reads, turns and endpoint. This gives no date for the natural arrival.
* At the final home the [new family](report/data/next-seeds.csv) covers 48 circuits and 298 approaches at radius 27. The smallest [lower bound](report/data/next-bounds.csv) is **29 completed trips** at (36,5,E), visit two, read 0, phase 4. For the four [local circuits](report/data/junction.csv) the smallest one-based bound is **trip 35** at (46,7,E), visit two, read 0, phase 0. For an A-east first switch the five remaining visits raise the bound to trip 41. These bounds apply only while their respective circuits survive. They do not predict the winning site or a waiting time.

## What to test next

Keep the historical traffic and scale fixed for another interval. Record which circuit changes first as a separate prediction from which passage is used alone first. Before looking at either outcome, save a new estimate on the first changed board and flag any reunion. Compare against the first-separation estimate on the **same remaining interval**. Keep the original primary results separate from the exploratory sample.

## Verification

[Download two small examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-separation-28t-20261225/separation-examples.zip) · [Complete reproduction archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-separation-28t-20261225/ryzen-twenty-eight-trillion.tar.gz) · [Checksums](release-sha256.txt)

The checkout includes the proofs, examples, protocols, source and selected tables. From this study directory, run the two examples with standard Python 3.10 or newer. The last command checks the Lean proofs with Lean 4.35.0.

```sh
python3 -B report/examples/check.py
(cd report && shasum -a 256 -c reference/locked.sha256 && shasum -a 256 -c reference/extra.sha256)
sh report/lean/check.sh
```

The numerical replays below require the [full release](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-separation-28t-20261225), which includes the ledgers, board files and native inputs.

Extract the archive and run from the folder containing `report`. The quick checks use Python 3.10+ and shasum. They verify the manifests, saved boards, forecast calculations, example walks and selected natural trips.

```sh
sh report/verify.sh
```

Optional switches can be combined. Use an empty work directory to run without existing caches. The native checks require C++20. They replay many billions of physical moves.

| Switch | Checks |
| --- | --- |
| `--lean` | All 55 modules and leanchecker, using Lean 4.35.0 |
| `--vector` | Full blocks containing the new separations and monitored active trips, using Cartesian direction vectors |
| `--waits` | Waiting histories, first changes, four-move checks and primary split boards |
| `--search` | Main placement search and opening, split and eight-pose witnesses |

The raw continuation and original input package are preserved. The optional replays use `work/` for scratch and leave the checksummed results untouched. The [27T release](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-waits-27t-20261225) is the earlier public result. The full 28T archive preserves the local report as written at the end of the run.

The starting research question came from [Tim McNamara's slow-grower census](https://github.com/timClicks/turmite-autoresearch). The simulations, checkpoints, forecasts and extensions of the proofs here are by Liam Welsh.

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/separation-28t/) · [Reuse and attribution](../../../REUSE.md)
