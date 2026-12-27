# Two natural eastern openings
Liam Welsh (lcww1) · RLLLLRRRRR · 27 December 2026

Run `python3 -I east50.py` from the extracted directory. Python 3.10 or newer is sufficient. The board files store the 20,064 row-major digits at two home returns. Coordinates range from x = −55 to 76 and y = −76 to 75 with y increasing north. Home is (0,0,N). Headings N, E, S, W have codes 0, 1, 2, 3. A departure at t changes the board at t + 1.

| Site | Read 9 | Read 0 and open | First cutting departure | Duration | Eastern loop |
|---|---:|---:|---|---:|---|
| (42,6,S) | 47,312,327,742,356 | 47,312,327,742,784 | (40,5,W) reads 4 | 3 | 48 → 56 |
| (42,5,E) | 47,366,127,684,579 | 47,366,127,684,927 | (41,4,W) reads 4 | 10 | 56 → 60 |

Each 9 was on the immediately preceding home trip. The 0 read keeps the current right turn and leaves a 1, which changes the frozen route. The target (48,7,E) and gate (46,5,E) join home together. The frozen distances to them are 315 and 307 in the first case, 247 and 239 in the second. The ant proceeds along the remaining part of its current trip, away from that prefix. Neither target is physically visited on either pair of trips. Each cut removes the entire initially joined segment.

The script checks all 704 outer departures in both pairs against the original physical ledger. It verifies the complete block forecast files against their SHA-256 entries in receipts.txt. The run controller recorded each receipt before advancing that block. These are local run records and provide no external timestamp attestation. For both openings the first-loss profile covers all poses. The individual branch forecast targets the pose one quarter into the fresh segment. We identified these two eastern examples for the pack after the blocks ran.

The 47 trillion study and the prior candidate table are in [the field atlas](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/connection-duration-47t/). Tim McNamara's [slow-grower census](https://github.com/timClicks/turmite-autoresearch) motivated this investigation.
