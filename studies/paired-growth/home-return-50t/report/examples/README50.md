# How a route gains four poses before the ant changes course

Liam Welsh (lcww1) · RLLLLRRRRR · 27 December 2026

Open `detour50.html` offline to compare the last two rows at each move. Run `python3 -I natural50.py` in the extracted directory. Requires Python 3.10+ with no external packages. The compressed board contains 20,064 digits from the home trip starting at physical move 47,000,376,599,820. It was recovered by an independent counter replay. The script checks the field digest, replays the approach and tests each write on four copies. North, east, south and west have heading codes 0, 1, 2 and 3.

At move **47,000,376,599,939**, the departure at (−36,11,W) opens a link to (−39,6,W). The route to that target is the sequence obtained from home by following the current turns without writing. On each copy the route initially contains 137 departures. Offset 0 denotes the opening departure. A cut is the first writing step after which the target is absent from the route. The board changes one tick after the departure clock.

| Digit at (−35,11) | Digit at (−33,12) | First change | First cut |
|---:|---:|---|---:|
| 4 | 9 | Cut at 7, natural run | 7 |
| 4 | 0 | Cut at 7 | 7 |
| 3 | 9 | Cut at 11 | 11 |
| 3 | 0 | Insert four poses at 11 | 19 |

These choices preserve every initial turn. Only the first row is a natural observation. The other three rows are retrospective experiments on the pre-opening field. They isolate an effect first detected in the fifth preregistered edited arm. We tested all single and double edits from the natural board towards that arm's 14 differing digits. No single edit produced an insertion before a revisit to a switched cell. Exactly one pair did.

## Why the last two cases differ

At offset 10, (−33,12,E) reads 9 versus 0. Both turn right. The writes leave 0 versus 1, so a future departure from the other direction would turn right versus left. At offset 11 both walks read 4 at (−33,11,S). The first route returns home without the target. The second inserts (−32,11,E), (−32,12,N), (−33,12,W), (−33,11,S) before resuming its previous route. Its length grows from 137 to 141. The changed exit has affected the frozen route before the ant itself returns to that exit.

The physical turns first differ at offset 14. Positions first differ at 15, namely (−33,13,N) versus (−33,11,S). These clocks describe the physical paths. The connection already differed after the departure at 11. In trace50.csv a distance of zero means disconnected.

## What distinguishes a natural opening

The first change of a natural route is much more constrained. Consider an actual RLLLLRRRRR trip from a reachable home field. Freeze the board just after any departure. Suppose the home circuit encounters the target before it encounters the current head, and the remaining path from the head back to home is disjoint from the home-to-target prefix and excludes the target. Here the prefix includes the departure from home and excludes the target.

* **Natural50.tailStable** proves that the untravelled suffix up to the first home return keeps its exits after the next write. It uses the existing edge labels and reachable-trip invariant from Paint and Excursion.
* **Natural50.cutOrSame** follows the first changed exit along the old prefix. It points to the ant's old successor, which leads back home without the target. If no exit changes on the prefix the route is identical.
* **Natural50.noFirstDetour** iterates this argument on the writing walk. At every step until home, the original prefix persists or there is a first disconnection. Reconnection after a cut is possible. In the 3/9 experiment this happens after departure 14.
* **Natural50.oddAhead** proves a separate reachability test. If two different legal poses on the remaining suffix share a cell, the current digit there must be odd. They still have the common home label and neither has been written yet. The two legal headings exhaust the possible departures at that cell. Our script checks that B is such a cell, so both edits with B set to 0 are unreachable in this phase. Passing alone does not certify a board.

These arguments use the RLLLLRRRRR rule, blank-start reachability and the specified order on the frozen circuit. No estimate of the waiting time to side 153 follows from them.

## Conditional proof

Run `sh checkLean.sh` with Lean 4.34.1 on PATH. The path hypotheses in Detour50.lean concern the opening field. For the cut and insertion, detour50.py checks the unchanged intervals and swapped exits used in the proof. The proof does not certify the entire physical simulation or assert that these edits must recur naturally.

Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch) that motivated this study.
