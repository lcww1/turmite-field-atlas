# Two tries at the centre

Liam Welsh (lcww1) · RLLLLRRRRR · 25 December 2026

This example grew out of Tim McNamara’s [turmite-autoresearch](https://github.com/timClicks/turmite-autoresearch) slow-growth census. The observed fields and calculations here come from Liam’s independent walk. The two centre attempts begin more than fourteen trillion moves apart. You can reproduce the reversals in seconds.

Run from this directory with Python 3.11 or later. Only the standard library is used.

```sh
python3 repair35.py
python3 check.py
```

## Read the small replay

A pose is an incoming heading. North is 0, then east, south and west. Read the colour, turn, increment modulo 10 and move. The clock counts completed moves before this read. At home, (0,0,N), freeze the colours and follow the arrows. A target is connected when it is on that home circuit. The actual walk can cut that connection before it ever uses it.

In both centre cases all four writes on a unit square switch their turn. The target is absent, present, present and absent after the four writes. The unused neighbour on the other side of home determines how many squares can follow before another switch. The exterior routes decide whether the new link survives.

| Starting clock | Target | Other digit | Deciding square | Rejoin write | Physical read |
|---:|---|---:|---:|---:|---:|
| 19,169,271,985,036 | (44,0,S) | 3 | +8 | +9 | +184 |
| 23,613,960,091,876 | (48,10,N) | 3 | +8 | +9 | +296 |
| 23,613,960,091,876 | (−45,46,W) | 3 | +8 | +9 | +565 |
| 33,351,939,859,876 | (44,0,S) | 5 | +24 | +24 | +288 |

The prediction uses only the starting digits. The physical test advances independently through the deciding square and the following trip. The two middle rows use one field. The code additionally checks 60 combinations of exterior geometry and neighbour colour on constructed fields. These verify the frozen route at the next home. An arbitrary constructed field need not satisfy the contour invariant of the blank-start walk.

## What is included

* `repairs35.json` has three saved home fields. Decode each hex string to 20,064 bytes, row major with x = −55…76 and y = −76…75. Other cells have digit zero.
* `fields35.json` and `flanks35.json` list left-turn sites with y ≥ 0 on constructed fields. Reflect them in y = −½. Other sites turn right. The checker sets the square digits to implement each switch choice.
* `check.py` compares compressed routes with literal frozen walks on 44 fields under four switch choices. The first four layout digits are the destinations of the opposite headings in trip order. The fifth gives the outgoing arc containing the target, or 4 for a separate circuit.
* `blank35.py` starts at zero on a sparse lattice. It verifies all 312 allowed local signatures and reproduces `first35.csv`. These signatures omit the target. They do not establish that every constructed target placement is reachable from blank.
* `links32.py` supplies the weighted circuit operations.

These three examples test a mechanism. Their short replays do not establish the full provenance of the starting fields. The complete study keeps the historical inputs, validation tables and proof sources.

## New test from the 34–35 trillion interval

Run `python3 tile35.py` with `tile35.json` alongside it. This is a separate example involving two longer trips followed by the centre read. The fields have the same byte format as above. The shared tile is (45,1). Its reflection is (45,−2). Compare the recorded digit 9 with 7 on a copy. At the later encounter the two digits are 0 and 8. They both produce a right turn. Only the 0 changes the next turn to left.

The script tests the upper edit, lower edit and both together against the original. It prints each change as (offset, centre attached, western attached, centre and western together, centre length, western length). In all four runs every pose agrees in all three trips. In the last trip the western connection opens at offset 186 with the natural digits and 193 with only the upper edit. It closes at 199 in both. At the next home the natural circuits are separate, of lengths 12 and 844. On either single edit they are one 856-pose circuit. Editing just the lower site keeps the original western opening and prevents the centre cut at 193. Editing both sites removes the western connection altogether and leaves two circuits of lengths 28 and 828. The script checks these short segments directly. The full study also checks the departure counts across the long gap.
