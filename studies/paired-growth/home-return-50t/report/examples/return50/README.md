# Why this connection reached home

Liam Welsh (lcww1) · RLLLLRRRRR · 27 December 2026

Run `python3 -I return50.py` with Python 3.10+ in the extracted directory. The script needs no additional packages. It reverses 296 moves from a physical gate image before move 47,882,000,248,228 and compares the full starting digit board with a digest from an independent forward replay. It then executes all four cases below. The natural replay also checks the 258 outer departures from the original physical ledger.

Home means (0,0,N). Directions N, E, S, W are 0, 1, 2, 3. The board has x = −55…76 and y = −76…75 in row-major order. A clock labels a departure. Its effect appears on the following board.

## The observation

The trip starts at 47,882,000,247,932. The ant comes home 28 moves later without leaving the interior. At departure offset 5, digit 0 at (3,2,E) connects a 740-pose circuit to the then 36-pose home circuit. Freeze the turns immediately after this write. Walking without further writes from home would take 275 departures to reach the eastern target (48,7,E). The actual ant is already beyond this target on the joined circuit.

There are 22 physical departures left before home. Only one of them shares a cell with the strict 275-departure prefix. At offset 7 the ant reads 2 at (2,1,W). It leaves 3, keeping the same turn. The remaining writes cannot affect that prefix. At home the whole circuit has changed length from 776 to 684, but the prefix is unchanged. On the next trip the ant reaches (46,5,E) after 267 moves and reads 5 at (48,7,E) after 275 moves, clock **47,882,000,248,235**. The very next departure at (48,6,S) reads 4 and detaches the target. Its circuit has four poses at the next home return.

## Two cells, four outcomes

Replace the starting digits at (2,1) and its reflection (2,−2) independently. All four copies make identical turns and visit identical poses for the 28 moves of the first trip. Only the first row occurred naturally. The mixed copies break reflection symmetry. The last copy preserves that symmetry. We do not infer blank-start reachability for any edit.

| North | South | Route changes by departure offset | Next trip | Target read from next home |
|---:|---:|---|---:|---:|
| 1 | 1 | Join at 5 | 684 | 275 |
| 1 | 3 | Join at 5 | 776 | 275 |
| 3 | 1 | Join at 5, cut at 7, rejoin at 22 | 776 | 367 |
| 3 | 3 | As above, cut again at 24 | 28 | Absent |

Each 3 allows a second read of 4 instead of 2. Both 2 and 4 turn left now. Their writes differ, leaving 3 versus 5. This explains why the present path does not reveal the next one. In trace.csv zero distance means disconnected.

The predictive scope matters. The preregistered upper outer band starts at radius 35. This inner opening was found by the independent five-pose scan. The reconstruction and control table are retrospective. They demonstrate a mechanism and do not predict when it will recur. The companion Natural50.lean proves the conditional prefix result.

Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch).
