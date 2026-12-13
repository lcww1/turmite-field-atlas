# One trillion moves

[Read the illustrated follow-up](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/trillion/) · [Find a short word](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/#lookup) · [Download this evidence directory](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/trillion/evidence.zip)

**13 December 2026.** Three of the 95 short words still compact at 100 billion moves later entered permanent highways. The remaining 92 reached a trillion moves directly and stayed compact. Adding the three paths to the 45 earlier highways brings the count to **48 of 236**. The 95 were selected before this run. The other short words were outside this comparison.

| Word | First repeating position | Least period | East, north | New cells per period | Visited at 10¹² |
|---|---:|---:|---:|---:|---:|
| [LRRLRRRL](late/LRRLRRRL.csv) | 284,915,644,005 | 188 | −2, +2 | 30 | 114,194,392,368 |
| [LRRLR](late/LRRLR.csv) | 598,097,676,701 | 324 | +2, −2 | 53 | 65,946,974,356 |
| [LRLRL](late/LRLRL.csv) | 987,582,478,248 | 252 | −2, +2 | 26 | 1,537,976,194 |

Each link opens one full period from the first repeating position, heading **and** read symbol. The three clocks can differ. [All clocks and stop times](late/highways.csv) · [Propagation proofs and visit counts](late/README.md)

## What reached the horizon?

The experiment used 93,870,605,491,268 physical moves. The [95 physical stops](depth/endpoints.csv) include the three highway detections. Of 6,935 scheduled observations, 6,927 were simulated. The [additional analysis](late/last-decade.csv) supplies the remaining eight using exact translations. Two paths exceed the physical ceiling of two billion visited cells in the calculation. The original stops remain unchanged.

| Paired finishers | Units | β, 10¹⁰–10¹¹ | β, 10¹¹–10¹² | Change ± SE | Above ⅔ at end |
|---|---:|---:|---:|---:|---:|
| Equal weight per word | 92 | 0.672225 | 0.670388 | −0.001836 ± 0.000790 | 73 |
| Equal weight per cycle | 22 | 0.672657 | 0.670268 | −0.002389 ± 0.000891 | 21 |

Each slope fits log visited area against log moves over nine observations. Omitting any one cycle leaves both changes negative. Both means remain above ⅔. These finite results do not establish a limiting exponent. Standard errors describe dispersion in the selected set.

Restoring all three highways in a separate analysis changes the question. The word-weighted mean rises from 0.672359 to 0.733480 while the median paired change remains negative. The large slopes arise during transitions to steady linear growth. [All 95 trajectories](late/comparison.csv) · [Sensitivity to the exits](late/sensitivity.csv)

- [Dated analysis plan](depth/REGISTRATION.md), [fixed cohort](depth/fixed95.csv) and [methods](depth/METHODS.md)
- [Direct samples and stops](depth/records/), [92 fitted pairs](depth/fits.csv), [estimates](depth/estimates.csv) and [threshold crossings](depth/RESULTS.md)
- [Golly 5.0 checks](late/golly/) on finite seeds at the recorded coordinates. These validate local states. Visited history is established separately.

## Two separate results

**Square growth.** The [computer-assisted proof for LRRRRLLR](square/PROOF.md) gives an exact construction starting at move 14,997,281,622. Every 19 circuits add 38 rows and 38 columns. The fraction of the bounding box occupied tends to one, and the visited area divided by time tends to ½. At 10¹² moves the exact area is 494,099,535,873. This case was outside the 95. The induction awaits independent review. [Discovery and audit](square/EXPLORATION.md) · [Exact endpoints](square/queries.csv)

**Longer words.** Two checks from blank confirmed [22 reports by Tim McNamara](HIGHWAYS.md) for lengths nine and ten. On the pinned 747-word baseline the supported count rises from 119 to 141. Both controls were already counted. The period-17,552 control exercises the extended detector beyond the old 4,096 limit. [Earlier reports](highways/targets.csv) · [24 onsets](highways/verified.csv) · [Full traces](highways/traces/) · [Second check](second/independent.csv)

## Verify the public record

From this directory or an extracted copy, run the following on a 64-bit host with Python 3.11 or newer. No network access or third-party Python packages are needed.

~~~sh
python3 verify.py
python3 square/query.py 21664540532 100000000000 1000000000000
~~~

The first command verifies the [file hashes](SHA256SUMS), recalculates the estimates and exact highway continuations, checks period traces against the step rule, and runs the finite square propagation test. It does not repeat the long blank runs. The [square](square/PROOF.md), [highway](HIGHWAYS.md), [late-exit](late/README.md) and [depth](depth/METHODS.md) notes describe independent blank replays using C++17. The full study used a 12-worker run on an M5 Pro Mac mini. Compiled binaries, machine-dependent continuation files and private working directories are excluded.

The [original survey](https://github.com/lcww1/turmite-field-atlas/tree/418d722c3c4c8c0fc264b9e171241bf27ced81c0/data/short-sweep) preserves the earlier clocks, maps and provisional labels. The [follow-up](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/trillion/) reports the new evidence separately.
