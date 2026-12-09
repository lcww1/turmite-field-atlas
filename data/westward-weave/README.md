# The westward weave

[Start with the illustrated guide to the 300T run](https://lcww1.github.io/turmite-field-atlas/studies/300t/).

Group 78 of the recorded `LRLLRRLLLLLLRL` walk discovered two rows in separate eastward passes. Group 83 crossed a 248-column stretch of both rows in exactly 496 consecutive departures. All coordinates are in the original lattice, with north increasing y.

| Excerpt | First physical clock | Last physical clock | What happens |
| --- | ---: | ---: | --- |
| Group 78 | 216,331,296,236,962 | 216,331,296,238,556 | The ant adds 260 cells to y = −501 on its first pass, returns west, then adds 259 cells to y = −502 on its second pass. Another lower-row cell at (−91, −502) is first reached during the turn between passes. |
| Group 83 | 257,631,810,394,913 | 257,631,810,395,409 | The head starts at (−99, −502) facing west and weaves across the two rows. It finishes at (−347, −502) facing west. |

The shared columns are x = −346 through −99 inclusive. Group 83 enters the lower row on a 5, reads 6 twice on the upper row, and reads 5 on the lower row. The four departures move the head north, west, south and west. Repeating that sequence 124 times accounts for the entire crossing.

- [poses.csv](poses.csv) records all head poses in the two excerpts. A row at clock *t* gives the position after *t* physical moves and the outgoing operation for the move to *t* + 1. A first arrival lights at clock *t*. The last row of each excerpt has no outgoing operation.
- [shared-cells.csv](shared-cells.csv) pairs each first arrival in group 78 with the group 83 departure at exactly the same physical coordinate. Rows are ordered by group 83 departure, with ranks 1–496.

The source records were the 300T run’s pre- and post-burst fields, physical head paths and first-arrival ledgers for groups 78 and 83. Replaying the recorded moves from the pre-burst fields matched the original headings, first arrivals and full post-burst fields. All 496 later reads were also compared with the independent edge-formation approach ledger. The gap between excerpts is 41,300,514,156,357 physical moves.

Run `python3 tools/verify_westward_weave.py` in the atlas checkout to check the published move table and paired-cell ledger. [Open the player](https://lcww1.github.io/turmite-field-atlas/motion/Westward-Weave-Player.html) · [Jump to group 83](https://lcww1.github.io/turmite-field-atlas/motion/Westward-Weave-Player.html#westward)
