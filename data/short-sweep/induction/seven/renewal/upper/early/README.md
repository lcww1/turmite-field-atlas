# How much work precedes a last entrance?

Let tᵢ denote the last eastward entrance into column i. Let Wⱼ count all completed excursions across the cut into column j. Each one ends with a west step from j to j−1. Under a late cap of seven and positive eastward drift, for all sufficiently large i the following exits are already required **before tᵢ**.

| Cut into | Completed excursions | Terminal search calls | Last query | Maximum x relative to i |
|---|---:|---:|---:|---:|
| [i+1](one.csv) | ≥ 16 | 4,037,062,556 | 903 | 17 |
| [i+2](two.csv) | ≥ 9 | 1,804,110,724 | 936 | 16 |

Consequently the number of returns into i from i+1 **within gap i** is at most Wᵢ₊₁−16. In the two gaps starting at i, returns from i+2 into i+1 number at most Wᵢ₊₂−9. These bounds are simultaneous. They concern different cuts and cannot be summed as separate bills against the same cut. At the minimum P = 82D, each Wⱼ is exactly 20 by [the earlier work](../../slab/entries20/), leaving at most four and eleven respectively. Every productive gap must have at least one return from i+1 since otherwise the next entrance is the first one and no site to its east or in column i+1 was written in the gap.

## Proof of coverage

Restart sufficiently late that all returns in the half-planes considered are quiet and their initial paint is blank. Translate the entrance at tᵢ to (0,0), heading east from (−1,0). Fix k = 1 or 2. Treat columns 0 through k−1 as arbitrary paint. In x ≥ k use the [component library](../../slab/entries20/) with the cut shifted k steps east. Charge one unit per completed excursion into x ≥ k. Because tᵢ is in column zero, every earlier excursion into that half-plane has already exited. In particular the supporting components cost at most the number of earlier exits.

The library is built at its own origin. On first contact an earlier nonzero may be supplied by a previously completed group of excursions. Place the entire group with the chosen site at the query point. Require that it overlaps neither an assigned group nor a previously queried cell. Charge the group once. Zero remains a separate possibility. Merge all selected groups on exit, retaining every nonzero write still eligible for a quiet read. A dormant group can keep extra stale sites. An actual quiet trajectory will never query one of those while stale. Store the resulting normalized set at the least cost found, including the current excursion. This induction is valid because the component costs are positive and the inputs use fewer excursions. No external timing assumptions restrict the new entrances.

During the terminal test the displacement of the cut changes the allowable translations. All arrivals from the west have the same checkerboard parity. Thus a supplier is shifted vertically by an integer **congruent to k modulo two**. The [six-column result](../../../columns/) forces a first contact with old nonzero paint in column 5 or 6, at height between −7 and 7. Pre-place one supplier reaching at least 5 in every such alignment, allowing higher sites as well. Other groups are placed at first contact as above. In the free columns try every possible first colour. As everywhere, restrict a first nonzero contact to within seven of all preceding positions including (−1,0), and test every subsequent nonzero since the preceding departure. A west exit from column zero or a radius violation closes a branch. An actual infinite continuation would have only finitely many placements and would trigger a guard, which aborts the computation.

The terminal computations with budgets 15 and 8 closed every branch. The maximum clock and depth also precede the six-column deadlines. These results are external to Lean.

## Reproduction

Run from this directory with a C++17 compiler. The default uses small budgets. The full option runs both programs on both complete trees.

    python3 -B verify.py
    python3 -B verify.py --full

[early.cpp](early.cpp) restores a mutable tape, tracking last visits to coordinate lines. [rebuilt.cpp](rebuilt.cpp) restarts each branch at entry and scans intervening positions. The command arguments are budget and k. The latter program also accepts a zero-based partition number and count. Partitioning assigns each pre-placed terminal group by its index modulo the count. Compare the common library in each partition, sum the terminal counters and take maxima of the three final fields. The two implementations use different key representations and compare full sets.

The headerless rows record phase, group cost, calls, exits, stops, reserved zero, sets, placements, greatest query clock, maximum x and greatest absolute y. The s phase stores new sets at their minimum cost. The t phase tests terminal choices grouped by the cost of the initial supplier, using the entire budget for its group and subsequent attachments together. Sets and placements count eligible groups and shifts in this phase. The two small control tables reproduce the same libraries through their respective budgets.
