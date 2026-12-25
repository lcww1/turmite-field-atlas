# Ten visits, 22 unequal states

Liam Welsh · 25 December 2026 · RLLLLRRRRR

**The original pair has completed a cycle of digits together.** A is (47,10) and B is (47,9). Starting blank, the first ten departures from A and the first ten from B fall on exactly ten home-to-home trips, one departure from each per trip. Both read 0 on their first departure, then 1, and so on through 9. On four trips A comes first, with B one move later. On six B comes first, with A three moves later. That gives 4 × 1 + 6 × 3 = **22** states with unequal digits. We count the state after each physical move, including the write, and use pre-read clocks for departures.

Equality at every home follows by checking these ten trips and the total departure counts. This is a finite result. It does not assert that the pair can never separate.

## How to check completeness

[The extractor](../code/ten.cpp) replays the first ten million moves from blank and six full ten-billion-move slices starting at 6.65, 9.38, 10.66, 22.76, 23.61 and 26.73 trillion. Every slice matches all 20,064 final departure counts, last-write stamps and the final pose in the corresponding archived ledger. The two counts and stamps agree across every omitted interval. Counts are cumulative and monotone, so no departure at either site is missing between these slices. This argument depends on the archived ledgers belonging to the same walk. It does not rerun the entire 27 trillion from blank.

[The ten home boards and clocks](../witness/ten.bin) and [complete trip ledger](../data/pair-history.csv) allow a shorter check. The Python verifier replays all ten trips and tests that the actual walk follows the initial frozen circuit on each. It also compares the last two totals and stamps with the 27-trillion restart. An additional vector-based replay verifies the entire block containing the final preparation and both its home boards.

## What changed on the tenth trip

The 588-move [trip](../data/preparation.csv) starts at 26,738,158,958,220. The three arrivals at (47,11,S), (47,10,E) and (47,9,S) read 9 at offsets 238, 241 and 242. All three writes leave 0, which still gives a right turn. This is phase 4 modulo eight. The earlier phase-zero prediction applies to a **change of turn**, so it has not yet been scored at the original pair.

The two cells directly west are more consequential. Each is visited twice, reading 3 then 4 and ending at 5. They change their turn from left to right. When the walker returns home at 26,738,158,958,808, the original four- and twelve-pose circuits remain intact and a second four-pose circuit has closed.

| Order | Incoming pose | Digit |
|---|---|---:|
| 1 | (47,10,E) | 0 |
| 2 | (47,9,S) | 0 |
| 3 | (46,9,W) | 5 |
| 4 | (46,10,N) | 5 |

The eastward arrival at A was on the 588-pose home circuit. It is now trapped on this square. The southward arrival at (47,11) has also moved onto a separate twelve-pose circuit. [Five small examples](../examples/check.py) include a 460-cell replay of the preparation.

## Exact restriction on the next visit

[Prepared27.six](../lean/Prepared27.lean) starts at a reachable home with both western digits equal to 5. Suppose the two original circuits remain intact at the start of every trip through the proposed visit. Then either (46,9,E) occurred on at least six earlier trips, or (46,10,S) occurred on at least six earlier trips. Combining three visits of each kind is insufficient. A trip using both contributes to both counts.

The western digits need six writes from 5 to reach 1. Before the sixth visit the square blocks one heading at each western site. The two original circuits block the other headings of A and B. Each trip follows the frozen map it began with, so even the trip that opens the square cannot enter it that way. The proof does not guarantee contact on the seventh trip. Another port changing the original circuits would end this particular test.

[The four-circuit calculation](../data/junction.csv) gives a separate forecast from the final home. The 32 distinct poses occupy 25 cells. Seven cells use both legal headings, leaving 18 exposed headings. The two-circuit bounds and the four-circuit bounds apply up to their respective first switches. Bounds on trip number are necessary conditions only.
