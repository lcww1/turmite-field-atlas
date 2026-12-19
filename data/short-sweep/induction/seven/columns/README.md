# The old sites must occupy six columns

For a hypothetical LRL escape with all sufficiently late nonzero return radii at most seven, consider any sufficiently distant last entrance into the half-plane ahead of the drift. Its previously painted sites must supply nonzero first reads on **at least six of seven possible columns**. More precisely the columns are oriented perpendicular to an axis of positive drift. After rotation that axis points east.

There must be **a return of radius exactly seven in every eleven consecutive last-entry intervals**. This forces at least ⌈D/11⌉ such reads in every sufficiently late period of a translating trajectory advancing D columns per period. These are necessary conditions. They leave the existence of a radius-seven escape open.

[Previous tests](../) · [Mask counts](masks.csv) · [Audit](verify.py) · [Cap-six exclusion](../../six/)

## Reuse deadlines

Take a cut with the starting head and all finite paint to its west. At any crossing from (−1,0) to (0,0), call the arrival clock zero. An old site is a site whose **first** read since this crossing is nonzero. Assume the head stays in x ≥ 0 for the part in question. At each nonzero read, every position since the preceding departure from its site must be within distance seven of the site in maximum norm. When the departure is the first query of its site since the crossing, test all positions from (−1,0) onwards.

| Necessary reuse | By query clock | Before reaching x |
|---|---:|---:|
| Some site in column 5 or 6 | 993 | 18 |
| At least six distinct columns | 1111 | 20 |

Each deadline applies independently. A continuation that reaches the given depth has already used the stated sites. A continuation lasting through the arrival after the given clock has used them by that clock. Count only first reads, excluding cells that were painted at the crossing but are never queried.

All old sites lie in 0 ≤ x ≤ 6, |y| ≤ 7. Surviving the first two moves requires reuse at (0,0) or (0,1), since otherwise the two L turns exit west. Thus any set of at most five occupied columns capable of surviving is contained in a five-column subset containing 0. There are fifteen such masks. The mask 31 restricts all old sites to columns 0 through 4, giving the first deadline. The remaining masks allow gaps and test the stronger projection constraint.

[The two parity checkers](../#search-and-parity-checks) treat cells outside the mask as zero **at first query**. This does not impose zero on unqueried cells. Their search on mask 31 has 49,906,071,372 branch points, maximum depth 17 and last query clock 993. Over all masks there are 86,739,604,116 branch points and fifteen more leaves. An initial colouring may occur under several masks. These totals count the work of the tests. The enumerations run outside the Lean kernel. [Two prepared seeds](witness/) attain these local maxima separately.

## What must happen between last entrances

Write tⱼ for the arrival clock of the last eastward crossing into x ≥ j on a path tending east. Use sufficiently large j throughout. Every cut then lies beyond the finite initial tape, and all visits under discussion are in the late regime. Put

    Hⱼ = max { x(t) − j : tⱼ ≤ t < tⱼ₊₁ }.

If an old site in column j+d is reused after entry tⱼ, its preceding departure v and the new read u obey

    tⱼ₊d₋₇ < v < tⱼ ≤ u < tⱼ₊d₊₁.

Indeed the position just before the left-hand endpoint lies eight columns west of the site, and the right-hand endpoint leaves its column behind forever. This is the previous [last-entry inequality](../#consequences-for-consecutive-last-entries).

Selecting d ≥ 5 shows that an earlier departure at x ≥ j+5 lies strictly between tⱼ₋₂ and tⱼ. In particular at every sufficiently large j,

    Hⱼ₋₁ ≥ 6   or   Hⱼ₋₂ ≥ 7.

An interval with Hᵢ ≤ 5 therefore has a predecessor reaching offset at least seven. In this case the required high site at tᵢ₊₁ must be in column i+6. It is reused across both tᵢ and tᵢ₊₁ because it was last departed before tᵢ and never touched in the intervening interval. Its radius is exactly seven since the position just before tᵢ is seven columns west. Distinct such low intervals supply separate reads, in different columns.

## One exact-seven read in eleven intervals

Apply the old-site inequality at j = i+11. A reused site in column j+5 or j+6 had a preceding departure v satisfying

    tᵢ₊₉ < v < tᵢ₊₁₁,      x(v) ≥ i+16.

Suppose there were no exact-seven nonzero read on [tᵢ,tᵢ₊₁₁). Then every nonzero read there has radius at most six, by the assumed cap of seven. In particular the entry at tᵢ is quiet at six through the arrival at v, including the pre-entry position for each first query. The walk stays east of that cut, and every nonzero read has a prior departure because the half-plane began blank. The [cap-six entry result](../../six/) bounds every reached offset by 15, including a stopping position. This contradicts x(v)−i ≥ 16. In fact, the forced read must occur no later than tᵢ+780 because this is the last queried clock for a cap-six entrance. The earlier departure need not lie in the same eleven intervals.

Only the mask-31 test and the cap-six exclusion are needed for this part.

## Per-period counts

Suppose the positions repeat after P moves, translated by a vector V with eastward coordinate D > 0. The nonzero-read predicate and the first-return radius eventually repeat with this period. To see this, represent each phase b by a position c_b in a fixed period. A prior visit at phase a, k periods earlier, must satisfy c_a−c_b = kV. For each pair of phases there is at most one such integer k. All valid prior visits, including those earlier in the same period, therefore stabilize after finitely many periods. Their cells eventually miss both the initial paint and the finite preperiod. Hence the colour, given by the number of previous visits modulo three, and the excursion since the most recent visit both stabilize at each phase.

The late entrance clocks satisfy tⱼ₊D = tⱼ+P. In 11D consecutive entrance intervals there are at least D radius-seven reads, by using D disjoint groups of eleven. The interval covers exactly 11 periods, so the count in each period is at least ⌈D/11⌉.

For a late nonzero read at clock u, let q(u) be the largest **westward** displacement from its site during its return. Then 0 ≤ q(u) ≤ 7. There is a family of inequalities for k = 0,…,5.

    Σ max(0, q(u)−k) ≥ (6−k)D,

where the sum is over all nonzero reads in one sufficiently late period. Indeed each cut needs at least 6−k distinct reused columns j+d with d ≥ k. The position just before entry forces q(u) ≥ d+1. A read in a fixed column j+d can therefore serve at most max(0,q(u)−k) chosen cuts since each value d determines j. Count over mD successive cuts. All such reads lie within mP moves plus a bounded endpoint allowance by the last-entry inequality. Divide by m and let m tend to infinity.

The [fifteen-site bound](../quota14/) and the [weighted tests](../moments/) strengthen these inequalities. There are at least 15 reused sites per cut, at least eight at offsets d ≥ 2, at least four at d ≥ 3 and a sum of d+1 of at least 41. Several sites in one column give distinct reads for that cut. Count these sites in the same argument.

    Σ max(0, q(u)−k) ≥ Cₖ D,      (C₀,…,C₅) = (15, 8, 8, 4, 2, 1).
    Σ q(u)(q(u)+1)/2 ≥ 41D.

For k = 1 the eight sites with d ≥ 2 also qualify. For the second inequality, a fixed read can contribute weight d+1 on at most one cut for each d from zero through q(u)−1. Summing the possible weights gives the triangular number on the left.

In particular N₆ + 2N₇ ≥ D for the per-period counts with q(u) equal to six and seven respectively. Consequently at least ⌈D/2⌉ distinct nonzero reads per period have radius ≥ 6 and age ≥ 24. A trip reaching six units west of its site takes at least twelve horizontal steps, and a return has equal horizontal and vertical step counts.

For powers, project the colours modulo three. A nonzero projected read remains nonzero in the literal rule, and positions and radii agree.

## Reproduction

From this directory with Python 3 and a C++17 compiler run

    python3 -B verify.py
    python3 -B verify.py --full --jobs 4

The first command verifies the cover and replays a [sample job](samples.csv) on both implementations for each mask. The selected job has a query count nearest to 1,500,000, breaking ties by smaller index. The second recomputes every job of each mask and checks the counters and digest. The split uses the first 14 binary choices with low bits first and 0 for R. Prefix reads can be repeated but choices and leaves have unique ownership. For each mask the SHA-256 digest covers its 16,384 job records in increasing order of job number. A record lists cap, split, job, queries, branches, west exits, radius stops, parity conflicts, maximum x and latest query clock as comma-separated decimal integers with LF and no header.
