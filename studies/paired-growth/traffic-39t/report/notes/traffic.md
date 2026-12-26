# The first time directional traffic settles the question

A prefix of the actual walk can rule out a proposed later count field without sharing its recent path. A directional transition is an incoming heading followed by a particular turn at a particular site. Every occurrence in the prefix consumes one unit from the total allowed by the later field. There is no requirement to know when the edited walk would have visited a site in its alternative suffix.

## Why the total is fixed

At home the visits balance. At every other visited site there are as many arrivals as departures. Closing the path at home gives the same equality there. Every visit uses one horizontal and one vertical edge. Thus the west and east traversal counts add to the number of visits, as do the north and south counts. Starting from zero at the exterior and subtracting successively determines these edge totals along each row and column.

Because the ant turns on every departure, the parity of x + y fixes the incoming axis. At even sites the possible inputs are north (A) and south (B), and at odd sites east (A) and west (B). Each edge total therefore has a direction. Let O be the outgoing direction for A turning right. If i is the input count for A, o the count for O and l the total number of left turns, the number of A-left transitions is (i + l − o)/2. The other three follow by subtraction. The four left turns per complete ten reads and digits 1 through 4 in the remainder give l. The independent example derives B-left from the opposite boundaries first.

## Three small witnesses

| Site | Motion | Uses | Number of edits excluded |
|---|---|---:|---:|
| (−42,−2) | north to east | 1 | 100 |
| (−37,0) | west to south | 2 | 4 |
| (47,−12) | west to south | 1 | 2 |

These totals at two trillion already hold immediately after the decisive read. The union excludes all 103 edits. The last column includes overlaps. Every edit leaves the **visit count at all three sites unchanged**. The shift in traffic comes from changes elsewhere on the same rows or columns.

Testing all 80,256 slots (20,064 cells and four transitions per cell) shows that no single lower bound at two trillion eliminates two of edits 1, 10 and 11. At earlier times, the cumulative counts can only be smaller. Three individual inequalities are therefore necessary and sufficient at the first complete exclusion and through two trillion. This lower bound counts comparisons, not checkpoints.

[Five patterns](../data/capacity39.csv) suffice to describe the relevant capacities. Let w be the west edge total at (−42,−2), s the south edge total at (−37,0) and e the west edge total at (47,−12). The three transition totals are (6 − w)/2, s/2 and (8 − e)/2 respectively. To accommodate the measured 1, 2, 1 they must have w ≤ 4, s ≥ 4 and e ≤ 6. No observed pattern in the edit set meets all three inequalities. [Prefix39.lean](../lean/Prefix39.lean) proves the exclusion and the conditional lower bound. [The independent checker](../examples/early39.py) verifies the disjoint supports of the three marked edits.

## Locating the exact move

The third witness occurs at 7,989,449 and the first at 460,487,117,516. These are pre-read clocks. The two west-to-south departures are at 1,232,797,593,109 and 1,232,797,594,213, just 1,104 moves apart. The first and third witnesses suffice for 102 edits at home 1,229,999,999,988. At that point every single transition still fits edit 10. At 1,232,797,593,700 the walk leaves home for the decisive trip. At offset 513, it reaches (−37,0) facing west. Reading digit 4, it turns south. Edit 10 allows this west-to-south turn just once. This is its second occurrence. The last surviving edit fails at **1,232,797,594,214 completed moves**.

[The short check](../examples/early39.py) verifies the earlier and later traffic, the disjoint lower-bound witnesses and the decisive trip. [The full replay](../code/cross39.py) starts at the earlier home, tests every transition against edit 10 and checks all counts and the pose at home 1,239,999,999,992. Its [native loop](../code/prefix39.cpp) uses the literal full walk. Neither procedure uses the old ordinal gate questions.

This result assumes the archived earlier homes are on the same blank-start trajectory. It does not turn the three observed counts into a general characterisation of reachable fields.
