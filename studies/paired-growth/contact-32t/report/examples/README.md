# When could the connection still change?

Liam Welsh (lcww1) · RLLLLRRRRR · 25 December 2026

Run `python3 -B check.py` here with Python 3.11 or later. The script predicts from the initial digits and query headings, then replays each physical write with a separate stepper. No network or dependencies are needed. These are nine chosen examples. The full study verifies their origin from physical counts.

A clock is the number of moves completed **before** reading. Turn according to the old digit, increment it modulo ten and move forward. Digits 1–4 turn left. Increasing x goes east, increasing y goes north. Headings 0,1,2,3 denote N,E,S,W. Rows begin at y = −76 and columns at x = −55. A trip runs from (0,0,N) to the next visit to that pose. A link means that, with writing paused, following the turns from home would reach the indicated heading.

The partner is the other heading at the opening cell. The target may be elsewhere on the circuit that joins home. Each row begins at the first join. Subsequent offsets alternate between loss and reconnection. A dash means the target stays linked. Timing runs from the opening write to the deciding write. Remaining moves start immediately after the deciding write.

| Opening clock | Tracked target | Target changes after the opening | What to look for |
| ---: | --- | --- | --- |
| 31,059,595,189,889 | (−5,24,W) | 18 | The partner detaches on a four-pose loop after 3 moves and reconnects at 14. |
| 31,088,309,267,103 | (29,5,S) | 13, 15, 37, 39, 42, 178, 188 | The target reconnects after a gap of 136 moves. It loses the link again at 188. |
| 31,099,584,832,035 | (−15,20,E) | 45 | The partner detaches on an eight-pose loop after just 1 move. |
| 31,104,304,263,416 | (43,2,E) | 1 | The first registered outer switch opens a circuit of 588 poses. The next read detaches 64. The remaining 294 moves cannot restore it. |
| 31,192,000,154,892 | (0,12,S) | — | The target is secure immediately. The partner still drops out at 14 and comes back at 16. |
| 31,220,002,548,323 | (12,12,S) | 12, 14 | The last reconnection settles the result with 50 moves left. |
| 31,707,021,703,559 | (44,2,S) | — | A route of 212 moves survives the remaining 148 departures. This gives the next row’s opening clock and digit 0. |
| 31,707,021,703,920 | (44,0,S) | 66, 69, 76 | The centre reconnects for seven moves. The opposite heading disconnects at 11 and stays detached. |
| 31,797,232,740,278 | (44,0,S) | — | The centre remains connected despite the loss of the opposite heading at 7. Two actual visits follow. |

The seventh and eighth boards are consecutive. At the first opening, the digit at (44,2) is zero. None of the remaining 148 departures touches any cell on the 212-move path from home to (44,2,S). Neither leg has an earlier read at (44,2). The opening write takes one move, so the predicted arrival comes 1 + 148 + 212 = 361 moves later. The checker calculates this before it consults the next board.

The ninth case starts two moves before the decisive switch at (1,1,N). One of the nine remaining departures shares a cell with the route to the centre. It reads 2 at (1,0,W), keeping the left turn. The next home-to-centre route therefore retains its 252 moves. The prediction is a read of 9 after 1 + 9 + 252 = 262 moves. The checker derives the next two trips from this single starting board, then separately replays every write. It finds the second read, 0, another 488 moves later.

At the second visit the read of 0 opens a connection to (−45,46,W) on a 796-pose circuit. After three moves the opposite heading (44,0,N) detaches on a square of four poses. One move later the western heading detaches on a circuit of 804 poses. It is never visited on that trip. The example also checks this entire third-trip exchange history.

The opening trip is supplied. The scripts do not predict the waiting time to that trip. `links32.py` works out the frozen itinerary and reduces it to the headings that matter to turns and queries. `last32.py` identifies the next change from the home-to-target arc or the detached target circuit. `decision32.py` independently tests when two endpoints become separated after cutting the incoming edges at home and target. Its alternative subsets of swaps test mathematical robustness. They are not alternate physical walks.

At each change, `snapshot32.py` makes a second prediction using only that new board, the current pose and the query. Trace the frozen return to home. The next change occurs at the first shared cell with a digit of 0 or 4 on the protected route. The route is the path from home up to the target when linked, or the target’s own loop when detached. The query must be absent from the rest of this trip. The example checker confirms every next change, including when no further change occurs.

Tim McNamara’s [census](https://github.com/timClicks/turmite-autoresearch) motivated this work.
