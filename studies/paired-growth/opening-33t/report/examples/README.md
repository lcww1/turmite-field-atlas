# The first trip that stays connected

Liam Welsh (lcww1) · RLLLLRRRRR · a replay of a recorded event in the 31–32 trillion interval. Thanks to Tim McNamara for the slow-grower census and the collaboration on exact comparisons.

Use Python 3.10+ with a C++20 compiler. Run `python3 -B check.py` from this folder. This compiles two small programs in a temporary directory. It does not download anything. The optional `python3 -B check.py --long` also tests the fourth board, requiring tens of billions of moves and potentially many minutes on one core. No extra packages.

Each input supplies one rectangular board of digits, starting clock and query (44,0,S). Rows run south to north from y = −76 to 75. Columns run west to east from x = −55 to 76. Headings N,E,S,W are 0,1,2,3. Home means (0,0,N). On each move read, turn, increment the digit modulo 10 and step. Clocks refer to the pre-write state. A connection at clock t is created by the write at t. We count the trip starting on the supplied home as trip one.

| Start | Initial radius | Trip that stays connected |
|---:|---:|---:|
| 31,797,232,740,224 | 1 | 8 |
| 31,797,232,638,328 | 12 | 7,488 |
| 31,797,193,037,648 | 23 | 2,908,498 |
| 31,707,021,704,144 | 38 | 6,608,167,882 |

A frozen link can disappear within the same home trip. The final joining write is at 31,797,232,740,278. The walk comes home ten moves later and reads 9 at the target on move 31,797,232,740,540. These four examples share one outcome.

The program computes the result before reading each expected file. It groups consecutive copies of an unchanged home itinerary, then forecasts each opening and cut on the relevant trips. It checks the trip events and the closing digit-board hash against the expected result, then replays with an independent writing stepper. That stepper checks the first opening of each such trip, the final board and the actual arrival and digit. The larger report checks the intervening changes against archived physical trips. The method processes the intervening dynamics. Neither the number of trips nor a future board is supplied as an answer to the forecast.

## The new western example

For the much shorter example from 32–33 trillion run `python3 -B west33.py`. This uses one starting board from `west33.json`, Python and the included `links32.py`. It writes exactly 2,420 moves. One 108-move trip joins the centre and western heading to home. Two trips of lengths 1,100 and 1,212 then give centre-to-west passages of exactly 301 moves each. They diverge after offset 7 and disagree at 200 poses in total. At offset 301 the first read changes 4 to 5. On the next passage the changed turn leads to layer 10 at offset 303. The western and centre links break 11 moves apart.
