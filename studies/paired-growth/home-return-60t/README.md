# When four moves connect a distant circuit

Liam Welsh (lcww1) · RLLLLRRRRR · 55 to 60 trillion physical moves

[Explore the results online](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/home-return-60t/) or open results.html offline. The first interactive example compares squares with the same digits. The second follows the western passage one departure at a time. Thanks to Tim McNamara for the slow-grower census. [Earlier 55 trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/home-return-55t/).

## Principal results

* All 500 local pre-block forecasts matched. The upper-band sample had 4,184 openings. Of these, 278 stayed linked, 49 broke and recovered and 3,857 were absent at home. The first-loss test matched 4,254 openings across both samples. Openings, distinct marker reads and trips are separate units.
* The fixed panel delivered 9 of the 32 previously unresolved markers and 187 of the 210 new markers. The 196 observed first reads came from 153 distinct winning trips. Follow-up ends at the first linked closing home or the last complete home. Multiple markers may share a trip.
* All 279 qualifying four-move starts gave the exact next pose order on writing replay, with 8,608 matching physical outer reads. They delivered 54 of 290 marker attempts. One marker accounts for 167 of 236 failures. An additional full replay of 729,902,683 moves recovers those failed squares and the 168th success. It begins at 57,859,800,081,812, at the start of the first qualifying square. The earlier interval of 1,103,346,564,572 moves had five contacts with the seven cells of the detached circuit, all preserving the turn.
* A separate count-based reconstruction matched 4,595 distinct saved starts. Incrementing each visited site only once would make 2,753 errors. This is an illustrative control on a selected set, not an independent general performance estimate.
* Side 152 persisted. The physical endpoint was (0, −2, S), 8 moves after home at 59,999,999,999,992. The 352 gates recorded 108 departures, 32 outward. No watched western cell, perimeter cell or reverse-path cell had a departure. The closest layer was 14, counting the perimeter as zero. At 59,503,151,275,313 and 59,503,151,275,989 the two western repeat entries matched all 14 predicted poses, digits and the exit poses. The first entry was 1,634,294,221,196 moves after its predecessor. The current field gives conditional exits after just two moves. Each of 501 imposed trials on a copy matched the 152-move approach and 570-move crossing. No natural 153 to 154 interval was observed.

## Verification

[Witness pack](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-home-return-60t-20261228/60T-witnesses.zip) · [Proofs and dependencies](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-home-return-60t-20261228/counts-proof-60T.zip) · [Full study archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-home-return-60t-20261228/ryzen-sixty-trillion.tar.gz) · [Restart state](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-home-return-60t-20261228/60T-checkpoint.zip) · [File digests](release-sha256.txt)

This folder contains the selected tables, methods, proofs and standalone examples. For the complete verification command, extract the full study archive first. The original western prediction and the later observed returns are separate examples. The 167 failures come from one marker and make a poor estimate of the failure rate for a new marker.

From the parent of report, run `sh report/verify.sh` with Python 3.10+ and sha256sum or shasum. It checks digests, saved inputs and endpoint, witnesses, forecasts, marker histories, physical outer reads, trials and tables. The compact check uses saved fields. Independent native replays of the full interval and scan logs are retained in the separate recovery archive. A compact replay alone cannot certify completeness of an in-block scan. Local receipts establish the order on the Ryzen clock. They have no outside timestamp authority.

From report/examples/count60, run `sh checkLean.sh` with Lean 4.34.1 and leanchecker. The directory includes the four-move and repeated-site proofs and their dependencies. The smaller square60 directory is the four-move development alone. Historical reachability, waiting times, future entry and simulation correctness are outside these conditional theorems.

Run `python3 -I replay.py` inside any of the following directories under examples.

| Witness | Question |
| --- | --- |
| three60 | Why do two switches keep 3 poses and drop 681, then reverse the outcome eight moves later? |
| burst60 | Why do 167 squares miss (−36,7,W) and the next one deliver? Add --walk with a C++17 compiler to replay every intervening move. |
| link60 | Why can the second eastern marker still be read 14 moves later after the original link has already been cut? |
| west60 | The original conditional test of the 14-move return, saved during the run. |
| westReturn60 | Both 14-move returns actually occurred. Test the 2,000 moves across both trips and the next conditional two-move prediction. |

## Finding the evidence

* input/protocol.md, reference/frozen60.sha256, forecasts, raw/block-receipts.csv and data/lead60.csv give selection and registration. The panel used a rule fixed before the run on saved fields, separate from the five-pose and upper-band forecasts. The count rule and the eastern 14-move diagnostic were added during the run, as recorded under notes. The burst and western examples are follow-ups. The western 14-move controls were saved before the physical return. Their local archive time is distinct from the pre-block receipts.
* data/survival60.csv, static60, restored60, named60, passage60 and arc60 separate temporary openings from physical reads. In survival60 zero delay means no interruption. A restored connection has a positive delay. The five named poses can share reads across openings.
* data/panelTargets60.csv gives one row per marker. IDs up to 208 are carryovers. panelTrips60 and panelSwitches60 give per-marker events. squares60 counts distinct qualifying trips, squareMarkers60 counts marker attempts. The four bits in after_writes show membership after each departure. An offset of zero for a failed attempt is a sentinel. counts60 merges duplicate starting clocks across the three cohorts. quiet60 records the five contacts before the burst.
* data/checks60.csv uses perimeter layer zero. For historical reasons the text labels in raw/walk.events are one-based. edge60 and western60 use zero-based depth. trials60 and last-trace60 are conditional controls.
* The board has x from −55 to 76 and y from −76 to 75. Headings N E S W are 0 1 2 3. Radius is max(abs(x),y,−1−y). Outer means radius at least 27. Clocks refer to the state before a departure. The partial trip at the stop, if any, is excluded from complete-home statistics.
* resume/sixty-trillion.head gives clock, side, x, y, h, west, east, south, north, visited, offset and bytes. Each row-major cell in the .bin file is a little-endian pair of unsigned 64-bit integers giving its departure count and one plus its most recent departure clock, or zero if absent. Digit is count modulo ten. Preserve the original checkpoint and resume from a copy.

[Public atlas](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/home-return-60t/) · [Reuse and attribution](../../../REUSE.md)
