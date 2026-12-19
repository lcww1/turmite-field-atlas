# Independent check by right-face regions

[Source](regions.cpp) · [Unsplit checks through radius five](small.txt) · [Radius-six sample](sample.txt)

This checker tests the radius of a read by comparing its site directly with **every intervening position**, stopping at the first excessive distance. For parity it looks for a disconnected region of right-hand faces with an odd number of occupied boundary edges. It uses neither coordinate line clocks nor a union-find structure.

The independent checks ran on the Ryzen 7 5700X with GCC 16.2 and were repeated with undefined-behaviour checks enabled. The sample includes every index divisible by 251 in 0 through 32767, plus 32767. It contains 132 jobs, 3,674,392,095 non-exit queries and 330,779,055 binary forks. It checks seven output fields for each selected job. The other radius-six jobs require the primary enumeration.

## Why right-hand faces give a check

Take a last entrance at (0,0) heading east after a move from (−1,0). Assume that the walk began west of this half-plane, with no initial paint in it. At the entrance, the half-plane may have been visited many times.

Attach the head to the unit face on the right of its incoming edge. This stays in one checkerboard class. At each site two such faces meet diagonally. Regard the site as the edge joining them. The incoming right face at the entrance has lower-left corner (−1,−1). Every face in this class has lower-left corner (X,Y) with X+Y even.

* A left turn changes the attached right face across the edge. In LRL it reads 0 or 2 and toggles whether the site has nonzero colour.
* A right turn retains the attached right face. It reads 1 and writes 2, leaving occupancy unchanged.

Consequently occupied edges have even degree at every face wholly inside x ≥ 0 at the instant of entrance. Indeed every transfer toggles the incident parity at exactly its two endpoints. Both the starting face and the current face are outside the constrained set. Initially no edge of a constrained face was occupied. This argument uses the root LRL colours. For a literal power project the colours modulo three first.

## Maintaining partial assignments

The constraints refer to the **initial colours at entrance**, before any writes in this excursion. When a site's occupancy becomes known, remove its edge from the graph of unknowns and toggle the endpoint demands if it was occupied. A connected component without a free face must have even total demand. This is also sufficient for the parity equations. Choose a spanning tree, assign the other unknown edges zero, then satisfy the demands from the leaves inward. The root condition follows by parity, or use a free face as root.

In the code free faces include X < 0 and the outer border of a finite grid in rotated coordinates u = (X+Y)/2, v = (X−Y)/2. Only assignments in 0 ≤ x < 60 and −60 ≤ y < 60 are imposed. Ignoring a farther assignment is a relaxation. Only the component of a newly assigned edge can split. The checker floods from each endpoint along unknown edges. A free face removes the parity requirement and a surviving path to the other endpoint proves that no split occurred. It first checks the two length-three detours and isolated single faces. If a newly isolated constrained face has even demand, the remaining piece still satisfies its former parity requirement.

At a first visit a right turn determines initial colour 1. A left turn can leave 1 or 0, so the checker defers the initial occupancy assignment. At the next visit, reading 1 implies initial 0, and reading 0 implies initial 2. A read following an excessive radius must be zero. For a first visit the tested itinerary includes (−1,0). On later visits the test begins immediately after the last departure. Thus both compulsory and deferred assignments are covered. All assignments are undone when backtracking.

## Reproduction

Use Python 3.10+ and a C++17 compiler. The default replays radii one through four. The second command also verifies radius five and the 132 radius-six jobs. Add `--ubsan` with a compiler supporting the undefined-behaviour sanitizer.

```sh
python3 -B verify.py
python3 -B verify.py --full --jobs 2
```

Use `--against` followed by one or more primary CSV paths to compare the sampled jobs. The expected primary columns are radius, split depth, job and the seven counters below.

The two text receipts have no header. The first field is the radius for the unsplit runs and the job index for the radius-six runs. The seven remaining fields are non-exit queries, forks, west exits, excessive-radius stops, parity rejections, maximum x and latest query clock. Job bits are used low-order first, 0 for right and 1 for left. Every job counts its own traversed prefix in queries and maxima. For the other counters a shared prefix belongs to the job with unused bits zero. The time guard aborts on overrun. This is a computational cross-check without a Lean certificate.
