# Can LRL keep every late nonzero return within radius seven?

**Open.** The [radius-six exclusion](../six/) forces radius at least seven. Excluding a cap of seven would require radius at least eight arbitrarily late. The new computations rule out several ways of maintaining the cap. They leave a class of slower, densely overlapping trajectories.

Suppose that from some point on, every return to a cell that reads a nonzero colour has radius at most seven. The [memory criterion](https://github.com/lcww1/turmite-lean/tree/7b2d756185a95b2b72863dd92c2e37f815b11ba5/studies/radius-induction/) then forces a translating tail. Take the direction of greatest drift as east. Write P for its period and D for its advance in columns. These conclusions also hold for LRLLRL and all positive powers by projecting colours modulo three.

## What the cap would require

* **At each sufficiently distant last crossing**, reuse at least [16 sites](renewal/upper/stock/) in [six columns](columns/) and at least [five rows](#the-original-support-tests). The three minima concern the same set, though their deadlines differ. Only first reads of old, nonzero colours count. At least eight sites must lie in columns 2 through 6 and four in columns 3 through 6. The [weighted bounds](moments/) force at least 164 moves of total age, allowing overlapping trips.
* **At every sufficiently late clock**, the next 832 departures must use at least [ten distinct earlier writes](clock/). This holds even during backtracking, with no restriction on heading or which side of a cut the head visits.
* **Between consecutive last crossings**, write Hᵢ for the greatest eastward offset from column i before the next last crossing. For every sufficiently large j, either Hⱼ₋₁ ≥ 6 or Hⱼ₋₂ ≥ 7. At least one return has radius **exactly seven** in every [eleven consecutive crossing intervals](columns/). A [five-site test](columns/collar/) identifies a pattern of actual entry colours that cannot occur at two consecutive last crossings.
* **Across successive crossings**, [new writes](renewal/) supplying later nonzero reads must number at least 7D + ⌈D/13⌉ per period. The [lifetime bound](renewal/upper/) limits writes carried across five or more entrances to 6D. At least 14D/13 must be read after one to four entrances. Some gap out of every 366 must supply eight or more, even with a varying count.
* **Short replacements** must include [a write lasting at most three entrances in every adjacent pair of gaps](renewal/upper/short/geometry/). At constant stock 16, [at least 59D/13 last one or two entrances](renewal/upper/short/). If also 13U = 92D, at least 31D/13 last exactly two.
* **In one period**, P ≥ 82 D. The [twenty-entry calculation](renewal/slab/entries20/) strengthens the [original nineteen-entry bound](entries/). The earlier factor 66 still applies without a cap. A tail with 66 D ≤ P < 82 D must have nonzero returns of radius at least eight.

A separate conclusion needs no cap. Take **any T-move segment of the blank walk**, with net displacement R in the maximum norm. Count the distinct cells V read nonzero after a trip of radius at least eight during the segment. The earlier departure may predate it. The [exit count](renewal/slab/entries20/#consequences) gives

    82 R ≤ T + 1,455 + 880 V.

For example, a net advance of 100 columns in 6,000 moves would force at least one such cell. The inequality alone gives no positive count if progress is slow.

## Verification and remaining question

The [Lean development](https://github.com/lcww1/turmite-lean/blob/7b2d756185a95b2b72863dd92c2e37f815b11ba5/studies/radius-induction/Supply.lean) proves the restrictions on where an earlier write can occur and how two finite entrance tests combine to force an exact-radius return. The numerical premises remain separate external calculations. Two implementations agreed across 245,760 five-column jobs and all 512 jobs with a fourteen-site allowance. The first 20 entries, the all-clock tests and all 4,096 replacement jobs have independent implementations. The [Lean accounting and prefix arguments](https://github.com/lcww1/turmite-lean/tree/7b2d756185a95b2b72863dd92c2e37f815b11ba5/studies/radius-induction/#replacement-between-last-crossings) take the finite bounds as hypotheses. Two [prepared examples](columns/witness/) attain the limits of the five-column test. There is no assertion that these examples occur on a blank trajectory.

Run `python3 -B verify.py` here for the receipt checks and small replays. Each subdirectory documents its own full recomputation. See the [machine-readable summary](requirements.csv) and [open-problem register](https://lcww1.github.io/turmite-highway-atlas/open-problems.html#OP-08).

The missing step is to decide whether a single walk can produce enough useful writes in the required columns at the new rate. A viable candidate must explain the paint before entry and obey the nonzero return condition when a site leaves the moving square. The unrestricted cap-seven tree has not been exhausted.

The [CSV](requirements.csv) records the fresh-seed constant 881 in the bound with initial extent B, and 300 in the asymptotic density estimate. The [derivation](renewal/slab/entries20/#consequences) distinguishes both from the arbitrary-segment constants above. The replacement rate is the integer floor plus the reciprocal of the excess-prefix length. The replacement window uses varying stock. The two pre-entry link fields count [links between earlier excursions](renewal/slab/links/), first throughout the half-plane and then on the boundary column alone. The remaining fields record the lifetime split, the total replacement ceiling at P = 82D, the earlier column pairs and the [two neighbouring cuts](renewal/upper/early/). The [short-lifetime fields](renewal/upper/short/) include contact floors over two to four gaps, the required offset of an incoming read in a gap reaching six, the maximum lifetime guaranteed somewhere in each pair, and the ceiling on exact twos. The two-gap stock-16 floor assumes only the starting stock. The other stock-16 rates assume every stock is 16, with `at_floor` requiring 13U = 92D as well. See [all upper bounds](renewal/upper/) for assumptions and verification.

## The original support tests

Start with a finite colouring and the head strictly west of a vertical cut. All initial nonzero sites must also be strictly west of the cut. Pick any eastward crossing into the far half-plane, possibly after many earlier visits. Translate so that the step goes from (−1,0) to (0,0). The head at (0,0) has incoming heading east and clock zero. The walk may also be rotated by any multiple of a quarter turn.

Consider a continuation that stays in x ≥ 0. At every nonzero read of a site, the head must have remained within maximum-norm distance seven of that site since its preceding departure. For a first read since the crossing, test just the positions since the crossing, **including** (−1,0). Call such an interval quiet. A site counts as reused if its first read since the crossing is nonzero. Its colour at entry was already nonzero. Since all sites here started blank, its preceding departure occurred before the crossing.

The two deadlines in each row are alternatives. The requirement must hold by the stated last query clock if the continuation stays inside through the next arrival. It must also hold before the first arrival at the indicated depth, if that happens sooner. The statements concern the set of all reused sites by each deadline. The first twelve need not themselves satisfy the later projection bounds.

| Required reuse | Last query clock, counting from zero | Before reaching x |
|---|---:|---:|
| At least 12 distinct sites | 777 | 18 |
| At least five distinct columns | 931 | 20 |
| At least five distinct rows | 958 | 20 |

In particular these bounds apply after every sufficiently distant last eastward entry of a translating path with positive eastward drift and all sufficiently late nonzero radii at most seven. Rotate to apply them in any direction of nonzero drift. Reducing a power's colours modulo three preserves every physical position, and a nonzero projected read is nonzero in the power.

## Why only these support tests are needed

Every reused site lies in columns 0 through 6 and rows −7 through 7. The preceding position (−1,0) belongs to every first-read test. Also the reused sites, together with the entry site, have pairwise maximum-norm distance at most seven. Indeed the earlier of two first reads lies in the tested history of the later one. Unless a site on column zero in row 0 or 1 is reused, the first two turns are both L and the head exits west.

We test three separate hypotheses on the sites reused during the interval.

* **At most four columns.** Every such set that could survive the first two moves lies within one of 20 four-element subsets of 0 through 6 containing zero. All rows in the permitted range are available.
* **At most four rows.** Cover these by the 220 four-element subsets of −7 through 7 which meet {0,1} and have span at most seven after adjoining zero. Any smaller eligible set can be extended to four rows in an interval of eight rows containing zero. All seven columns are available.
* **At most eleven sites.** Try all three initial colours at each eligible site on first query. Charge one unit for each nonzero choice. Once the allowance has been spent only zero is allowed on an unseen site. This is a separate search without any row or column restriction beyond the original rectangle.

The restrictions are on *queried* sites. A never-queried site can hold an arbitrary colour even outside a tested subset. On the first query of a site excluded from a mask, under the hypothesis being tested its colour must be zero. Each assignment is therefore necessary for that branch. Exhaustion by an exit, a nonzero read too far from home, or a parity contradiction proves the corresponding bound. An arrival farther east than every queried x would itself have been queried next because it is still in the half-plane. This gives the depth deadlines even for a continuation that stops exactly on arrival there.

## Search and parity checks

The ant reads its old colour, turns according to LRL, advances that colour modulo three and takes a unit step. After a position farther than seven from the queried site, a quiet read can only be zero. For masks the checker branches by turn. A first R fixes the entry colour to 1 and leaves 2. A first L can mean either initial 0 or initial 2, leaving 1 or 0 respectively. The next visit distinguishes these two cases. A forced zero on that next visit implies initial 2. Already resolved colours evolve deterministically. The eleven-site test resolves colours immediately instead, so the budget is exact.

At entry the set of nonzero sites satisfies a further necessary condition. Attach to the head the unit face on the right of its incoming edge. R retains that face. L transfers across the site to the diagonally opposite face of the same checkerboard class. Regard the site as an edge of this face graph. L toggles whether the site is nonzero and R leaves that bit unchanged. At the entrance, every right face wholly within x ≥ 0 therefore has even nonzero degree. Indeed it started with degree zero, and neither the original attached face nor the current one is in this region. The current face has lower left corner (−1,−1).

Equivalently for the check, every cycle on the dual lattice of the opposite faces crosses an even number of nonzero sites. Such a cycle of queried sites can lie as far west as dual face centres at x = −½. It encloses only right faces wholly in the half-plane. Sum their even-degree equations, cancelling each internal edge twice. General closed walks split into cycles. Hence one can assign binary labels to dual vertices so the label difference across every queried site is its **entry** occupancy. A contradictory assignment prunes the branch. The labels refer to entry, even when an ambiguous first L is resolved later.

Two C++17 implementations use distinct state updates.

* [columns.cpp](columns.cpp) records last visits to the four coordinate lines offset by eight from a site. It maintains parity by a forest of parent pointers with XOR offsets and rolls back each branch.
* [epochs.cpp](epochs.cpp) counts outward crossings of offset lines and compares the current sum to the one at the previous departure. It maintains explicit lists of vertices with relative binary labels and joins the smaller list into the larger. It follows one continuation in place before restoring its changes.

For a first query the rectangle already accounts for (−1,0). Hitting an offset line since then is equivalent to exceeding the radius, since moves are unit length. Both implementations stop with an error on their move guard. The first drops parity checks outside a fixed small region, which can only enlarge its tree. The second aborts on leaving this region except at a west exit. The reported searches agree on all counters.

## Consequences for consecutive last entries

Let t_j be the arrival clock of the last eastward crossing into x ≥ j, on a path tending east. These times strictly increase. For large j, take any reused site p after t_j, with p_x = j+d and 0 ≤ d ≤ 6. Let v be the previous departure from p and u its first read after this entrance. The global late radius-seven bound gives

    t_(j+d−7) < v < t_j ≤ u < t_(j+d+1).

If v were earlier than t_(j+d−7), the preceding position of that entrance would be eight units west of p. Equality there is impossible by the coordinates. The current read must precede the last entry beyond p. The same argument ensures that this read has radius at least d+1 and age at least 4(d+1). There must be at least 2(d+1) horizontal steps in a closed return, and its horizontal and vertical step counts are equal.

Thus all twelve returns fit strictly between t_(j−7) and t_(j+7), so taking every fourteenth cut gives disjoint time intervals containing twelve returns each. The five-column condition forces at least one d ≥ 4. Its excursion runs strictly between t_(j−3) and t_(j+7). Write H_i for the largest eastward offset from i reached between t_i inclusive and t_(i+1) exclusive. The earlier departure from that site must fall in one of three intervals, so every sufficiently large j satisfies

    H_(j−1) ≥ 5   or   H_(j−2) ≥ 6   or   H_(j−3) ≥ 7.

This is a requirement on backtracking across the same cuts. It applies regardless of period length. For a translating tail with period P and eastward displacement D > 0, a single nonzero read can serve at most seven of the twelve-site requirements, because its column fixes j to seven possible integers. Counting over mD successive cuts gives at least 12mD/7 distinct reads in mP plus a bounded number of moves. The analogous count for the d ≥ 4 witnesses is mD/3. The additive endpoint cost is bounded since t_(j+D) = t_j + P eventually. In particular the corresponding lower bounds on mean counts per period are 12D/7 and D/3.

## Audit

| Restricted initial reads | Branch count | Exits | Radius stops | Parity conflicts | Max x | Latest query |
|---|---:|---:|---:|---:|---:|---:|
| Four columns, 20 masks | 617,046,352 | 175,471,324 | 38,965,221 | 402,609,827 | 19 | 931 |
| Four rows, 220 masks | 453,037,200 | 76,767,503 | 35,964,393 | 340,305,524 | 19 | 958 |
| At most eleven sites | 351,109,982 | 27,958,960 | 5,394,959 | 317,756,064 | 17 | 777 |

[Mask results](masks.csv) give one row per tested set. A column mask uses bit x and a row mask bit y+7. Every column case is split at nine binary choices, low-order bit first, with zero for R and one for L. Shared short prefixes are counted once except in the query workload. Rows have no split. [Size results](quota.csv) contain r, allowance, zero, queries, extra branches, exits, radius stops, parity conflicts, maximum x and latest query, with a control at allowance ten. A three-way choice contributes two extra branches. In both formats the number of leaves equals the extra branches plus one per independent tree.

Run with Python 3 and a C++17 compiler. The quick check verifies both covers, checks the saved counts and recomputes small cases. The full check recompiles both searches and reproduces every row. The optional parallel mode uses two CPU workers.

    python3 -B verify.py
    python3 -B verify.py --full --parallel
