# A lap in the mirror

This even LLRR lap starts at physical move 40,000,324,406,632 and returns to the origin facing north at 40,000,329,465,124. It is lap 325,876 in the retained continuation of a 40-trillion-move checkpoint. The clock of a read refers to the departure from that cell.

All 192 first reads had symbol 0. Each was an unread cell connected to the exterior in the frozen pre-lap mask. The first 96 lie north of the origin. For northern read of rank *i* at *(x, y)*, southern read *193 − i* is at *(x, −1 − y)*. This observation applies to the discovery order in this lap. The elapsed times of successive discoveries vary.

| File | Contents |
| --- | --- |
| [first-reads.csv](first-reads.csv) | Chronological first reads, reflected partner ranks, physical clocks, local offsets, positions, headings, symbols, turns and pre-lap classification. |
| [turns.bin](turns.bin) | Every recorded departure in chronological order, one bit per move, least significant bit first. A set bit turns right. An unset bit turns left. The high four padding bits of the last byte are zero. |
| [lap.json](lap.json) | Exact clocks, initial and terminal poses, and SHA-256 digests of the native record and the two public data files. |

Start at (0, 0) facing north. Apply each turn and then move one lattice cell in the new heading, with north increasing *y*. This reconstructs the head positions on all 5,058,492 departures plus the endpoint. At publication every position and heading was checked against the full native M2 trace. All flagged first-read records were compared with the independent event log. The pre-lap membership and read symbols in the CSV come from those original records.

Run `python3 tools/verify_mirrored_lap.py` in the atlas checkout to decode the public data, check every flagged pose and reflected partner, and confirm the terminal pose.

[Play the lap](https://lcww1.github.io/turmite-field-atlas/motion/LLRR-Mirrored-Discoveries-Player.html) · [Jump to read 96](https://lcww1.github.io/turmite-field-atlas/motion/LLRR-Mirrored-Discoveries-Player.html#read-96) · [Jump to read 97](https://lcww1.github.io/turmite-field-atlas/motion/LLRR-Mirrored-Discoveries-Player.html#read-97)
