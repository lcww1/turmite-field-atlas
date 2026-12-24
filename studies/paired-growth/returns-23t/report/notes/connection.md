# How a route reached home twice

Liam Welsh (lcww1) · 24 December 2026 · RLLLLRRRRR

At 22,767,009,206,168 the walk read **4** at the marker (48,10,N). The previous departure from that cell had been 12,097,339,051,620 moves earlier. Only **1,136** moves separated this visit from the next. What changed?

A home is the incoming pose (0,0,N). Freeze the current digits and follow turns without incrementing. Each reachable heading has one successor and predecessor. A specified pose therefore belongs to a cycle on the observed finite routes. At the **start** of a home trip its frozen route gives the actual sequence of poses until the next home. In the middle of a trip a newly calculated home route is a projection. A change to that projection can help the next trip without changing the path already being followed.

## How the marker loop moved inward

[Every opening and cut](../data/all-windows.csv) · [Selected home boards](../witness/relay.py) · [Measurements](../data/relay.csv)

Count distance from the two home rows by taking the minimum of max(|x|, y, −1−y) over all poses in the marker loop. Zero means the loop reaches the home axis at x = 0. Check membership of (0,0,N) separately. The table gives every trip in the episode with an opening, a cut or a physical hit. The before and after columns refer to the two bounding homes.

| Departure | Moves | Radius before → after | Openings | Cuts |
|---:|---:|---:|---:|---:|
|22,765,673,076,564|500|41 → 30|3|3|
|22,766,872,210,636|308|30 → 25|2|2|
|22,766,876,169,316|284|25 → 24|2|2|
|22,766,930,035,740|204|24 → 24|2|2|
|22,767,001,577,988|252|24 → 22|2|2|
|22,767,001,586,956|124|22 → 21|2|2|
|22,767,008,067,844|236|21 → 18|3|3|
|22,767,009,075,604|244|18 → 14|2|2|
|22,767,009,133,324|116|14 → 11|1|1|
|22,767,009,200,740|76|11 → 8|1|1|
|22,767,009,205,660|236|8 → 1|1|1|
|22,767,009,205,924|12|1 → 0|1|0|
|22,767,009,205,936|1,196|0 → 0|0|0|
|22,767,009,207,132|1,060|0 → 42|0|1|

The full ordered marker cycle after each listed trip equals the one before the next listed trip. We checked the poses, including headings, starting at the marker. A failed opening can leave behind a different loop closer to home. The non-increasing radius through first contact is an observation for this episode. It need not hold in other episodes. Most of the wait after the first row was spent getting to the second.

The first 21 openings closed in the same trip. On the penultimate attempt a write at (8,1,E) joined the cycles. The write at (1,−1,N) split them 119 moves later. The home route shrank from 1,200 poses to four. The detached loop retained (1,0,W) and 1,195 other poses. Four right squares and one 12-move trip left that cycle intact. On the second 12-move trip, (1,0,E) read 0 at **22,767,009,205,929**. The turn change joined the cycles once more. Three further turn changes left the marker connected at departure.

The walker visited (42,6,S) at offset 204, then the marker at 232. It reached layer 12 at offset 503. All 216 turn changes of that trip kept the projected connection. On the following trip the corresponding offsets were 148 and 172. A read of 4 at (44,−5,W) finally cut the route at **22,767,009,208,039**. The next trip took 36 moves and missed the marker.

## Checking that the upper approach mattered

At the first departure in the table, delay the change on (42,6) by replacing 0 with 8. Change (−49,6) from 3 to 1 for balance and reflect both edits onto row −7. The modified home passes the row, column and local parity checks. Its reachability from blank is unknown.

[The two physical walks](../witness/delay.cpp) preserve the same positions and headings through 22,767,009,206,140. The only earlier read differences are at offsets 200 and 299 of the starting trip. At (42,6,S) the unedited walk reads 1 and turns east. The edited walk reads 9 and turns west. The first position difference is at **22,767,009,206,141**. Through 22,767,009,208,192 exclusive, the counts of marker visits are two and zero. This tests a particular delay with its compensating edits. It does not imply that every way of reaching the marker requires this approach.

## Why a connection can be lost

A write changes routing only on a read of 0 or 4. Switching the turn exchanges the successors of the two incoming headings at that site. If one is on the home cycle, the change joins two cycles. If both are on it, number the poses from home with indices a < b for these headings. A target at m leaves precisely when a < m ≤ b. If neither heading is on the home cycle the switch leaves the home route unchanged. [The checker](../witness/splice.py) compares this rule against direct routing after every switch in the saved trips.

For sensitivity, keep the measured list of later switches fixed. Each omitted exchange costs one. For connectivity at the next home only, contract each final loop to a vertex and draw an edge for each exchange that can be reversed. A successful set must connect the two vertices. Conversely, undoing exchanges on a shortest simple path merges the loops along it. The exchanges at distinct sites commute. This gives a sharp minimum. For continuous connectivity, process exchanges in order, branch on keeping or omitting each, and discard disconnected cases. Contract paths between the remaining switch endpoints, home and target. Equal residual permutations have identical possibilities, so keep the lowest cost and its multiplicity. Every reported example is replayed independently.

In the four older marker windows, final access needed 14, 14, 13 and 14 omitted switches. Continuous access needed 20, 19, 17 and 18. The first three openings here needed 12 each for final access and 18, 17 and 13 for continuous access. The 119-move opening required just one for both. Only the actual successful opening required zero. These calculations hold the write sequence fixed. The separately edited walks generate all their own writes.

## Coverage

The replay checks the ordered sequence of all departures at radius at least 34 against an independent physical index. Between two such trips, a target cycle lying entirely in that band cannot change because none of its sites can be written. For each gap we test that condition separately for the centre and marker. The marker required a direct replay from 22,765,673,077,064 to 22,767,009,205,936. [The C++ replay](../code/window.cpp) rebuilds the target cycle at every potentially relevant turn change, saves opening and closing trips and verifies the complete digit field and pose at the endpoint. [Python](../code/windows.py) reconstructs every recorded event on these boards. A separate check compares the resulting clock, target and direction of every change with the successor exchanges. The [coverage table](../data/coverage.csv) records which argument was used for each gap.
