# Two-move openings and first losses

Liam Welsh (lcww1) · RLLLLRRRRR · 43 to 44 trillion physical moves · 26 December 2026

Use Python 3.10 or later with the standard library only. Keep the three scripts with their two compressed input files. From this directory run

```sh
python3 east44.py
python3 span44.py
```

The first script reproduces the two eastern episodes, checks the earlier bridge and all sixteen edits to the four turns. The second uses five example home boards to compare a scan of future turn changes with a writing replay. The input files contain records with a little-endian unsigned 64-bit home clock followed by 20,064 one-byte digits. Axis order is y from −76 through 75, then x from −55 through 76 in each row. Headings 0, 1, 2 and 3 mean north, east, south and west. Each trip starts at (0,0,N).

In the second half the test flagged 36 openings correctly. There were 0 false positives and 0 missed instances of this exact outcome. 19 other two-move losses had a different outcome.

Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch) that motivated this work.
