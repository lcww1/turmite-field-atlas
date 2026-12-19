# Fifteen active sites cannot sustain an LRL crossing

Under the eventual radius-seven cap, **every sufficiently distant last entrance needs at least sixteen distinct active sites**. Each site has nonzero colour at the entrance and is actually queried at or after it. This concerns all future uses. The number replaced in the next gap may be smaller.

Use the [same entry conditions and proof](../../../quota14/) as for the earlier fourteen-site allowance. The head arrives at (0,0) from (−1,0) with initial head and paint originally west of the cut. Earlier visits to the east side are allowed. On first contact with an unseen site, allow each of 0, 1, 2 consistent with radius seven and the entrance parity constraints. A first nonzero contact consumes one unit. Once fifteen units have been used, every further first contact must be zero under the hypothesis. Repeat reads are forced by the physical rule. Consequences of the bound are inherited by LRLLRL and other powers by projection modulo three.

Every branch exited west, violated the radius condition or contradicted parity. The greatest query clock was 936 relative to entrance and the greatest offset was 19. Thus remaining inside and quiet through the arrival following query 936 forces the sixteenth contact by then. Reaching offset 20 while inside and quiet also forces it before that arrival.

| Queries | Excess branches | Exits | Forbidden reads | Parity conflicts |
|---:|---:|---:|---:|---:|
| 809,627,721,128 | 71,873,799,316 | 6,511,270,441 | 1,908,966,127 | 63,453,562,749 |

The last three columns sum to the second plus one. Both [coordinate clocks](../../../quota14/qcolumns.cpp) and [outward crossings](../../../quota14/qepochs.cpp) matched every field of all [512 jobs](jobs.csv). The partition is unchanged. The M2 and Ryzen shared the first search with the M5, which also ran the second independently. This is an external finite calculation.

Use Python 3 and a C++17 compiler. The default checks the table and two partition controls. The second command recomputes one full job in both implementations. The third does all 512 jobs twice.

    python3 -B verify.py
    python3 -B verify.py --range 0 1
    python3 -B verify.py --full --jobs 4
