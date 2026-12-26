# Why the two circuits stayed connected

Liam Welsh (lcww1) · RLLLLRRRRR · 26 December 2026

A clock counts completed physical moves. At clock t, the current colour is still on the board. The move reads that colour, turns, advances it modulo ten and enters the next cell. A pose includes the incoming heading. North, east, south and west are 0, 1, 2 and 3.

The two targets are (43,1,S) and (43,−2,E). On the frozen board the ant follows the turns without changing colours. Home means (0,0,N). A connection means that a target belongs to the frozen circuit through home. A physical visit requires the moving ant to reach the specified position and heading.

## The successful trip

| Clock | What changed |
|---:|---|
| 39,011,159,783,376 | (38,2,S) read 9, turned right and left 0, another right. |
| 39,011,159,783,378 | (37,1,S) did the same. |
| 39,014,883,416,160 | (38,2,S) read 0. The next turn there became left. The upper circuit joined home. |
| 39,014,883,416,161 | The second read at (37,2) was 4. The resulting right turn severed the connection. |
| 39,014,883,416,162 | (37,1,S) read 0. The upper circuit rejoined home. |
| 39,014,883,416,169 | The lower circuit joined as well. |
| 39,014,883,416,332 | The ant reached home. Both targets lay on the same 332-pose circuit. |
| 39,014,883,416,478 | On the next physical trip the ant read 0 at the upper target, offset 146. |
| 39,014,883,416,517 | It read 0 at the lower target, offset 185. |

The trip beginning at 39,014,883,416,000 was number 1,090,243,483 from the previous home cut. Its first switch was one of the two tied minimum bounds. The actual wait far exceeded that bound of 28. Both subsequent target visits occurred before the next home at 39,014,883,416,664. By then the two targets were in separate 20-pose circuits.

## Hold the approach fixed

Compare the last six departures in the upper half of two trips. The paired switch at a site is on if its turn after the trip differs from its turn before it. We vary the starting digit at that site and its reflected copy while preserving every turn in the approach trip. The six switches describe the resulting frozen board.

| Switch | Earlier trip beginning 38,941,871,821,064 | Later trip beginning 39,014,883,416,000 |
|---|---|---|
| A | (40,2) on | (38,2) on |
| B | (39,2) on | (37,2) on |
| C | (39,1) on | (37,1) on |
| D | (38,1) off | (36,1) off |
| E | (38,0) off | (36,0) off |
| F | (37,0) on | (37,0) off |

Let G mean that C is on, or that A is on and B is off.

- Earlier, the connection survives exactly when G holds and D and F are both off. With the measured F switch, the compressed home path goes directly through the two copies of (37,0) and back to home. It skips the targets. Turning off F alone changes the outcome to a 468-pose circuit through both targets.
- Later, the connection survives exactly when G holds or when D and E are off and F is on. With the measured C switch the remaining three choices cannot cut the connection. Suppressing C alone, with A and B still on, leaves both targets off the 260-pose home circuit.

The same six switch settings are easier to satisfy in the later layout. Every setting that works on the earlier board also works on the later one. The converse fails. The role of F depends on the surrounding route. Switching F back on in the later layout still gives a connection.

## What the checks establish

[The short replay](../examples/return40.py) verifies both real trips by changing the cell after every read. For each layout, it tests all 64 switch settings using representative paired digits. It verifies that the approach path stays fixed, then follows the entire frozen circuit. Grouping possible digits by the final turn gives 5,832 starting assignments on the earlier layout and 10,368 on the later one. The assignment counts differ because a site may have one or two reads and right and left runs have different lengths. Each class receives one vote in the reported 10/64 and 43/64. Those fractions are not probabilities. No claim is made that an edited board is reachable from blank.

The replay also retains just home, the two targets and the two possible incoming headings at each of twelve cells. It replaces each intervening route by a jump to the next retained pose. A changed turn exchanges the two outgoing jumps. The [128 full comparisons](../data/logic40.csv) check the entire ordered list of retained poses. [Lean](../lean/Return40.lean) checks the two decision rules and strict inclusion on the two resulting 27-vertex tables. The correspondence between tables and fields is checked by replay. The proof assumes these tables.

The clocks and order of contacts use the measured physical register. [The forecast samples](../data/readtiming40.csv) distinguish advance calls from later replays.

## A further test in the same trillion

Another pair, (38,0,S) and (38,−1,E), belonged to the new growth sequence. Its reconnecting trip started at 39,389,627,636,360. It also took 332 moves. Only the final switch of the six was on. Both targets joined at consecutive offsets, 165 and 166, and the next 380-move trip visited the upper and lower headings at offsets 180 and 199.

[The comparison](../examples/contrast40.py) uses the same labelling convention on (32,2), (33,2), (33,1), (32,1), (32,0) and (33,0). A connection occurs exactly when A is off and either C is on or D and E are off with F on. The [64 settings](../data/contrast40.csv) give 18 connections. They all fall among the 43 settings that succeeded in the earlier column-43 return. The other 25 settings give different answers. The two actual settings both work under the column-43 rule, but matching the observed outcome alone would conceal these differences. The third table and inclusion are checked in the same Lean file.
