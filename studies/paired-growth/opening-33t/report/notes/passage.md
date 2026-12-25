# A joint crossing and a separate return

At 32,674,094,445,688 the centre and western heading connected together. The two links in that trip lasted 25 and 5 moves. The circuit enlarged from 804 to 844 poses. It came in from radius 42 to radius 38, matching the initial radial change before the previous centre success. There the centre circuit had only 20 poses before the trip and 100 after. The two links had lasted 66 and 7 moves. The equal radii concealed quite different boards.

## The first success

Counting once for the shared circuit, seven failed trips made 17 joins before the next link survived. The sequence of closing radii was **38, 24, 23, 17, 17, 16, 14**. A radius-one warning would never have fired. On move 32,738,252,713,701 the read of 0 at (15, 2, E) joined both targets. The next home was 59 moves later.

| Observation | First passage | Second passage |
|---|---:|---:|
| Starting home | 32,738,252,713,760 | 32,738,252,714,860 |
| Arrival at (44, 0, S) | 32,738,252,713,912 | 32,738,252,715,064 |
| Centre digit | 1 | 2 |
| Arrival at (−45, 46, W) | 32,738,252,714,213 | 32,738,252,715,365 |
| Western digit | 4 | 5 |
| Turn | left | right |
| Next site | (−45, 45) | (−45, 47) |
| Two moves later | (−44, 45) | (−46, 47) |

In each trip the walker first left the initial interior at (43, 0, E), three moves before the centre. Both centre-to-west passages took 301 moves. Aligning by the centre read gives three stretches with different poses, at offsets 8–18, 107–270 and 274–298 inclusive. The 200 differences are out of 302 positions with headings, including the endpoints. From the same incoming pose, the turn differed at offsets 7, 106, 273 and 301. These were four changes from digit 4 to 5. The first three detours rejoined at equal offsets. We have no general equal-length theorem.

The first western read prepared the second right turn. Two moves after it the walker reached layer 10 at 32,738,252,715,367. The western heading lost its connection at 32,738,252,715,866, at the write on (45, −1, N). The centre remained connected for another 11 moves before the write on (39, −4, W). They closed on distinct circuits of 828 and 52 poses respectively.

## A test before the observation

At 32.74 trillion the walker was home. The centre circuit was detached and invariant under reflection of the directed edges. After the split, the six-digit calculation tested that circuit alone. It could stop on the first upper switch because every lower departure in the same complete trip has an earlier mirrored upper departure with the same turn. The first changed turn at a protected site is the opening. The starting digits came from one checkpoint. No later board was used for the calculation.

The [test specification](../reference/advance33.txt) and code hashes were recorded before the starting checkpoint. The [call](../data/call-3280.json) was written at 16:41:30 UTC. A [separate read of the Ryzen ledger](../data/after-call.csv) one second later still ended at 32.79 trillion. The 32.80 trillion checkpoint reached the [local mirror](../data/call-checkpoints.txt) at 16:41:54. These local records compare observation times. They do not measure exactly when the CPU executed an individual move.

The switch occurred on trip **4,261,189,504** at **32,798,171,176,101**, at (39, 0, E) reading 0. The observed write at (33, −3, N), reading 4, cut it 21 moves later. Only the first switch was called in advance. The timing is exact under the reflection and finite-region conditions. The speed advantage in this one comparison need not persist on other hardware or boards.

The closing radius was 33. A later calculation from that closing board reproduced the next 30 joins and 29 cuts through the surviving link. The walker read 3 and 4 at the centre on 32,802,384,928,972 and 32,802,384,929,360 respectively. The western heading stayed separate through those visits.

[Aligned passages](../data/passages33.csv) · [Three-trip replay](../examples/west33.py) · [Observed openings and cuts](../data/changes33.csv) · [Timing calculation](../code/ahead33.py)
