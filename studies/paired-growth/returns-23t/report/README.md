# Two visits to the marker and one to the centre

**RLLLLRRRRR · 22 to 23 trillion physical moves · Liam Welsh (lcww1) · 24 December 2026**

[Interactive replay](inspect.html) · [How the marker loop reached home](notes/connection.md) · [The centre prediction](notes/centre.md) · [Proof guide](lean/README.md) · [Next tests](notes/next23.md)

This work follows [Tim McNamara's slow-grower census](https://github.com/timClicks/turmite-autoresearch). The analysis and interpretations here are Liam Welsh's. Clocks count completed moves before a read. Headings 0, 1, 2 and 3 stand for N, E, S and W. North increases y. Home means (0,0,N). Each trip ends on its first return to that pose.

## What happened

The Ryzen reached **23,000,000,000,000** moves at (6,4,N). The visited rectangle remains 132 by 152 with 20,064 visited cells. The most recent home was 36 moves earlier. The interval added 73,252,332,262 home departures.

| Test | Observation |
|---|---|
| Natural first landing on side 153 | Still pending. The perimeter and reverse approach received zero writes. |
| 570 moves from side 153 to 154 | All 101 regular checkpoint copies produced the prescribed path, digits and turns when fed the approach. The natural interval remains unmeasured. |
| 352 gate cells | 20 departures, four matching the outward heading and left turn. The deepest new excursion in this interval reached layer 12. No departures on layers 0–11. |
| Marker (48,10,N) | Reads 4 and 5 at 22,767,009,206,168 and 22,767,009,207,304. The first 21 projected openings failed. The 22nd held through two departures. |
| Centre (44,0,S) | A 6 from phase 4 at 22,930,523,354,404. The home offset was 144, compared with 172 previously. One of 11 tested approaches met the single-change condition. It gave the predicted ten steps. |
| Exact centre word | 3398941760204 measured against 3388941760264 conditional. Offsets 2 and 11 changed digit. All 13 turns and the exit agreed. |

The [original test sheet](input/protocol.md), [candidate forecast](notes/prediction.md), [later prefix](notes/centre-prefix.md) and [three local approaches](notes/three-ports.md) are separate from the post-run analysis. The two targets had 22 and eight projected openings respectively. Just one opening at each lasted through a home departure. Marker and centre are named interior poses, separate from growth of the rectangle.

The [marker analysis](notes/connection.md) follows a sequence of failed openings that left the marker loop closer to home. A controlled pair of walks first differed in position after 1,336,129,577 moves. In that comparison the edit removed both visits. The [centre analysis](notes/centre.md) distinguishes a fixed list of projected changes from an edited walker generating its own writes. Reachability of the altered starts is open.

## Return times and strip contacts

The independent forward and backward scans found [965 runs of twelve long trips](data/twelve.csv) and no longer run. The final two digits were 55 in 734 cases, 65 in 184 and 75 in 47. These forced six, five and four clockwise squares respectively. The separate publication draft proves the universal bound using only two neighbouring digits and local route properties. Its first example from blank begins at 388,970,720 moves.

[Lean](lean/ThirdEntry.lean) rules out the specified thirteenth contact at height three before trip **21** or **23**, depending on the sixth landing. The first twelve trips must have the prescribed contacts and every intervening trip after the twelfth must miss the strip. See the [precise hypotheses and four explicit native evaluation assumptions](lean/README.md). No actual trip in this interval established attainment of these lower bounds.

- Of [1,940 sequences](data/after-six.csv) of six matching strip contacts allowing silent trips, 318 were consecutive. None achieved the full shifted entry and landing on the next contact. At height two, 313 consecutive examples at inlet 0 agreed with the immediate seventh-trip restriction. At height three all four measured examples had a silent seventh trip.
- In [18 one-gap examples](data/gaps.csv) at height two, the single gap always followed contact six and took four moves. Six next entered at +2. All six landed at +1, missing the desired −3. The earlier two-gap example remains a positive comparison.
- Adding one row below the strip permitted a thirteenth contact on **trip 19** in controlled replays with the same translated strip reads. Of 37 groups, 35 have examples passing the tested conservation laws. The remaining two fail them. These are local constructions. Earliest possible timing and reachability from blank remain open.

## Reproduction

Read [the small witness guide](witness/README.md) or open the HTML file locally. The first example shows the centre hit. All scripts operate offline. Download `ryzen-twenty-three-trillion.tar.gz` from the [release](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-returns-23t-20261224) for the original report with raw ledgers and its exact manifest. The browsing copy on GitHub omits the raw directory. In a fresh extraction, run from the directory containing `report` with Python 3.11 or later and `shasum` on PATH.

```sh
sh report/verify.sh
sh report/verify.sh --lean
sh report/verify.sh --full
```

The first command checks manifests, the small replays, the viewer source and the reference tables. The second also requires Lean 4.35.0 and leanchecker. The third requires a C++20 compiler and performs multiple full passes over a trillion moves. Allow ample time. It rebuilds data in a separate directory. The very long physical pass is unnecessary for the small examples. Source material for the Ryzen job and the 22-trillion ledger appear in [input](input). Earlier comparison data appear in [reference](reference). [Raw outputs in the full archive](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-returns-23t-20261224) and the [restart state](resume) have separate checksums.

The independent M5 stepper matched all [100 blocks](data/blocks.csv), 1,123,302 monitored outer departures and each [additional arrival ledger](arrivals.csv). All 20,064 pairs of visit count and last-write time, the pose and home counters were compared at each block endpoint. The [coverage audit](data/coverage.csv) includes a direct 1,336,128,872-move replay where an outer-only monitor could have missed events. [All changes](data/all-windows.csv) were checked against [independent routing calculations](data/route-edits.csv). The proof log is [here](data/proof.log). The long-run measurements are computational evidence. The formal claims and their assumptions are listed separately.
