# Last-entry enumeration for LRL

Start at (0,0) heading east immediately after a step from (−1,0). A candidate must remain in x ≥ 0 and avoid any nonzero read after the head has exceeded distance r from the read site since its last departure. For a first visit, test all positions since entry, including (−1,0).

## State and search

On the first query at a site, all three phases are possible only if the site is in 0 ≤ x < r, −r ≤ y ≤ r and the head has remained within r of the site since entry. Otherwise its colour must be zero. At a later query the options come from the most recent write, restricted to zero if the path has since moved too far. No remaining options means a forced stop. A step to x = −1 ends the branch.

Branch by **turn**, keeping the possible phases together. Under LRL, reading 0 or 2 turns left and writes 1 or 0. Reading 1 turns right and writes 2. When the later turn can distinguish the two possibilities left by an earlier L, the search explores both then. This represents all legal histories by induction on the number of moves. No equality of board hashes is used.

[reach.cpp](reach.cpp) uses phase masks, keeps an intersection of rectangles for unseen cells and scans the path backwards for earlier writes. It undoes each update on backtracking. [lines.cpp](../lines/lines.cpp) independently tracks the last visit to each coordinate level. Distance exceeds r precisely when the walk hits one of the levels x±(r+1) or y±(r+1) after departure. On a first query the line clocks start at entry, with the rectangle covering the preceding position. The implementations have separate time guards, 2,048 and 1,024. A guard failure provides no proof.

## Results

| r | Branch points | West exits | Forced stops | Max depth | Latest query |
|---:|---:|---:|---:|---:|---:|
| 1 | 4 | 4 | 1 | 2 | 17 |
| 2 | 61 | 30 | 32 | 5 | 43 |
| 3 | 3,948 | 1,991 | 1,958 | 7 | 128 |
| 4 | 2,204,819 | 1,005,218 | 1,199,602 | 9 | 222 |
| 5 | 8,104,645,420 | 3,238,495,146 | 4,866,150,275 | 13 | 536 |

The [4096 independent jobs](r5.csv) use the first 12 binary choices in order from the low bit, 0 for R and 1 for L. Every shorter prefix is counted only in the job with all its unused bits zero. The no-header columns are r, split depth, job index, branch points, west exits, forced stops, maximum depth, latest departure queried. The maxima include positions of forced stops and exclude positions after a west exit. The [line-clock receipts](../lines/lines.csv) agree when summed across jobs with the last two columns maximised.

For any real quiet segment starting with that step, the head cannot penetrate past depth 13 for r = 5. Reaching 14 would require a branch to survive all preceding queries. When the half-plane began blank, a violation there entails an actual nonzero first return with radius at least six. For arbitrary positions elsewhere see the [time-window argument](../ages/QUIET.md).

```sh
python3 -B verify.py
python3 -B verify.py --full --jobs 5
```

The quick path checks both programs through r = 4, tests partitioning and compares the stored r = 5 receipts. Full mode regenerates every job and runs the independent calculation. Allow several minutes or more. The second program uses five workers in the supplied runner.
