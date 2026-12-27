# Reaching the eastern loop

Liam Welsh (lcww1) · RLLLLRRRRR · 45–46 trillion moves

Run the four short tests from this directory with Python 3.10 or later. They use only the standard library and span44.py. The optional longer replay needs a C++20 compiler. The proof is a separate Lean 4.35.0 file.

```sh
python3 eastern46.py
python3 home46.py
python3 pair46.py
python3 contact46.py
python3 contact46.py --full
lean -DwarningAsError=true Contact46.lean
```

## Why the route to (48,7,E) finally lasted

A pose is a cell with an incoming heading. Freeze the colours and follow turns from home at (0,0,N). A pose on that circuit is connected. The physical walk also writes after reading, so an opening can disappear before the ant arrives.

The 23 records in eastern46.gz contain a home clock, trip ordinal from 45 trillion and the digits at home. Each record uses little-endian <QQ20064s. The script replays every write on each selected trip. The full report checks coverage between these records against physical checkpoint counters and independent scans. The compact sample alone does not establish that there were no other events in the gaps.

1. At 45,218,309,932,811 the ant read 0 at (44,3,E), connecting the 32-pose eastern loop. It detached 34 moves later, now with 140 poses.
2. Across the first 20 affected trips, 34 openings closed again. Every closing board retained the original 32 poses on a detached loop. Its nearest point moved from radius 44 to 0. At the twentieth close it contained 380 poses, including (0,0,S).
3. At 45,223,093,019,140 the read of 0 at (0,0,N) joined that loop. The four departures on the trip read 0, 8, 8, 0. The next trip actually reached (48,7,E) after 143 moves, at 45,223,093,019,287. It read 1 there. The following trip read 3 there at 45,223,093,019,655.

### Why the first opening happened

The control in pair46.py uses the 912 moves from 45,218,309,932,144 to the end of the first affected trip. It recovers the starting field by undoing 436 moves from the first stored board and checks it against an independent physical capture. The 103 rows in pair46.csv are the open cases from reference/inverse38.csv in the full report. Each x/y/d adds d modulo ten at (x,y) and (x,−1−y). We apply these fixed differences to the local board. These are edited copies, with no assumption of a natural history.

Every edit changes both (45,1) and (45,−2) from 1 to 9. The first changed turn occurs at (45,1,S) at 45,218,309,932,358. None connects the eastern target in this window. Restoring just those two digits recovers every physical move and both changes of membership for all 103 cases. The common edit means these are closely related controls.

Either change alone also defeats the opening here. Each produces an extra westbound read of 4 at (44,1). The next eastbound visit reads 5 instead of 4 and misses the direct route to (44,3,E). Resetting just (44,1) to 4 at the next home in each of those three edited trials restores the direct opening 231 moves into that trip.

| Digits at the reflected pair | Moves to first home | Connection length after resetting (44,1) to 4 |
|---|---:|---:|
| 1, 1 (actual) | 436 | 34 |
| 1, 9 | 448 | 58 |
| 9, 1 | 448 | 74 |
| 9, 9 | 436 | 70 |

The new entry can match exactly while the duration changes. This repair is sufficient in these trials. Changing 4 to 5 alone on the natural home board only delays the connection by 12 moves. In the two asymmetric trials, restoring (45,0) instead also allows a later connection. We checked every one-cell restoration among the differences from the natural next-home field. The asymmetric and single-site tests can break reflection symmetry. They use the direct writing walk.

### Reconstructing the last 159 moves

The home46.py calculation uses only the closing board at 45,223,093,019,128. The four right turns around the home square have digits 7, 5, 5, 7. Three laps leave 0, 8, 8, 0. The first write on the fourth lap joins the 380 poses to the four home poses. The fourth write splits off 36.

Number the 380 poses from zero at (0,0,S). The target has index 143. The opposite heading at the fourth corner, (0,−1,E), has index 347. The new route is (0,0,N) followed by poses 1 through 347. The split therefore leaves the target on the route. Adding 16 moves and then 143 gives the first eastbound read. The subsequent physical replay checks every move against the computed route and compares the next three stored boards. This is an explanation recovered after the event. The independent forecast used the much earlier 45-trillion state.

The cell also had westbound reads, each four moves after an eastbound read. The sequence at the cell over the two trips was 1 east, 2 west, 3 east, 4 west.

The left column of eastern46.py reports each trip’s start clock. Radius is the minimum of max(|x|, y, −1−y) over the loop. A departure at clock t changes the field at t+1. Heading codes N, E, S and W are 0, 1, 2 and 3.

## What the loop remembers

A separate 24-pose loop detached and persisted at the home clock 45,053,984,503,368. Its first subsequent switching read was 0 at (36,9,W), 11,643,582,407 moves later. Only four departures touched the loop before or at this event. Their clocks and digits are in contact46.csv.

| Starting digits at the loop sites | Wait for first switching read |
|---|---:|
| Actual board | 11,643,582,407 |
| Each one visit closer to switching, leaving ready sites alone | 10,218,387,703 |
| All ready to switch | 8,311,230,953 |

All three starts prescribe the same turns. These edits are controlled tests. The two shorter waits describe edited copies of the field.

The quick test checks the initial field, four visits, winning trip and edited clock calculations. The optional C++ test walks every intervening move on the natural field, the two edited fields and a field with writes suppressed only on the loop. It also compares the full natural digit field and heading at the winning trip’s start. This involves tens of billions of moves. The two boards in contact46.gz have format <Q20064sQ20064s. Each digit field is row-major, x from −55 to 76 and y from −76 to 75.

Contact46.lean proves the conditional coupling. As long as every marked cell remains below its own visit quota, suppressing writes there leaves the departure sites and final pose unchanged. The first departure to use up a quota still takes the same turn, then changes the turn for a later visit. The theorem supplies no waiting-time forecast without an itinerary.

The [previous study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/loop-access-45t/) explains the comparison with frozen route cost. Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch).
