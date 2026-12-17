# How old can a read be in an expanding pattern?

16 December 2026 · [Overview](README.md) · [Laws](output/laws.csv) · [Finite checks](output/finite.csv)

A single literal rule, `LLRLRRLL`, admits two finite starts with a limiting discovery rate of 1/6. The walks have different long-term demands on memory. With a lookback equal to 19% of the elapsed time, the [837-cell start](reduced/LLRLRRLL-1-6.json) misses 17/360 of all moves in the limit. The [1,255-cell start](reduced/LLRLRRLL-1-6-b.json) misses 1/15. At a 64% lookback the order reverses. The first misses 1/45 and the second 1/60.

All the limiting laws below follow from the checked polygon schedules. The sector computations use integer and rational arithmetic. The proof of the limit is mathematical. The [Lean transfer theorems](lean/PrefixTransfer.lean) concern the separate question of preserving a trajectory under a change of word.

## Observable

At departure t from a site with nonzero old colour, let s be the most recent earlier departure from that site. Put X(t) = (t−s)/t when s exists and t > 0. Use zero on the remaining moves. A first read of a painted site lacks an earlier departure. Its treatment changes at most finitely many terms for every finite seed.

Take a uniformly sampled integer departure 0 ≤ t < T. For 0 < d < 1 the event X(t) > d means that a window of ⌊dt⌋ preceding moves fails to recover the old colour by the latest-visit test. That test uses the colour written on the last departure in the window, defaulting to zero in its absence. It does not try to infer the old colour from the rule or from a model of the trajectory.

Each of the 37 blank schedules and five switched schedules admits a weak limiting distribution of X as T tends to infinity through arbitrary integers. Hence the fraction of misses converges to Pr(X > d) at each continuity point. A positive limiting atom at X = 0 includes both first visits and returns on shorter scales. Write m = Pr(X > 0) **in the limiting law**, equivalently the limit of miss densities as d decreases to zero through continuity points, after taking T to infinity.

| A(t)/t limit | Schedules | m | Pr(X > 0.19) | Pr(X > 0.64) | Mass at X = 3/4 |
|---|---:|---:|---:|---:|---:|
| 1/12 | 1 | 0 | 0 | 0 | 0 |
| 4/37 | 1 | 3/148 | 9/740 | 0 | 0 |
| 2/17 | 1 | 3/68 | 9/340 | 0 | 0 |
| 13/98 | 2 | 23/196 | 23/1470 | 0 | 0 |
| 2/15 | 18 | 1/20 | 3/100 | 0 | 0 |
| 12/85 | 1 | 5/68 | 83/1700 | 0 | 0 |
| 3/20 | 11 | 1/10 | 7/100 | 0 | 0 |
| 1/6 | 2 | 1/18 | 17/360 | 1/45 | 1/72 |
| 1/6 | 3 | 1/12 | 1/15 | 1/60 | 0 |
| 3/17 | 1 | 5/68 | 21/340 | 9/340 | 1/68 |
| 1/4 | 1 | 0 | 0 | 0 | 0 |

[All 42 schedules](output/waves.csv) · [Grouped counts](output/summary.csv) · [Sector contributions](output/sectors.csv)

The [mixture table](output/laws.csv) is a complete specification. Select the rows for one discovery rate and m. Choose a row with the given weight. Sample U uniformly between its two endpoints, using the given point when they coincide. Then X = 1−U². For example, the first 1/6 law has probability 1/72 at U = 1/2, 1/24 uniform on [1/2,1] and 17/18 at U = 1. The second has 1/12 uniform on [1/2,1] and 11/12 at U = 1. The positive atom arises where one visit occurs at twice the block index of the preceding visits, to leading order. The physical clock is quadratic in the block index.

At the two laws with an atom at 3/4 the weak limit alone does not determine the strict miss fraction for d exactly 3/4. Lower-order timing terms then matter. There is no inference about the exact zero threshold from the zero atom either.

## Proof at physical clocks

Write F + Jn for the number of moves in block n, with F,J > 0 and blocks starting at n = 0. The first departure in block n is at

$$
T_n = T_0 + Fn + Jn(n-1)/2 .
$$

Every departure in it is at Jn²/2 + O(n+1). The error is uniform over all pieces and copies. Fix a finite seed and the specified phase of the schedule. Changing a finite initial segment changes the time origin by a constant. The finite segment and the finite set of sites it touches contribute negligibly, since each site has a bounded total number of scheduled visits.

### 1. Which visits occur?

A fixed piece contributes translates of each base departure b by nr, with r nonzero. For the first N blocks this is O(N) events in total. A moving piece contributes points

$$
z=b+i r+j s,\qquad i\ge1,\quad j\ge0,\quad n=i+j.
$$

The two vectors are independent. Given z and b there is at most one pair of indices. Consequently all site visit counts are bounded by a constant, the total number of base departures. The possible presence of fixed events as earlier visits affects at most O(N) sites in the radius-O(N) region of interest. Even a fixed event from a later block must have index O(N) if its position belongs to this region.

Group moving pieces with the same ordered pair (r,s). Let D be |det(r,s)|. With the signs of the dual integer vectors u,v chosen as in [polygon.py](source/polygon.py), the two coordinates of z−b in this basis are u·(z−b)/D and v·(z−b)/D. The cone requires both coordinates to be nonnegative at leading order. Every active group g has a linear form

$$
h_g(z)=(u+v)\cdot z / D .
$$

A departure in this group has block index h_g(z)−h_g(b). Membership in its lattice requires the two residues of u·z and v·z modulo D to equal those for b. The pair of residues uniquely identifies a coset because the dual coordinates of a difference are integers exactly on the lattice. The index of the lattice is D. [waves.py](source/waves.py) verifies that every one of these D classes occurs and counts their multiplicities.

Off constant-width strips around the cone boundaries, all matching base events of an active group occur, and none of an inactive one occur. The strips account for O(N) points in a ball of radius O(N). The bound includes the offsets b and the exact i ≥ 1 condition. The uniform visit bound makes the total number of affected departures O(N).

### 2. What is the preceding departure?

Split the plane into angular sectors using cone boundaries and all lines of equality between distinct h functions. Inside an open sector, order the active groups by h. Merge identical functions. A collection with one common h is called a wave here. At a site z in that sector the ascribed block indices of a wave differ by O(1). Unequal h values impose their strict order except within fixed-width strips about the equality lines. Including those strips in the exceptional set costs O(N) more points. The first wave at a fresh site begins with old colour zero.

On every open sector with two or more waves the rational checks find exactly **four earlier departures** before every later wave. They verify both a lower and an upper bound by adding the minimum and maximum coset multiplicities of preceding groups. This in particular rules out three distinct waves on any open sector. Across all 42 schedules the later wave starts at the site's fifth departure. Every compatible target word has length at least seven by the prefix tests. Thus the fifth departure reads old colour four, independent of palette length. This remains true for any finite prepared seed away from its support. This conclusion concerns the sectors of positive area. Individual exceptional visits can have other ranks.

Visits within a wave are separated by O(‖z‖+1) moves. Their relative separation goes to zero at large distance because h is positive and bounded below by a positive multiple of ‖z‖ on its closed sector. The first event of a later wave has preceding event in the earlier wave. Denoting the two functions by g and h in increasing order, the corresponding relative gap is

$$
X(t)=1-\left(\frac{g(z)}{h(z)}\right)^2 + O\!\left(\frac1{\|z\|}\right).
$$

The two physical clocks each have an additive error O(‖z‖+1) relative to their quadratic leading terms. Rank four makes this event relevant to nonzero reads. Thus, to leading order, every later wave contributes **one** possibly positive value per site. All other departures contribute zero.

### 3. How are visits weighted?

Consider the first N complete blocks. The later wave has begun before that cut precisely up to the line h(z) = N with bounded offset error. The resulting strip contains O(N) sites inside a ball of radius O(N). In scaled coordinates z/N the contribution is therefore the ordinary integer lattice sum on a triangle cut out by the sector and h ≤ 1. The triangle has vertices 0, a/h(a), b/h(b) for consecutive counterclockwise rays a,b. Its area is

$$
\frac{\det(a,b)}{2h(a)h(b)} .
$$

Each such triangle has weight 2 × area / J among all departures. This follows by dividing by JN²/2 + O(N). The same sum over first waves recovers the recorded discovery rate for every schedule, a check on normalization. For a bounded continuous test function one can subtract its value at zero, count only the later-wave events, and use ordinary Riemann sums. The origin and sector edges have area zero. Excluding any fixed small scaled neighbourhood of the origin first makes the clock error uniform. Its contribution is bounded by a constant times its area, which can then be made arbitrarily small. This proves weak convergence including the remaining mass at zero.

For uniform area measure on the triangle, write a point as a radial factor times a convex combination of the two nonzero vertices. The Jacobian is proportional to the radial factor alone, so the convex weight is uniform on [0,1]. The function g/h is homogeneous of degree zero and equals g on the joining edge. Hence U = g/h is uniform between g(a)/h(a) and g(b)/h(b), or a point mass if those agree. [laws.py](source/laws.py) merges the intervals exactly. As a second check [waves.py](source/waves.py) inserts the lines g = ch into the fan for each rational c in {19/20, 9/10, 4/5, 3/4, 3/5} and sums the areas directly. These values avoid positive-area ties. Both methods yield identical fractions for all 42 schedules.

An arbitrary cutoff T lies at most F + JN moves beyond the preceding complete-block cutoff. This changes every empirical average of a bounded test function by O(1/N). The identical argument applies to counts of any fixed event whose complete-block density has been proved. This extends the results to arbitrary physical clocks.

## Fixed windows and finite controls

A fixed number D of prior moves fails infinitely often for each of these walks. The mixed-rule finite-seed memory criterion (theorem `highway_iff_memory` in the companion study) would otherwise force eventual nonzero translation. At block boundaries the radius is O(N) after Θ(N²) steps, excluding every nonzero asymptotic velocity. Thus a fixed D fails arbitrarily late, even outside every fixed finite region by the theorem `remote_feedback`. This says nothing about failure at every late move. In the 1/12 and 1/4 cases a window equal to any fixed positive fraction of elapsed time misses a density-zero set. No rate of growth for their optimal sublinear windows is asserted here.

[finite.cpp](source/finite.cpp) consumes only the literal 8-letter word and the nonzero cells, follows individual moves and counts prior departure times. It uses [three cutoffs](output/finite.csv) through 67,108,864. At the largest one the 19% miss fractions are 0.047537 and 0.067765 against 0.047222 and 0.066667 in the limit. The 64% fractions are 0.022526 and 0.017944 against 0.022222 and 0.016667. At 19% the first trajectory has 3,190,136 misses, 3,186,347 on the site's fifth departure. The second has 4,547,640 misses, 4,544,203 on the fifth. Finite clocks include the transient and the exceptional strips. These counts provide independent comparisons only. No fitted exponent or extrapolation enters the proof.

