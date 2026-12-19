# Independent LRL radius check

[lines.cpp](lines.cpp) checks the symbolic excursion tree on the half-plane x≥0. The ant starts at (0,0) heading east. Use the default side 0 to allow both extremes of the entry interval. A previously unseen site can have any initial colour only when 0≤x<r, |y|≤r and the entire excursion so far has stayed within maximum distance r from it. The entry step was from (−1,0). Thus any initial nonzero write outside those constraints would itself yield the sought radius violation on its first read in an initially fresh half-plane. At a later visit, a previous excursion outside the radius permits only colour zero. Branches with no such choice stop. Otherwise terminate on return to x<0. A duration guard aborts the computation if reached.

A full choice branches by the turn taken. An L from an unknown site writes either 0 or 1, and an R writes 2. A later read of the set {0,1} determines the previous option by its own turn or by the distance constraint. No unqueried assignment is needed.

The distance check uses four integer clocks per query. A site (x,y) with previous departure s has seen an intermediate distance greater than r exactly when some line x±(r+1) or y±(r+1) was visited after s and before the present read. A path reaching farther away has to pass that line before returning, by unit steps. For unseen sites use the beginning of the excursion. The implementation records the most recent departure on each line, saving and restoring these clocks across branches.

For parallel evaluation the first b binary choices are indexed by low-to-high bits of a job number. Every prefix with fewer than b choices is charged only to its extension by all zero bits, including any leaf reached early. Beyond that depth each job has a disjoint subtree. The check requires forks+1=returns+stops.

The [receipt](lines.csv) contains, in order, r, side, forks, returns, forced stops, greatest reached depth including stopping positions and latest queried departure clock relative to entry. The r=5 result implies that reaching depth 14 in an initially blank half-plane requires a preceding nonzero read there of excursion radius at least 6. The tree has no Lean kernel check.

The archived results used the M5 Pro, Apple clang 21.0.0 (clang-2100.5.3.3) on arm64-apple-darwin27.2.0. Recompute in a temporary directory with Python 3 and a 64-bit C++17 compiler via `python3 -B check_lines.py --full`. Omit the flag for r=1 through 4. The underlying commands for r=5 were

```sh
c++ -std=c++17 -O3 -Wall -Wextra -pthread lines.cpp -o lines
nice -n 12 ./lines 5 5 12
```

[Boundary reflection counts](BOUNDARY.md) give separate analytic restrictions on repeated returns to the entry column.
