# A prepared route to column 48 lasted two moves at home

The east side supplies a physical example of the [minimum restoration theorem](routes.md) in a setting quite different from the [northern passage](north.md). A gate at (46,5,E) waits with digit 3. From the right entry point, the route through that gate to column 48 already works. The problem is reaching the entry point.

## The prediction and the arrival order

At 42 trillion, three consecutive eastbound entries into (45,4) on a copy would reach (48,7,E). The actual upper entries into column 45 came in the order 4, 2, 4. All clocks below count completed moves before the read.

| Clock | Entry row | Digits up to return | Return pose |
|---:|---:|---|---|
| 42,384,074,790,517 | 4 | 95 | (44,3,W) |
| 42,384,074,790,521 | 2 | 169729 | (44,1,W) |
| 42,384,074,791,213 | 4 | 07 | (44,3,W) |

The row-2 passage advanced (45,3) once. This changes the second row-4 passage from 06 to 07. Either digit 6 or 7 turns right. Neither is needed on the next proposed route. Starting at (45,4,E) on the new board gives the six reads **1 8 3 9 1 5**, arriving at (48,7,E). The first left turn goes north instead of returning via (45,3). The third read exits through (46,5,E). This is an imposed test.

## Why home missed the opportunity

Start the second trip at 42,384,074,790,940. The physical trip has 636 moves. Trace what a fresh frozen start at home could reach after each write.

| Offset just written | Site and heading | Digit change | Frozen home length | (48,7,E) |
|---:|---|---|---:|---|
| 272 | (44,4,S) | 4 → 5 | 600 | Away |
| 273 | (45,4,E) | 0 → 1 | 624 | Connected |
| 275 | (44,3,W) | 4 → 5 | 596 | Away |

The actual ant turned right on 0. The new digit 1 changed the route for the next entrant, joining a separate circuit of 24 poses. Two moves later a change at (44,3) cut off 28 poses, including both headings at (45,4) and the route through column 48. By the next home the home circuit had length 12. No new trip started during the two-move opportunity.

## The eight shortest repairs

These 138 turn changes touch 46 old circuits and form 69 reflected pairs. Use all 69 as optional restorations on the final frozen board. The upper middle change is at 317, but its reflected partner is at 322. There is no change at 318. This case therefore sits **outside** the survey requiring both middle departures to change their turns.

The exact minimum to reach (48,7,E) is **12 pairs**. Every shortest solution takes the following nine offsets and makes the three choices shown.

* Always take 7, 19, 76, 77, 101, 107, 192, 193 and 304.
* Choose either 21 or 26, either 222 or 228, and either 272 or 275.

All eight combinations work on [full frozen boards](../data/eastRepairs43.csv). All visit (45,4,E) six moves before (48,7,E). Restoring 272 admits the path through (44,4,S). Restoring 275 admits it through (44,3,E) then (44,4,N). All eight retain the prepared turn at 273. Blocking 304 raises the minimum to 13. The other eight shared offsets are indispensable even if more restorations are allowed.

## How to audit the eight choices

[Python](../examples/east43.py) compresses the upper graph at home, the target and both incoming poses of every switch, and checks the eight witnesses on the uncompressed board. [Lean](../lean/East43.lean) checks two integer values at each vertex of the [generated graph](../lean/EastData43.lean). Each value starts at 0 and ends at 12. Ordinary moves cannot increase it. Every increasing move uses a restored label, increases the value by one, and that label can cross only its assigned level. A successful selection must cover all twelve levels.

For each label the first assigned level is at least the second. With twelve restorations the two lists of levels must both be permutations of 1 through 12. Their sums agree, so the levels of each selected label must coincide. Checking the edges with matching levels leaves just the choices above. Lean also checks the eight explicit paths. The certificate concerns the compressed graph. Its connection with the measured digits is checked by code.

The number 12 describes interventions on one frozen board. Future physical trips can make new changes elsewhere and need not make these restorations.

## What could reopen the loop physically?

At home 42,384,074,791,576 we included the detached loop in a family of 13 guarded circuits on 908 poses. Allow either turn in the remaining upper region and stop at any guard. Of the 193 reachable approaches in this relaxed search, six face the new loop. The [chain check](../code/paths31.py) rules out two as the first turn change anywhere in this family.

* The eastbound approach at (44,3) feeds (44,2,S). Each traversal uses both. The latter needs only five visits to change turn, one fewer than (44,3).
* The southbound approach at (48,8) is preceded by (48,9,E). Both need two visits, so the preceding cell changes first.

This leaves [four candidates](../data/eastFrontier43.csv) on one diagonal. These are necessary alternatives **if the first change anywhere in this guard family opens this loop**. A change elsewhere can invalidate the list. No claim is made that the physical walk can supply each of these visits.

| Southbound approach | Required reads at that site | Actual next pose on reading 0 | Frozen moves from the approach to (48,7,E) after the write |
|---|---|---|---:|
| (44,4) | 5 6 7 8 9 0 | (43,4,W) | 7 |
| (45,5) | 8 9 0 | (44,5,W) | 5 |
| (46,6) | 9 0 | (45,6,W) | 3 |
| (47,7) | 5 6 7 8 9 0 | (46,7,W) | 1 |

The opening read is always 0. The physical ant follows the old turn west. The new digit 1 would take a fresh southbound arrival east onto a suffix of the prepared route. This is exactly the distinction between connecting to home and making a physical visit. The [opening theorem](../lean/Opening.lean) gives the frozen connection when a real write exchanges successors with the detached circuit. The [eastern check](../code/eastcheck43.py) tests each suffix and records the actual subsequent contacts. The first two [later touches](../data/eastTouches43.csv) came on the trip that [reconnected the centre](centre.md). The ant read 5 at (44,4,S) at 42,699,116,085,108 and 5 at (44,3,E) three moves later. Both turns stayed right. The same trip could reach the centre without opening the route to column 48.

To reconstruct the first board independently we reversed 5,925,209,848 moves from the 42.39-trillion physical ledger.
