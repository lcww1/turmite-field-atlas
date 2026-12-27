# How four moves select a long route

Liam Welsh (lcww1) · RLLLLRRRRR · Natural examples from the exploratory panel

Run `python3 -I replay.py`. The input holds three home times (little-endian unsigned 64-bit) and their starting fields (20,064 one-byte colours each, x = −55…76 fastest, y = −76…75). Times are departures. The outer ledger includes every read at radius ≥27 on each following trip. Incoming directions 0…3 mean north, east, south, west.

A four-move trip follows a square. Number its departures 0, 1, 2, 3 from home. The reflected pairs 0 and 3, and 1 and 2, have identical digits. Reading 0 or 4 changes the turn available to the *next* visitor. At such a cell the two legal incoming headings exchange their old exits. The four visited cells are distinct, so none of these exchanges diverts the current trip.

Suppose just two cells switch, at i < j. Freeze the original field and look at the opposite incoming heading at each of them. If the two opposite headings are on **one circuit**, following the old exit of the first takes us to the second. Home now takes exactly this segment before resuming the square immediately after j. The other segment is lost. If the opposite headings are on **different circuits**, each returns to its own heading. Home now takes both complete circuits in square order. Segment lengths exclude the starting pose and include the ending pose. The replay also handles all four switches by following this same permutation.

| Starting clock | Digits | Old segments | After four moves |
| ---: | --- | --- | --- |
| 50,002,627,146,060 | 2442 | 545 + 3 | Keep 545. Next trip lasts 548 moves. |
| 50,010,938,734,620 | 4334 | 539 + 57 | Keep 539. Next trip lasts 540 moves. |
| 50,060,611,746,936 | 0990 | 352 and 352 | Keep both. Next trip lasts 708 moves. |

The code computes the route before writing, checks membership at every switch, then compares the exact following trip with the physical outer trace. These examples were selected after observation. They explain delivery given the home field, without predicting when that field is reached.
