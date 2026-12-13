# LRRRLR becomes a permanent expanding square

**13 December 2026 · Computer-assisted result for independent review**

From a blank grid, the six-letter ant LRRRLR eventually sweeps out a square with visits covering a fraction tending to one of its bounding box. Its visited area divided by elapsed time tends to **½**. The proof uses a two-lap recurrence. The one-lap test fails. All claims use physical moves with the origin and final arrival included.

## Exact continuation

For integers n ≥ 0 the following sufficient entrances have the head at (4,696 + 2n, 8,516 + 2n), facing north.

| Quantity | Exact value |
|---|---|
| Time T(n) | 120,843,081,688 + 273,628n + 32n(n−1) |
| Area A(T(n)) | 289,784,779 + 136,704n + 16n(n−1) |
| Width | 17,141 + 4n |
| Height | 17,032 + 4n |
| Unvisited sites inside the box | 2,160,733 + 4n |

Each block adds two rows and columns on each side. The base contains 204,824 distinct sites read or reached. Closing all dependencies gives 2,365,561 sites and 2,365,613 comparisons. Every comparison passes for both colour and visit status. Two independently coded checkers agree. The [induction and cut geometry](PROOF.md) show why these finite checks suffice.

| Moves | Visited area | How obtained |
|---:|---:|---|
| 120,843,081,688 | 289,784,779 | Direct blank start |
| 137,220,849,664 | 8,476,606,453 | Direct checkpoint and exact continuation |
| 137,268,718,916 | 8,500,537,483 | Loaded checkpoint plus 64 complete circuits after the lead-in |
| 1,000,000,000,000 | 439,850,475,415 | Exact continuation |
| 2,000,000,000,000 | 939,842,053,780 | Exact continuation |
| 10,000,000,000,000 | 4,939,807,593,201 | Exact continuation |

The exact clock query in [check6.py](check6.py) also gives position, heading, read symbol and all four extents at every integer time after the entrance. For example, the estimated long-time rate must be interpreted with its correction. Every two-lap block takes **220 more moves than twice the number of new cells**. Exactly half at each finite lap would be false.

## What changed, and when?

- The final positive-time visit to the origin is at **120,117,065,932**, the 6,608th such visit. Full blank playback supplies the count through the certified entrance. Every later read lies outside an expanding omitted rectangle containing the origin, so the count is final.
- The first sustained high-discovery sample is at **120,679,000,000**, 561,934,068 moves later. Using the archived draft’s diagnostic, I sampled area each million moves and asked when every subsequent complete 100-million-move window through 125 billion added at least 49 million cells. The preceding window added 48,694,368 and this one 49,193,928. This is a finite threshold, distinct from the exact recurrence.
- The certified entrance at **120,843,081,688** is the first of 2,150 consecutive matches among 2,901 sampled clocks from backward extrapolation of this particular north-phase law. At the immediately preceding predicted clock, 120,842,808,124, the area and box match but the head is eight cells west of the predicted position. That north extension happened 16 moves earlier. This falsifies extending the same law by a whole block. Other phase conventions could give earlier entrances.

There is also a local diagnostic of how the two tracks become indistinguishable. Remove the eight strip passages, contract the corners by two cells on each axis and align the shortened block by its predicted start. The last differing position occurs at move 120,842,996,375 and the last differing heading one move later. At 120,842,996,379 the two reads are colours 1 and 2. Both say right. From the following clock through the entrance, all 85,309 recorded positions, headings, reads, areas and arrival flags agree with this particular extrapolation. The [mismatch log](backward-control.csv) describes samples of the two paths. It does not assert equality of their complete planes.

## Why the proof needs more than the clock

The large checkpoint's resumed drift is west by two cells over four moves. All 260 later observed extent changes repeat west, south, east, north. The lead-in ends at 137,221,533,124. The following [64 circuits](laps.csv) reach a depth of 125 sites from the current perimeter. A 32-layer check would miss dependencies. The first circuit takes 736,762 moves and adds 368,347 cells. The second takes 736,802 and adds 368,325. Testing a single circuit as a repeated block fails on **42** image comparisons. The two-lap check passes all 3,340,561 comparisons at this later control entrance. The earlier certificate predicts every one of the 260 saved extent changes.

At the earlier entrance the east and west cuts must accommodate features left at different distances from the corners. A central cut in both directions gives 233 mismatches. Separate cut positions solve this problem. Erasing only the terminal visit flag while leaving the zero colour unchanged causes exactly one failed comparison. [Controls](rejections.log) The [same checker](certify.cpp) also independently reproduces the original **LRRRRLLR** certificate with 19 circuits and 4,245,122 comparisons. The independent blank replay also matches all 139,044 archived clocks through move 21,664,540,532, including the 59 positions that were recorded, and the [five published query clocks in that interval](eight-checkpoints.csv). The checker further handles **LRLLLRRLRLL**, the [formal expanding-square example](https://github.com/lcww1/turmite-lean/blob/3f87fc8d87abc4e61f92ad000ad06677f0f7da45/TurmiteLean/Highways/LRLLLRRLRLL.lean), by allowing the two horizontal cuts to differ too. At its northern clocks Tₖ = 454 + 300k + 64k² the visited area is 121 + 88k + 16k². Its box also fills in the limit, with area per move tending to **¼**. A filled square alone does not determine the growth coefficient.

## Evidence and limits

Golly 5.0, the pinned production CPU bridge and the separately recorded trace agree at 116 sampled states in four 2,048-move windows. They include the earlier proof entrance, a much later entrance, a depth-125 turn and a continuation after 64 circuits. These are full states of finite restricted seeds at the exact coordinates, heading and phase. The seed retains each future read cell's starting colour for that window. Unread cells are set to zero. Golly visit history is **not measured** in these comparisons. Separate replay and closure of the visit flags establish the area.

**Validation correction.** The first draft of the depth-125 probe reused a buffer after locating the deepest turn. Clearing only the loaded rectangle left data in the surrounding margin. The engines agreed with each other on that finite seed, but the independent analytic query exposed an incorrect position. All 29 sampled hashes in that temporary window were wrong for the intended walk. The loader now clears the entire allocation. We regenerated all four windows and reran both engines. The other 87 hashes were unchanged. All 116 final hashes and all 8,196 head and read samples from the four windows agree with the certified trajectory. The block certificate uses fresh state and was unaffected. The four older Field Atlas windows were rechecked separately against their original evidence, including 857 stored hashes. [Comparison counts](corrections.log) · [Earlier checks](older_golly.log)

**Record audit.** The [137,220,849,664-move replay](native.log) reproduces the [65 earlier measurements](historical.log) and matches both historical checkpoints in every colour, visit bit, pose, area and extent. The independent shorter blank replay produces the same earlier rim. All 4,185 direct post-entrance samples agree with the exact continuation. In 150 progress lines covering [127 distinct clocks](heartbeats.csv), 11 distinct printed areas wrap as signed 32-bit values, seven of them negative. These values reflect a display error. The true area reaches two billion at move 124,265,033,431 and 2³¹ at move 124,560,089,674. No negative area enters the recurrence.

See [reproduction notes](README.md), [the finite verification](verify.py), [the exact queries](queries.csv) and [the proof](PROOF.md). The full dynamical result awaits independent review.
