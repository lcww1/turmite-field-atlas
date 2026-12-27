# Two ways to bring a distant circuit home

Liam Welsh (lcww1) · RLLLLRRRRR · Physical interval 50–55 trillion moves, 27 December 2026

[Explore the results online](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/home-return-55t/) or open results.html offline for the trip-by-trip diagram and findings. Thanks to Tim McNamara for the slow-grower census. This study continues the [50 trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/home-return-50t/).

## What changed

* All 500 forecast files were recorded locally before their ten-billion-move blocks and matched. In 4,129 upper-band openings, 310 survived throughout, 59 broke but were restored, and 3,760 were absent at home. All 59 recoveries changed the ordered route, including both that preserved length. Table data/restored55.csv follows all disruptions through the last restoration. The separate initial-digit test of first loss passed 3,705 of 3,705 upper-band checks in blocks 51–500.
* Of five poses selected beforehand, 3 were read across 5 distinct delivery trips. 29 of 65 target openings occurred on wholly inner trips. The circuit through (46,6,S) started one successful trip at radius 40 and another at 1. The original radius-9 requirement for a first success is false. A four-move trip completed 996 moves of wholly inner preparation and secured the second delivery. See examples/hidden55 and data/named55.csv.
* As a later exploratory analysis we followed 208 distinct detached circuits by one marker each through their first linked closing home. 176 were linked, 176 first reads matched, 32 were still unresolved, and 134 distinct winning trips delivered the successes. Counts by initial radius of the winning trip were 16 at 27 or more, 10 at 10–26 and 150 at 0–9. 159 successes came from wholly inner trips. 52 came from 37 four-move trips. Seven of 44 four-move attempts failed to deliver a marker. One target, (−18,37,W), experienced five such failures even at radius zero. A circuit reaching (0,0) or (0,−1) can miss the home pose (0,0,N).
* The side stayed at 152. The 352 gates saw 130 departures, 32 outward. Neither the outer perimeter nor the reverse path was touched. Layer 16 saw 16 departures across three trips. Eight sites at x = −39, y = 22…25 and −26…−23 now hold 0. Each will flip turn if visited again. See data/westEdge55.csv. All 501 copied-board trials, each with an imposed 152-move approach and 570-move crossing, matched. A natural 153→154 interval remains unobserved. The endpoint pose was (4, 2, S). The most recent complete home was at 54,999,999,999,912, leaving 88 moves of a partial trip. No departure beyond the stop is counted as observed.

## Reproduce

[Download the witness pack](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-home-return-55t-20261227/55T-witnesses.zip) · [Lean proof](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-home-return-55t-20261227/exact-first-loss-55T.zip) · [Full study archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-home-return-55t-20261227/ryzen-fifty-five-trillion.tar.gz) · [Restart](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-home-return-55t-20261227/55T-checkpoint.zip) · [File digests](release-sha256.txt)

This folder contains selected measurements, methods and examples. For the following verification command extract the full study archive. The interactive chart and the short examples also work offline.

From the directory containing report, use `sh report/verify.sh` with Python 3.10+ and sha256sum or shasum. This checks the archive manifest, inputs, local receipts, endpoint counters, compact witnesses, pose traces, forecasts and tables, including complete next-trip outer comparisons. The compact verifier replays saved fields, rather than another five trillion moves. It checks the complete physical outer ledger for first arrivals in the exploratory group, verifies all captured event frames and compares each surviving circuit at the block endpoints. Exhaustive completeness within a block still relies on the original scans. The larger recovery archive retains the independent native replays. For the proof, change to report/examples/exact55 and run `sh checkLean.sh` with Lean 4.34.1 and leanchecker. This theorem covers first loss under its hypotheses. It does not prove the simulation, the waiting time or growth.

The short witnesses under examples each work by running `python3 -I replay.py` inside the named directory.

| Folder | What to check |
| --- | --- |
| paired55 | A first attempt cut at +10, a second delivering two poses, and one explicitly edited local timing control. |
| hidden55 | An unbroken 1,632-move replay spanning 59 wholly inner trips and the delivery. |
| four55 | Three four-move trips, including both possible orders for two switched departures. |
| miss55 | Five failed squares despite starting at radius zero, then a 12-move success. |
| link55 | An equal-length restoration changing three poses and a two-move local link lasting 1,416,321,895,237 moves. |
| repair55 | Two first losses and a later recovery in the first block. |

## Method and scope

The clock labels the departure before a write. Headings 0,1,2,3 mean N,E,S,W and y increases north. Home is (0,0,N). On a frozen field a circuit is an ordered loop of poses. Its radius is the minimum of max(|x|,y,−1−y) over the loop. The physical simulation resumes from the untouched 50 trillion ledger. A separate reduced predictor starts 60 moves earlier by undoing the partial trip. This suffix contained no outer visit. It advances from the initial board to every opening and uses the remaining turn changes to determine the closing permutation. The reduction still has to reach each opening. The first-loss result is local, not a prediction of the next opening clock.

The primary protocol is input/protocol.md. See reference/frozen55.sha256, raw/block-receipts.csv, forecasts/deposited.txt and data/lead55.csv. Times are local audit evidence. The upper-band sample selects one pose at index floor((size−1)/4) on each new loop at eligible switches. The five named targets include all openings, including re-openings inside radius 27. These populations can overlap. Openings, distinct reads and distinct delivery trips have different denominators. Static first-loss testing was fixed partway through the first trillion. The exploratory panel was added at 51.05 trillion. Its selection and recording times are in notes. It reuses 791 distinct targets of the earlier study, groups by initial directed circuit and stops each marker on its first linked closing home. Later circuit mergers induce dependence. These are descriptive results on a single deterministic walk.

Tables in data include checks55 and trials55 for physical and imposed tests, survival55 and static55 for each opening, passage55 for actual events, migration55 and switches55 for trip and write level changes, approach55 for thresholds and skips, pairedHistory55 and pairedReads55 for the two-step route, panelTargets55, panelTrips55, panelSwitches55 and squares55 for the separate exploratory cohort. Waits count from the last completed inward crossing to the successful closing home. Blank durations mean a skipped threshold or censored observation. A pose present at close is counted once per target and clock even if several earlier openings forecast its arrival.

Resume files are resume/fifty-five-trillion.head and .bin. The header gives clock, side, pose, west/east/south/north, visited cells, byte offset and byte length. The binary stores count and previous time plus one as a pair of little-endian 64-bit words per cell with x increasing fastest. Use the new state for continuation. Keep prior inputs immutable.

[Public atlas](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/home-return-55t/) · [Reuse and attribution](../../../REUSE.md)
