# Who wrote the westward weave?

[Start with the illustrated guide to the 300T run](https://lcww1.github.io/turmite-field-atlas/studies/300t/).

The replay covers the 496 southern-edge cells at x = −346 … −99 and y = −502 (lower) or −501 (upper) in the recorded 300T walk with rule `LRLLRRLLLLLLRL`. It starts at move 216,331,296,238,556, the last first arrival of group 78’s second eastward pass. At this clock every lower cell held 1 and every upper cell held 2. It ends immediately before the first westward read in group 83, at 257,631,810,394,913.

| Burst | Writes on these rows in the excerpt | Lower at end | Upper at end |
| --- | ---: | ---: | ---: |
| 78 (remainder) | 496 | 2 | 3 |
| 79 | 496 | 4 | 3 |
| 80 | 0 | 4 | 3 |
| 81 | 496 | 5 | 4 |
| 82 | 496 | 5 | 6 |

Each cell receives four writes in this interval. The clock in [writes.csv](writes.csv) is the physical departure. A symbol changes during that move, so the replay shows its new value at departure + 1. [bursts.csv](bursts.csv) gives burst boundaries, the end of each quiet interval and the uniform values at the burst endpoint. The last write on the strip was the 5 → 6 departure at (−346, −501) at 238,957,260,484,675. Its completion preceded the westward approach by 18,674,549,910,237 moves.

The source comparison used the full pre- and post-burst tapes, first arrivals and physical paths for groups 78–83, together with the independently recorded per-cell edge writes and the native quiet-interval departure totals. The five intervening quiet intervals recorded zero strip writes. Group 83’s path before its first westward read also left the strip untouched.

Run `python3 tools/verify_weave_writes.py` to check the two public tables against one another and against the archived group-83 read at each coordinate. [Open the fixed-grid player](https://lcww1.github.io/turmite-field-atlas/motion/Writing-the-Weave-Player.html) · [Continue into group 83](https://lcww1.github.io/turmite-field-atlas/motion/Westward-Weave-Player.html#westward)
