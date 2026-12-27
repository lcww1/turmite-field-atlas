# Circuit exchanges and routes to column 48

Liam Welsh (lcww1) · RLLLLRRRRR · 26 December 2026

Python 3.10 or later. Keep the scripts beside the compressed data and run from this directory.

```sh
python3 seam41.py
python3 prepare41.py
python3 barrier41.py
python3 approach41.py --wide
```

**seam41.py** starts at (2,0,S) after 40 trillion moves. It walks the digit board without symmetry shortcuts. Seven early examples and all three preserving cases of length 52 or above from long41.gz include preserving and changing the original lengths. The columns are the pre-read home clock, original home and other lengths, arc length, final home and other lengths, and the switch pair's x coordinate.

**prepare41.py** uses one earlier board from exchange40.gz and seven from prepare41.gz. It checks every pose in the original, intermediate and final circuits. The intermediate board evaluates the other switches first to explain the final permutation. It does not change the physical order of the reads. The last example uses 14 switches and an arc of 35 poses.

**barrier41.py** checks the closed boundary, traces both sides on the square grid and compares the parities for all eight examples. Every home path has the opposite parity to the interior of its measured arc.

**approach41.py** imposes entries on the west edge of a three-column strip and stops each passage as soon as the ant leaves the strip. The default tests even entry rows 8 through 18. The optional wider test covers even rows 0 through 18 before and after the two observed entries at row 6. It makes no claim that the real walk will supply the tested entries.

All clocks count moves completed before reading the current cell. North increases y. A right turn increases the heading number modulo four from N, E, S, W. A read advances the digit modulo ten after using its old value. Data consist of 132 by 152 digit boards, x increasing first from −55 to 76, then y from −76 to 75. See the Python readers for the little-endian record headers.

Thanks to Tim McNamara for the slow-grower census that prompted this investigation.
