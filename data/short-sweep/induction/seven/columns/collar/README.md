# A two-column test for the preceding excursion

Consider LRL with a finite initial colouring and an eventual upper bound of seven on nonzero first-return radii. Suppose the path tends east. Write tⱼ for the arrival time of the last eastward crossing into x ≥ j. All statements concern sufficiently distant cuts. Turn the coordinates by quarter turns for the other directions.

Translate the entrance to (0,0), reached from (−1,0). Let c(x,y) be the colour just before the read at this entrance. An **old** site has a nonzero first read on or after entry. Use the following test on five sites.

    c(0,−1) = 2,   c(0,0) = 1,   c(0,1) = 1,
    c(1,−1) ≠ 2,   c(1,0) ≠ 2.

Whenever these conditions hold, the preceding gap tⱼ − tⱼ₋₁ is **2, 6, 10, 14 or 18**. No site in column 6 can be old. The five-column search then forces an old read in column 5, at **exactly radius seven**, by entry-relative clock 993 and before first reaching column 18. The test cannot hold at two consecutive last entrances.

The local implication uses the actual tape. In particular, c(0,1) need not be read in the future. It cannot be filled in arbitrarily on a trimmed tape. For powers of LRL all colours in this test are reduced modulo three.

## Why the gap is forced

The right face of the entry has lower-left corner (−1,−1). The four occupancy bits at that face sum to one modulo two. This follows from conservation of corner parity plus the marker of the attached right face. The initial head and paint were strictly behind these columns. The two sites on column zero of this face are both occupied, so exactly one of (−1,−1) and (−1,0) is occupied. There are 12 choices for the triple of colours in column −1 on rows −1 through 1.

Undo a step by moving opposite the current heading, decrementing the colour at that site modulo three and undoing the turn specified by the restored colour. [prefix.py](prefix.py) uses the 12 triples and all four choices at the two tested sites of column 1. These eight cells suffice to undo the walk back to the first reverse step that would enter column −2. The checker also runs each path forward and restores the complete panel and entrance pose.

| Preceding gap | 2 | 6 | 10 | 14 | 18 |
|---|---:|---:|---:|---:|---:|
| Cases | 24 | 12 | 4 | 4 | 4 |

Since the future stays in x ≥ 0, the recovered entry from −2 into −1 is the last such crossing. Between these entries the head visited only columns −1 through 1. All old sites in columns 2 and beyond therefore had their preceding departures **before** tⱼ₋₁. The position one step before tⱼ₋₁ was on column −2. This rules out old sites at offsets six and above, and forces radius exactly seven for every old site at offset five. These old sites had actual earlier departures because they were initially blank.

The [mask search](../) requires some old site at offset five or six. Only five remains. The same read is an old read at offset six for tⱼ₋₁, so this five-site test must fail at tⱼ₋₁. The six-column minimum also implies that each of columns zero through five is represented.

## A more general check

[check.py](check.py) enumerates all six-cell panels on columns 0 and 1, with rows −1, 0 and 1. For a proposed old read at (d,y), where d is five or six, use two necessary conditions.

* Follow the physical walk until leaving the panel. Exiting west is impossible at a last entrance. Every row reached, including the first outside position, must be within seven of y.
* Extend the panel left by k = 7 − d columns using all colour assignments consistent with right-face parity on complete faces. Undo steps starting at (−1,0), moving west on the reversed incoming edge. A reversed read of post-colour 2 turns left, the other two turn right, and each decrements the colour. Before reaching the earlier departure in column d the head cannot move farther west than −k. Check this and the same row condition through the first exit from the extended panel. The earlier departure is outside the panel.

All walks must leave their local panels before the guard or the check aborts. There are 369 parity-compatible panels and 135 that survive the forward check. Of these, six exclude every possible row at offset six. Those are precisely the five-site test above, with the sixth site subject to parity. At offset five this local reverse test removes no further rows. Surviving a panel test gives no assurance of a complete history.

In [patches.csv](patches.csv) each three-digit string lists one column from row −1 to row 1. Row masks use bit y+7 for row y. The forward mask checks only the walk after entry. The other two include the predecessor check for the stated offset.

Run both checks with Python 3.

    python3 -B prefix.py
    python3 -B check.py
