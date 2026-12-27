# A delivery hidden from the outer recorder

Liam Welsh (lcww1) · RLLLLRRRRR · One natural example from the original five-pose watch

Run `python3 -I replay.py`. The only starting state is the 20,064 colour bytes at home at move 51,492,385,307,684. The script takes every step for 60 consecutive trips and compares the forecasts and observed outer reads. The grid is x-fastest with x from −55 to 76 and y from −76 to 75. Home means (0,0,N). Clocks refer to departures. A loop is the circuit through (46,6,S) if further writes are disabled. Radius is min max(|x|,y,−1−y) on that loop. A smaller radius does not mean the ant moved the target.

| Trip | Moves | Circuit length | Radius | Result |
| ---: | ---: | --- | --- | --- |
| 1 | 164 | 476 → 564 | 18 → 6 | Cut after 63 moves |
| 7 | 124 | 564 → 604 | 6 → 3 | Cut twice, after 11 and 9 |
| 55 | 84 | 604 → 676 | 3 → 1 | Cut three times, after 1, 7 and 29 |
| 59 | 4 | 676 → 636 | 1 → 0 | Survives to home |
| 60 | 636 | 636 → 4 | 0 → 45 | Reads the target and detaches |

The other 55 trips did not alter the target circuit at closing home. The first 59 trips lasted 996 moves, never passing radius 18. On trip 59 the square read 8008. The second and third departures changed turn, retaining 633 of the 676 poses. On trip 60 the head read colour 5 at (46,6,S) at offset 280, exactly 51,492,385,308,960. All six failures and the successful opening were invisible at radius 27. Read the full forecast in block150.json, recorded by local digest before the corresponding physical block. This example was selected afterwards.
