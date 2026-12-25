# Four approaches to home

Liam Welsh (lcww1) · RLLLLRRRRR · 25 December 2026

Run `python3 check.py` beside `approaches.json`. No downloads or dependencies are needed. These are seven exact starting boards for short replays. They do not establish the trillion-move provenance by themselves. The companion study includes the physical counts and an independent vector replay.

A clock is the number of moves already completed. Read the current digit, turn, increment it modulo ten and move one square. Digits 1–4 turn left, all others right. The departure at the read of 0 or 4 uses the old turn. The new digit changes the next turn. Use (x,y,heading) with east and north positive and N,E,S,W numbered 0,1,2,3. Board rows start at y = −76, columns at x = −55. Each trip begins and ends at (0,0,N). A circuit follows the current turns with writing paused. Membership on the home circuit describes that snapshot only.

## A tie on the winning pass

* At 30,009,426,791,136 the 428-move trip reads 9 at (37,4,E) then (37,3,S), at offsets 181 and 182. The two opposite headings A = (37,4,W) and B = (37,3,N) lie on a detached 84-pose circuit.
* At 30,010,160,977,628 the 372-move trip again begins with that 84-pose circuit. The two candidate cells now both show 0. At offset 169 the first read joins A and B to a 640-pose home circuit. At 170 the second read isolates A with (37,3,S), (38,3,E), (38,4,N). B stays on the remaining 636-pose home circuit. At 171 the read of 4 at (36,3,W) disconnects B as well.

The two trips are selected, nonconsecutive observations. The second departure explains why first contact, first switch, and lasting access are different questions.

## A successful approach to (44,0,S)

The third and fourth boards are consecutive. From 30,046,536,955,304 the read of 0 at (43,1,S) at offset 170 attaches a detached four-pose circuit. This link survives the remaining moves to home. The 348-move trip ends with exactly the next stored board. The next trip reaches (44,0,S) at offset 176, reading 8 at 30,046,536,955,828. The delay is (348 − 170) + 176 = 354 moves. The trip lasts 364 moves and leaves this pose on a detached 20-pose circuit.

## A second approach to the same centre that fails after eleven moves

The fifth board starts at 30,409,573,239,392. A 420-move trip reads 3 at (42,1,E) and (43,1,S). This prepares both switches. The next board is its exact successor at home, starting at 30,409,573,239,812. Its 436-move trip reads 4 at these cells and twice more nearby.

| Offset | Clock | Read of 4 at | Circuit containing (44,0,S) after writing | Linked to home |
| --- | --- | --- | ---: | --- |
| 203 | 30,409,573,240,015 | (42,1,E) | 664 | yes |
| 206 | 30,409,573,240,018 | (43,1,S) | 660 | yes |
| 213 | 30,409,573,240,025 | (45,2,W) | 656 | yes |
| 214 | 30,409,573,240,026 | (45,1,S) | 8 | no |

There are two different loss clocks on this trip. At 206 the opposite heading at the first switch, (42,1,W), leaves the home circuit with (42,2,N), (43,2,E) and (43,1,S). Its link lasted three moves. The target (44,0,S) stays on the other part for eight more moves. The guard log follows the former and the centre log follows the latter.

A check six moves after the first switch would still see a connection. The eight-pose circuit uses seven cells, with both east and west headings at (44,1). The two trips contain no departure at (44,0,S). Their outcomes can be compared with the preceding successful approach. These examples were selected after observation.

## A two-move reconnection

The seventh board starts at 30,434,217,077,716 with exactly the same eight poses around the centre. At offsets 145, 146 and 147 the ant encounters (43,0,E) reading 0, (43,−1,S) reading 0 and (42,−1,W) reading 4. The centre circuit expands from 8 to 408 and then 416 poses before shrinking to 20. Home belongs to it on the two intermediate boards only. The ant misses (44,0,S) throughout this 292-move trip.

Tim McNamara’s [turmite census](https://github.com/timClicks/turmite-autoresearch) motivated the investigation. The calculations and these fixtures are by Liam Welsh.
