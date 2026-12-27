# What determines how long a connection lasts?

Liam Welsh (lcww1) · RLLLLRRRRR · 46 to 47 trillion moves · 27 December 2026

The walking ant changes the digits behind it. Every cell uses digits 1–4 for left and 5–9 or 0 for right. A target is connected if following the current turns from home **without writing** would reach the target pose, including its heading. A physical visit is a different event. We timed the first loss of each newly connected pose, even if it came back later.

**The corrected duration calculation matched all 546 openings and 7,016 individual poses in the 60 reserved blocks.** The original code got 449 complete profiles right on those same blocks. One natural example explains the difference.

## Four moves, two cuts

| Departure | Read and effect |
|---:|---|
| 46,926,723,120,701 | (43,0,E) read 0 and joined 12 poses, including (44,0,S). |
| 46,926,723,120,702 | (43,−1,S) read 0. The last three poses were lost. The opposite arrival (43,−1,N) was still reachable. |
| 46,926,723,120,705 | (41,−2,W) read 4. The other nine were lost, including (44,0,S). |

The ant never read (44,0,S) on the trip. A separate forecast called both connection clocks in advance. The [356-move witness](report/examples/centre47.md) checks every intermediate home circuit. A departure at clock t changes the board at t + 1. Directions are incoming, with north up and headings 0, 1, 2, 3 for north, east, south and west.

## The correction and the forward test

The relevant quantity is the earliest future switching departure at a cell **strictly before** each target on the route from home. Changing a target’s own outgoing turn can remove later poses without removing that target. The first implementation included that cell one position too early. At 46,022,129,516,211 it assigned six poses to delay 11 and two to delay 3. The observed split was seven and one.

The [original protocol](report/input/protocol.md), code, files, hashes and disagreements are retained. The [correction plan](report/notes/strict-plan.md) was recorded separately. Blocks 1–40 count as reconstruction for the corrected calculation. Blocks 41–100 qualify only if the corrected file had been flushed and hashed before its physical block started and the subsequent sample still showed fewer starts. All 60 passed. The minimum lead was 232.649 seconds. These are local same-machine timing records. Only the original calls use the digest read by the physical walker at block start.

| Interval | Blocks | Openings | Original exact | Corrected exact | Poses | Original exact poses | Corrected exact poses |
|---|---:|---:|---:|---:|---:|---:|---:|
| Reconstruction for the correction | 40 | 270 | 228 | 270 | 2,620 | 2,568 | 2,620 |
| Reserved forward test | 60 | 546 | 449 | 546 | 7,016 | 6,892 | 7,016 |
| Combined check | 100 | 816 | 677 | 816 | 9,636 | 9,460 | 9,636 |

All 176 incorrect individual first-loss times in the original version had the same indexing problem. All 816 natural openings passed the fixed-suffix applicability check. 128 had several distinct cut times. Of 9,238 poses lost before home, 3,207 were reachable again at some later point in the trip. Only 89 of those were still reachable at closing home. The two-move test was unchanged. It found all 107 complete two-move losses with no false positives, and matched each enlarged loop’s size and order.

[Original versus corrected by block](report/data/strictScore47.csv) · [Error attribution](report/data/attribution47.csv) · [Measured durations](report/data/duration47.csv) · [Two-move test](report/data/test47.csv)

## Why the same opening can close at different times

[Open the offline step viewer](report/examples/duration.html) · [Methods and controls](report/examples/README47.md)

The controls reuse the [eastern witness](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/eastern-return-46t/) from the previous trillion. They are separate from the new walk. All 8,192 combinations keep the 231-move approach, opening clock and detached 32-pose circuit fixed. The 124 durations span 34–413 moves. In the strongest comparison with every initial turn held fixed, one digit at (45,−1) changes the duration from 114 to 413 moves. The first different read occurs at offset 11. At offset 15 the ant returns and turns the other way. Positions differ at 16.

The fixed-suffix calculation certified 1,024 of these cases. For the rest a changed site might be revisited. A second method follows the writing ant and updates the path to the target only when one of its exits changes. A switch can shorten the path, insert a loop, or bypass the target and return to home. In 258 controls the first change inserted a loop. Tracking the changing route matched all 8,192 cut clocks, poses and digits. Across the natural sample there were 0 insertions and 0 shortcuts on the monitored prefixes before first loss.

[Prefix47.firstLoss](report/lean/Prefix47.lean) proves the conditional route update argument. [Alignment47.align](report/lean/Alignment47.lean) explains how the same suffix can follow a 16-move detour despite different digits. Its visit budgets were checked in all six controlled pairs. The numerical replays and the checks of the hypotheses are outside Lean.

## Does early contact predict reconnection?

We tracked 76 enlarged loops using the same selection rules as before. Of the 107 two-move losses, 31 had changed again by the time the ant returned home. Among the 76 retained loops, 69 reconnected, 67 had a physical arrival at an original pose and four grew again on the next qualifying reconnection. For the primary comparison each loop must have 100 billion moves of follow-up from closing home and still be detached at 10 billion. A touch is a departure at a cell of the enlarged loop before 10 billion. Success is the first switching departure there in the half-open interval from 10 to 100 billion. This need not be a visit to an original target pose.

| Interval | Touched early | Untouched | Difference |
|---|---:|---:|---:|
| 45–46 trillion | 21/24 (87.5%) | 13/23 (56.5%) | +31.0 percentage points |
| 46–47 trillion | 20/22 (90.9%) | 12/24 (50.0%) | +40.9 percentage points |

In the new interval the comparison at initial cost 1–5 was 1/2 (50.0%) versus No cases. At 6 or more it was 19/20 (95.0%) versus 12/24 (50.0%). The direction agrees with the previous interval. Shared trips and overlapping windows make the observations dependent. These are descriptive comparisons and cannot establish causation.

[Individual cases](report/data/landmark47.csv) · [Price strata and distinct trips](report/data/strata47.csv) · [All follow-up windows](report/data/horizons47.csv)

## Where the physical walk stopped

At 47,000,000,000,000 moves the ant was at home (0,0,N), still on side 152 with 20,064 visited sites. There were 73,252,337,580 departures from home in the interval. The home-trip count at the endpoint is one higher because the initial trip began 28 moves before the start. The counter replays checked all 100 ten-billion-move blocks, including all 1,115,624 outer departures and the final full ledger. The initial 28 moves and final four-move trip also replayed from the boundary states.

At 46,288,558,176,979 one trip reached the monitored layer at (−40,7,W). It touched eight of 352 gate cells without exiting. No reverse-route cell was written. All 101 saved checkpoint copies reproduced the 152-move imposed approach from (−56,0,N) and the predicted 570 moves from (−56,76,N) to (77,−77,S). **Side 153 has not occurred naturally. The natural 153 to 154 interval is still unmeasured.**

The central opening was the first competing change in the protected family. It ended the earlier lower bounds. We reconstructed the trip and recomputed from its next home. No connection or read occurred at (48,7,E). Its circuit remains detached with 48 poses. At 47 trillion two candidate arrivals need reads 9 then 0. Their fresh lower bounds, in completed trips since the checkpoint, are 43 at (42,5,E) and 51 at (44,2,S). The remaining three candidates each have bound 47. These bounds apply only while no competing protected turn has changed. They do not rank arrival probabilities.

[Gate and reverse checks](report/data/checks47.csv) · [Imposed trials](report/data/trials47.csv) · [Guard history](report/data/guardSeries47.csv) · [Next candidates](report/data/eastNext47.csv) · [Restart header](report/resume/forty-seven-trillion.head)

## Reproduction

[Interactive comparison](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/connection-duration-47t/report/examples/duration.html) · [One natural trip](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-connection-duration-47t-20261227/four-move-witness-47T.zip) · [Controls and Lean proofs](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-connection-duration-47t-20261227/connection-duration-47T.zip) · [Complete archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-connection-duration-47t-20261227/ryzen-forty-seven-trillion.tar.gz) · [SHA-256](release-sha256.txt)

The repository contains selected scripts and measurements. Extract the complete archive for the following commands.

From the directory containing report, run `sh report/verify.sh` with Python 3.10+ and SHA-256 utilities. Add `--controls` for the C++20 full-cycle experiment and `--lean` for the two new Lean 4.34.1 results. The optional `--forecast` regeneration and `--counters` twin trillion-move replays are substantial jobs. Use a fresh workspace. The default check uses the saved trip boards and raw ledgers. The auxiliary timing streams use their original sample tests, separate from the duration scores. Earlier analysis modules are included for provenance. Only the steps named in verify.sh form the current verification sequence.

Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch) that prompted this investigation.

[Study on the public atlas](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/connection-duration-47t/) · [Attribution and reuse](../../../REUSE.md)
