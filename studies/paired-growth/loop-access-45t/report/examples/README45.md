# The cost of reaching a growing loop

Liam Welsh (lcww1) · RLLLLRRRRR · 44–45 trillion moves

From this directory run `python3 price45.py` with Python 3.10 or later. It uses only the standard library and the local files span44.py, price45.csv and price45.gz. The gzip file contains one record per example. Each record has two little-endian uint64 clocks (home, opening) and the 20,064 row-major digits at home, x from −55 to 76 and y from −76 to 75. Start at (0,0,N). Heading codes are N=0, E=1, S=2 and W=3. The opening clock precedes the write.

For each example, replay up to the opening, predict the new loop from that board, then run the actual writes through the next home. Confirm that all the original poses detach together two moves after opening, with the predicted size and cyclic order. Copy the closing board and restore only the opening and cutting sites to their pre-opening digits. Check both original and enlarged circuits. Then compute two shortest paths to any original pose on each board.

| Opening | Size | Alternative turns | Visit cost | Via the cut | Avoiding the paid edge |
|---:|---:|---:|---:|---:|---:|
| 44,012,558,924,757 | 4 → 12 | 2 → 2 | 5 → 6 | 4 + 6 | 6 |
| 44,074,343,052,479 | 4 → 8 | 5 → 5 | 13 → 12 | 12 + 6 | 12 |
| 44,131,880,505,936 | 8 → 12 | 4 → 4 | 9 → 14 | 8 + 6 | 16 |
| 44,168,657,440,537 | 12 → 16 | 1 → 1 | 1 → 6 | 0 + 6 | 6 |
| 44,187,062,338,346 | 28 → 36 | 2 → 1 | 3 → 2 | 6 + 6 | 2 |
| 44,195,204,000,125 | 20 → 28 | 10 → 10 | 31 → 34 | 30 + 6 | 34 |

The size column shows the original and enlarged circuits. Each cost column compares the restored copy to the actual closing board. Taking a turn other than the prescribed one costs one in the first metric. In the second it costs as many visits as it would take the digit to change turn. Entries are priced independently. The last two columns split the actual visit cost by use of one paid edge at the cut. The smaller value wins.

These are selected examples from one walk. The visit price is a frozen route cost. It gives no clock for a natural return. The full report includes the forecast registrations, all exclusions, the independent physical ledger, the code to reverse later checkpoints, and the common-window comparisons.

## How the walk reached column 45

Run `python3 column45.py`. It reads two home boards (clock then digits) from column45.gz and five intervening departures from column45.csv. The first trip grows the loop containing (45,8,E) from 8 to 28 to 36 poses. The second trip opens it by reading 0 at (39,8,E), following the two intervening reads of 8 and 9 there. It loses the entire loop after twelve moves, then restores all 36 poses as part of a 60-pose circuit two moves later. The following trip reads 5 at (45,8,E) at 44,841,265,012,401. The full report checks the five intervening reads against the complete outer ledger. The compact example verifies the supplied records and both endpoint states on the 25 relevant sites.

The separate compact archive includes two optional Lean 4.35.0 files. From the extracted folder use the following commands.

```sh
lean -DwarningAsError=true -o Barrier45.olean Barrier45.lean
LEAN_PATH=. lean -DwarningAsError=true Price45.lean
```

Barrier45 proves the cost bound for qualifying pairs of graphs. Price45 proves the entrance formula. The programme checks the particular trajectories separately.

Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch) that motivated this work. The [previous study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/loop-growth-44t/) explains how the growth rule was found.
