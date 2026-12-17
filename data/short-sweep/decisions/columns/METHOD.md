# Why two short pieces can control an entire crossing

[Results](README.md) · [Reproduction](REPLAY.md) · [Kernel log](checks/kernel.log)

All coordinates here have undergone the same half-turn. Clock t describes the head before the turn at departure t. At column x write p = x mod 2, n = x−140 and q = ⌊n/2⌋. We call the first arrival at x the mark. The proposed mark is (x, 41−x) east. A crossing runs from that mark up to but excluding the next mark.

## A reference field with the middle omitted

The six rows of [gates.json](output/gates.json) consist of strings of hexadecimal bytes. Select row n mod 6. Execute begin, q copies of climb and top. This takes 8x plus 97, 221, 101, 205, 85 or 165 moves respectively and ends facing south at (x−6, x−92). For the reference calculation alone, put the head at (x−10, 16−x) facing south with the tape unchanged. Read bottom for 181 moves. The next mark follows.

The bytes encode physical old colours with one extra distinction. A virgin departure has byte 0. After any departure the new byte is 1 + (old byte mod 19). Thus byte 19 represents an old cell currently at colour 0. The zero count of the fixed pieces is 2x−28+7p. A 16-move climb copy advances four rows and has four virgin departures.

[exterior.py](source/exterior.py) starts on blank, checks all 1,789,227 moves to column 140, then checks the fixed pieces at x = 140 through 299 in order. The [receipt](output/exterior.log) records 333,268 verified departures after the blank prefix. No success of a physical interior is needed for this computation.

### Why the finite calculation suffices

In a column j all these departures have abscissa u between j−43 and j. The start and bottom have latitude at most 196−j, the top lies between j−92 and j−69. The repeating part has latitude a−j+4r, with 189 ≤ a ≤ 196 and 0 ≤ r < ⌊(j−140)/2⌋. The six small templates check these inequalities and their connecting poses.

For a query (u,v) in column x ≥ 300, all earlier possible contacts come from j ≥ u ≥ 257. The blank prefix cannot contribute. Reduce x, j and u by six. All six-phase rows stay the same and the new repeat count is smaller by three.

* For v ≥ 0, send v to v−6. Both old and new starts and bottoms are out of reach. Match top departures directly. Drop the first three climb copies, which cannot reach v, and send r to r−3.
* For v < 0, send v to v+6. The tops are out of reach. Match starts and bottoms directly. Drop the last three climb copies, which cannot reach v, and keep r.

This matches ordered lists of labels at a single queried site. The mapping need not be a bijection on the plane. In particular the first departure and every modular update reduce to an earlier checked list. [Descent.lean](proof/Descent.lean) proves the shift, history transfer and coverage lemmas for lists satisfying these finite bounds.

Define the pocket at x by

    u ≤ x−4,     17−x ≤ v ≤ x−92,     u−v ≥ 55,     u+v ≥ 0.

Each pocket cell has already been used by the time the reference walk reaches the upper gate. The finite panel checks this directly. For later x, the core 28 ≤ u ≤ 256, −u ≤ v ≤ u−55 is covered by the end of 299. At u ≥ 257 the same six-column contraction maps a pocket query to the earlier pocket and preserves its history. The current bottom has no departure inside the pocket, so the cover is available before the bottom runs.

## What still depends on the actual ant

The reference field omits all writes between the gates. In the physical walk, require the first exit from the pocket to be at the stated lower pose whenever the walk arrives with the reference exterior. [FiniteExit.lean](proof/FiniteExit.lean) proves that a first exit exists, without assuming a duration bound. To see the idea, a walk trapped in a finite set would have a recurrent site of maximal coordinate sum. Beyond transient visits, parity fixes the incoming axis and maximality fixes the approach. Cycling through every colour eventually sends it above the maximum.

Only the **identity of that exit** remains an open dynamical premise for this reduction. We do not assume arbitrary fillings of the pocket give that exit. The past inside it matters. On the stated premise, omitted writes cannot affect the bottom or any later fixed pieces. The bottom avoids the current rectangle given by the first three coordinate bounds. Every later climb or top avoids every preceding rectangle. The rectangles are nested. Hence agreement of the actual and reference exterior propagates. [GateBridge.lean](proof/GateBridge.lean) formalises this comparison and rules out eventual translation on that premise.

The visited set counts all distinct head positions including the current one. At T(140) the reference has made 33,837 distinct departures plus one new arrival. The interior adds no virgin sites by the cover above. Every mark is new. Counting departures rather than arrivals exchanges one new endpoint for the other, so the gain stays the same. [Amount.lean](proof/Amount.lean) proves this with unbounded departure counts projected to physical colours. Its cardinality theorem has the additional finite inputs Recipe and the first-time check, in addition to Exterior and ExitAtBottom. Neither the numeric reference certificates nor the finite prefix have been imported into Lean as proof objects.

### A named pair of old reads and the memory criterion

Consider (x−1, 41−x) and (x, 41−x). Offsets 3 and 4 respectively read colour 1 and write 2. The next departures from those same cells read colour 2 at offsets d−3 and d−2. The earlier turn is L and the later turn R. The separation in either pair is d−6 moves. The six templates check the last and first occurrences, and the middle stays too far west to visit them. This yields two explicit signals whose age and distance grow with x.

[Signals.lean](proof/Signals.lean) proves this statement under the gate and marker hypotheses. A long read for a lookback D is a nonzero old colour with no departure at that cell in the preceding D moves. Here the later read qualifies precisely when D < d−6. In particular equality is excluded.

[North.lean](proof/North.lean) proves the translation to the companion TurmiteLean memory study. Its north-facing blank orbit at (X,Y) with direction (a,b) maps to (−X,−Y) with direction (−a,−b). At every site the corresponding old colour is unchanged. The two state definitions use different heading and tape representations. The proof checks all 19 letters and four directions, commutes one physical step, then inducts on absolute time. It proves that the long-read predicates agree at every time. Given the same exterior, marker and exit hypotheses, the paired signals supply the companion study’s Remote witness beyond any finite region, at any requested age and time. Its nonhighway_iff_remote then gives a second conditional exclusion of a highway.

## A smaller region for the two excursions

A stronger observation isolates the unknown motion in the upper half of the pocket. Let U be the subset with v ≥ −3. The two proposed passages through U are separated by a deterministic lower run. The complete sequence after the lead is as follows.

| Part | Starts at | Ends at | Moves |
|---|---|---|---|
| First upper | (x−6, x−92) S | (x−6+p, −4) S | open |
| First lower | (x−6+p, −4) S | (x−5−p, −3) N | 4x−370 |
| Second upper | (x−5−p, −3) N | (x−4−p, −4) S | open |
| Second lower | (x−4−p, −4) S | next mark E | 2x+469+32p |

The last 181 moves are the original bottom. The two proposed exits from U are stronger hypotheses than the single pocket exit. [halves.py](source/halves.py) extracts lower strings r,s from x = 140 or 141 by parity. Extend r with q copies of its first four bytes in front and q copies of its last four after. Extend s with q copies of its first four in front. These four-move loops shift vertically by two. They have no virgin departures. Before the final 181 moves both lower pieces remain in the original pocket. All their departures are below U.

The [external check](checks/halves.log) replays the field with only the two U passages omitted, verifying 1,048,780 exact reads in columns 140 through 399. For x ≥ 400, histories of a fixed query have j ≥ x−43 ≥ 357. Reduce x, j and u by 12. For v ≥ 32 reduce v by 12, for v ≤ −32 increase it by 12, and otherwise leave v unchanged. On the climb, remove respectively the first six copies, the last six copies or three at each end. The first and last six lie beyond the required middle band by the inequalities in the checker. Top and bottom fixed pieces only contribute on their own side. The new descending loops are anchored at −4 and repeat downwards by two. For a low query remove the six nearest the anchor and renumber. For a central query remove the six farthest from it. The ascending loops are the reverse ordering of this construction, ending at −3. None can affect a high query. This preserves ordered local lists. Future lead pieces and lower pieces avoid all earlier U regions. Thus the lower paths are forced if the two upper exits persist.

The vertical drops in the two upper trips are x−88 and 1. From vertical arrivals the first move is horizontal. The upper trips therefore cost at least 2(x−88)+2 moves together. Adding the fixed lengths and minimising by the six phases gives **d ≥ 8g+234**. [TwoPass.lean](proof/TwoPass.lean) proves this implication from the actual poses and timing decomposition. An upper bound requires control of the unknown excursions.

## Why the doubling columns take an extra 16 moves per level

Write L = 3·2ᵏ and x = 90+L. At the upper gate inspect five columns from x−8 to x−4. Read each row west to east and the rows bottom to top, starting at v = −3. A dot means that the tile never needs to read this site. All specified numbers are physical old colours at entry.

| Tile | Rows in order | First descent | Ascent | Return |
|---|---|---:|---:|---:|
| Plain | · · 8 5 4 / · · 8 5 4 | 4 | 4 | 4 |
| Marker | · 10 8 5 4 / · 10 6 5 · / · · 6 5 · / · · 8 5 4 | 8 | 24 | 8 |
| Cap, lower four rows | · 10 8 5 4 / · 11 6 5 4 / · 11 5 4 4 / 12 9 · · · | | | |
| Cap, upper four rows | 10 9 5 5 · / · 10 6 4 · / · · 6 4 · / · · 6 4 · | 20 total | 18 including turn back | included |

The first descent enters each piece on x−6 facing south. After the first lower excursion the ascent enters on x−5 facing north. The cap turns it into a descent on x−4. The pieces use disjoint rows and retain their writes between passes. [Tiles.lean](proof/Tiles.lean) checks every local physical transition with the kernel. [Stack.lean](proof/Stack.lean) proves composition for **any** finite order of plain and marker tiles under one cap. The stack of height h with r markers gives exactly 2h+4 moves in the first upper passage and 4h+16r−14 in the second. The intervening lower excursion only has to restore the correct pose and leave the strip unchanged. These local and stack statements do not rely on the blank-start conjecture.

The inferred stack has k−1 levels of heights L/2, L/4, …, 6 from bottom to top. Each starts with one marker, then has enough plain tiles to fill the remaining rows. The cap adds eight rows. Thus h = L+2 and r = k−1. The exact spacing is unnecessary for the clock. Summing both upper runs, both lower runs and the lead gives

    d(90+3·2ᵏ) = 20(90+3·2ᵏ) + 16k − 370.

This is a sufficient local pattern, with the actual input field still to prove. The [path generator](source/resetpath.py) predicts detailed read streams. [resetcheck.py](source/resetcheck.py) independently verifies the contact constraints, full available streams and 20-component histograms. Count agreement alone is weaker than chronological equality.

[Dyadic.lean](proof/Dyadic.lean) proves that the indicated clock for all sufficiently large k would exclude every eventually affine rule for individual durations on residue classes of fixed width. For any width choose two sufficiently late doubling columns with the same residue. Repeating the same index gap gives a third with that residue. Column gaps scale by a power of two, but the correction increases by the same positive amount twice. The corresponding slopes disagree. This does not exclude schedules for sums over larger blocks whose internal durations vary.

