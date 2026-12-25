# Two RLLLLRRRRR experiments

Liam Welsh (lcww1) · 25 December 2026 · with thanks to Tim McNamara for the slow-grower census in [turmite-autoresearch](https://github.com/timClicks/turmite-autoresearch).

Unzip to a fresh directory. Run these files with Python 3.10 or later, using only its standard library. No network access, compiler or large input is required.

```sh
python3 check.py
python3 squares.py
python3 layouts.py
python3 all_digits.py
```

* **check.py** verifies the centre episode and both earlier 301-move passages. It checks a replay from the first passage alone and 5,328 single-cell edits.
* **squares.py** replays the final failed connection, five quiet trips, the surviving connection and the actual read of 5 at 33,351,939,860,164. It checks all 16 subsets of switches on each square. Columns are trip type, chronological switch bits, home orbit length and offset of the centre pose.
* **layouts.py** distinguishes what can be inferred from observing the switches in order and testing them individually on copies. Its abstract circuits need not be physically reachable.
* **all_digits.py** partitions all one million assignments to six sites on each historical background by the turns taken. It counts how many take the same time by another route.

Clocks count completed moves just before the reported read. North is positive y. Headings N, E, S and W are 0, 1, 2 and 3. The digit arrays cover x = −55…76 and y = −76…75 in row-major order from the south. Home is (0, 0, N). The centre is (44, 0, S) and west is (−45, 46, W).

The centre boards are from the physical 33–34 trillion replay. Their associated calls came from a separate forecast started at 33 trillion. This small example verifies the local dynamics given the boards. For evidence of the lead time, the original full starting state and the complete physical comparisons use the full report. The [earlier 301-move passages](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/opening-33t/) are retrospective. Edited copies and head resets are controls.
