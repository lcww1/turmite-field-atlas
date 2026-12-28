# Three squares and a delivery

Liam Welsh (lcww1) · RLLLLRRRRR · Target (11,34,E) · 55–60 trillion study

Run `python3 -I replay.py` with the Python standard library. The replay starts at home, (0,0,N), at 55,031,730,760,820. It makes 696 consecutive physical moves. Each four-move prediction is computed before applying that square's first write.

| Start offset | Square digits | Frozen outer segments in order | Next trip |
| ---: | :---: | :--- | ---: |
| 0 | 0660 | 3 then 681 | 4 moves |
| 4 | 1331 | Neither turn switches | 4 moves |
| 8 | 2442 | 681 then 3 | 684 moves |

The first square turns clockwise. The first write attaches the target at offset 517 on the frozen path. The fourth write drops it. After the neutral square the switching pair is on the other side of home. The third square turns anticlockwise and keeps the target at offset 173. Its next physical trip reads the target at 55,031,730,761,005.

The target circuit has length 684 before all three attempts. Its exact poses change. Equal lengths cannot distinguish the outcomes. This is a natural sequence, not an edit holding the rest of the board constant. The case was picked after seeing the results of a test fixed before the run.

home.gz is a 20,064-byte field of digits with x increasing fastest from −55 to 76 and y from −76 to 75. Headings 0…3 are N,E,S,W. outer.csv records the physical departures at radius ≥27, including clocks before the write. The Python example checks the trajectory. Square60.lean proves the underlying rule given its hypotheses, without certifying the entire prior history.
