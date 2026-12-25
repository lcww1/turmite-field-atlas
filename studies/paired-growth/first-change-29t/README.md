# When the first circuit to change loses

**Liam Welsh (lcww1) · 25 December 2026 · RLLLLRRRRR · 28–29 trillion physical moves**

[Visual walkthrough](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/first-change-29t/report/explore.html) · [Standalone examples](report/examples/README.md) · [Mechanism and proofs](report/notes/race.md) · [Protocol](report/input/protocol.md) · [Previous release](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-separation-28t-20261225)

Tim McNamara's [turmite-autoresearch](https://github.com/timClicks/turmite-autoresearch) census motivated this investigation. The long continuation, forecasts, proofs and interventions reported here are Liam Welsh's work.

**The first connection can be undone on the same trip.** If both paths were detached, one changed and neither is attached at the closing home, neither passage can be used on the next two complete trips. When one alone remains connected at home, it wins on the next completed trip. The [Lean proofs](report/notes/race.md) establish these conditional statements. They do not specify when the connection will form.

The natural walk stopped at **29,000,000,000,000 moves**, still on side **152**. A first landing on 153 has not occurred. The predicted 570 moves from side 153 to 154 remain a conditional result.

## Can we call the winner?

A trip runs from the origin facing north to the next such return. P and Q are the two directed passages associated with a pair of cells. Separation means their paths on a frozen board have become distinct after sharing a circuit. The winner is the passage first used without the other on a complete physical trip. We scored the same call against both the first circuit to change and the winner.

| Search | Oriented placements | Opened | Separated | Solo by deadline | First change correct | Winner correct |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Primary, previously unsampled | 47 | 32 | 2 | 1 | 1/1 | 1/1 |
| Inclusive main | 77 | 50 | 2 | 1 | 1/1 | 1/1 |
| Supplementary | 372 | 341 | 15 | 15 | 14/15 | 15/15 |

The last three columns concern separations only. The inclusive row contains the primary set. All cases come from a single trajectory, and the extra observation windows overlap. The primary evidence is too small to establish an accuracy rate. All 16 completed separations had a unique first change before the solo. Only one retained a home connection at that first change. In the supplementary exception at (13,23), P changed first and lost, while the forecast had favoured Q. Both paths had eight poses at the changed home.

In the wider [opening test](report/data/forecast.csv), which also includes paths already separate, 27 of 28 primary calls with a known outcome were correct. The primary waiting-time comparison got 457 of 492 comparable pairs in the right order. The second number measures ordering, not the accuracy of the wait in trips.

## Does updating the wait help?

All forecasts retain the old traffic table and scale. At each update compare the old fixed estimate and the new one against the **same remaining wait**. Errors are multiplicative factors, with 1× exact.

* At separation in the supplementary sample, updating the opening estimate improved 13 of 15, worsening two. Median error fell from 10.05× to 1.41×.
* Updating again at the first change improved eight of 15, tied three and worsened four. Median error fell from 2.86× to 1.84×. At the one completed primary case (−14,17), the remaining wait was 109,415 trips. The new estimate was 110,652 against 329,751 previously.
* The other primary case (−24,7) stayed unresolved at the one-billion-move deadline. In [extended follow-up](report/data/longer/race.csv), P changed first and won at move 28,365,040,047,628. The wait from separation was 306,914,119 trips, with 136,983,709 remaining after the first change. This case stays censored in the table above.
* In the exploratory [already separate controls](report/data/control-stats.csv), the primary subset had 27 common waiting-time comparisons. Updating improved 19, tied five and worsened three, with median error 3.29× falling to 1.59×. These are retrospective comparisons.

[All opening scores](report/data/forecast.csv) · [Separation scores](report/data/stats.csv) · [Individual cases](report/data/race.csv) · [Actual switches](report/data/first-trace.csv)

## Why eight poses are insufficient

The previous two wrong winner forecasts each involved an eight-pose circuit. The proposed reversal rule had **no eligible new separation**. It triggered twice among the controls, spoiling a correct primary call at (−12,22) and repairing a supplementary error at (15,24). In the former, two outer cells changed turn three moves apart and the circuit expanded from eight poses to 100. In the latter, the eight-pose circuit survived unchanged to the winning trip of the other side. [Compare the controls](report/notes/controls.md).

On four selected boards we tried every allowed [single-digit substitution](report/notes/copies.md) on the changed circuit except at the two paired sites. All 76 trials finished. Nine changed the winner. Every starting turn and every digit parity was preserved. In [case 177](report/examples/README.md), changing 5 to 9 at (3,12) preserved 84,845 moves before a turn reversed. The winner changed from P to Q. These artificial edits show sensitivity to memory and are excluded from the physical search.

## Physical run and boundary

The Ryzen started from (0,0,N) at 28 trillion. The last home was 28,999,999,999,992. The final pose eight moves later was (2,−2,S). There were **73,252,356,954 complete trips** and one further departure from home. The [100 replayed blocks](report/data/blocks.csv) matched their ledgers, poses and home counts. Both machines hold the same [restart files](report/resume/state.sha256).

* The [first of 298 registered approaches](report/data/guard-openings.csv) to switch was (27,20,E) at 28,005,385,142,409. Its second visit read 0 on phase 4. A cut at (26,19,W) followed two moves later. None of the 11 recorded openings in that table survived to the next home.
* The [centre](report/data/watches.csv) at (44,0,S) read 5, 6 and 7. The paired digits at (47,10) and (47,9) stayed at 0. Each of the two western square approaches stayed at 6. Five further visits to **one** are still needed while the circuits survive. Of the 18 local approaches, (46,7,E) advanced from 9 to 0. One further visit would switch it. The earlier first-switch test on those four circuits is still unresolved.
* The [352 gates](report/data/checks.csv) saw four departures and no outward exits. There were no departures from the perimeter, western edge or reverse route. The actual board is still short of one required digit at (−55,75). On [101 separate copies](report/data/conditional.csv), the specified 152-move approach advances that digit from 1 to 2. All copies then matched the complete 570 reads, turns and endpoint (77,−77,S). This checks the forced approach only.
* At the last home the [new outer test](report/data/next-bounds.csv) covers 191 approaches on six circuits at radius 34. Its minimum is 41 completed trips at (−42,1,W), visit three, read 0, phase 4. The [local table](report/data/junction.csv) has its lowest bound at (46,14,S), 40, visit two, read 0, phase 4. These are lower bounds under the stated protection conditions. Neither names the actual next switch.

## Next test

Keep the side call fixed. At the first changed home, predict which side next changes through a specific single-heading site. Record the first physical visit, first turn change, and whether the link is still present at the following home. Compare actual access to the outer cells with the existing traffic estimate on new cases. Keep already separate controls and longer follow-ups apart. The two observed reversals give no reason to adopt an automatic eight-pose correction.

## Verification

[Small witness pack](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-first-change-29t-20261225/reconnection-examples.zip) · [Full reproduction archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-first-change-29t-20261225/ryzen-twenty-nine-trillion.tar.gz) · [Checksums](release-sha256.txt)

From this study directory, reproduce the one-cell experiment with standard Python. To check the three new proofs and their dependencies, use Lean 4.35.0.

```sh
python3 -B report/examples/contrast.py
(cd report && shasum -a 256 -c reference/locked.sha256 && shasum -a 256 -c reference/eight.sha256)
sh report/lean/check.sh
```

The following replay instructions require the complete release archive.

From the directory containing `report`, run `sh report/verify.sh` with Python 3.10+ and shasum. This checks the manifests, main calculations, short examples and stored observations. Optional switches use a sibling `work` directory. For fresh computations start with an empty one.

| Switch | Additional checks |
| --- | --- |
| `--examples` | Two longer standalone Python walks |
| `--copies` | Reproduce all edits and their unaltered baselines using C++20 |
| `--waits` | Replay waits, switches, controls, local histories, earlier counterexamples and extended cases |
| `--vector` | Replay the [selected 10-billion-move blocks](report/data/vector-blocks.txt) with a Cartesian vector stepper |
| `--search` | Replay the main placement search and physical sample boards |
| `--lean` | Rebuild 58 modules and run leanchecker with Lean 4.35.0 |

The full search and vector checks can take considerable time. The [input](report/input/) and [raw logs in the full archive](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-first-change-29t-20261225) preserve the actual continuation. See the [proof log](report/data/proof.log), [protocol](report/input/protocol.md), [forecast manifests](report/reference/locked.sha256) and [exploratory rule](report/reference/eight.sha256).

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/first-change-29t/) · [Reuse and attribution](../../../REUSE.md)
