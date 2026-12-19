# Which completed excursions supplied the last entry?

Fix a cut between columns j−1 and j. Start an LRL ant and all paint strictly west of it. An excursion begins on crossing east and ends at the next westward exit. A read is a **link** at this cut when it is nonzero and its preceding departure occurred in an earlier excursion across the same cut. Equivalently, it is a nonzero first read of its site in the current excursion. An **internal link** precedes the last entrance tⱼ. A **direct link** occurs at or after tⱼ.

Assume the walk eventually stays east of the cut and that all nonzero reads there have return radius at most seven. The [fifteen-site test](https://github.com/lcww1/turmite-field-atlas/tree/dffa023963f680c54703771746c6813aec3dae0e/data/short-sweep/induction/seven/quota14) forces at least fifteen direct links. The following counts are required **before** tⱼ, just among the earlier excursions supplying the final one.

| What is counted | Lower bound | Lower bound in any one component supplying a site at offset five or six |
|---|---:|---:|
| Internal links at any offset | 27 | 13 |
| Internal links in column j | 23 | 9 |
| Nonzero reads in column j, including visits repeated in one excursion | 34 | 15 |

The rows overlap. The middle row counts distinct read times and can count several reads of the same cell in different excursions. The last row need not have a preceding departure in a different excursion. The right column concerns a single connected group of past excursions, defined below. The [six-column test](https://github.com/lcww1/turmite-field-atlas/tree/dffa023963f680c54703771746c6813aec3dae0e/data/short-sweep/induction/seven/columns) ensures such a group is needed.

These are lower bounds from finite computations outside Lean. They exclude a last entrance with too little supporting history. They do not rule out replenishment by a larger history.

## How the components carry cost

Join completed excursions by their links, ignoring edge directions for connectivity. On a new excursion, each component with a link into the excursion joins it, giving one new component. This preserves disjointness of the underlying excursions. Components supplying the last excursion are precisely those with a direct link into it. Count the charges in those components, including their earlier history and excluding the last excursion itself. These actual charges add because no earlier excursion is counted twice.

Represent components by sets of nonzero colours as in the [entry calculation](../entries20/). A stored colour must be physically correct. Retain all nonzero sites that can still be read within the cap. At exit, discard a site if some position since its last write was farther than seven away in maximum norm. For an unchanged colour of a selected component, it suffices to test positions since just before entry. An unselected component need not be altered. This allows some stale sites to remain. Reading an omitted nonzero site would already violate the cap. An empty component can never supply a quiet read again.

Translate each arrival to (0,0), heading east, with the previous position (−1,0). The movement axes alternate. Hence all entry heights agree modulo two. Exit sets have 0 ≤ x ≤ 6 and are within seven rows of the exit. Normalize their bottom row to zero or one by even translation. During the excursion branch at the first query of each unassigned site. Either use zero or place a whole translated component there. Require a nonzero colour at this site, with no overlap with any earlier query or any placed component. A physical history selects each needed component exactly upon first contact. While the head is west of the cut its movement cannot change these colours. Omitting those intervening steps from radius tests only enlarges the search.

For each of the three rows run a separate search. Charge the cost of each attached component once, plus one for each qualifying read in the current completed excursion. All nonzero first contacts with sites count for the first metric, including further contacts with new sites of a component already placed. For the second metric, count just those first contacts in column zero. For the third, count every nonzero read in column zero. On exit store the merged set at the resulting cost. An identical normalized set already stored at a lower cost suffices because subsequent placements consult only the set and its cost.

### Why the cost induction terminates

If the first two reads are both blank, the ant turns left twice and immediately exits. Consequently **every excursion selecting a component must make a nonzero first contact in column zero**. This is true even if it exits immediately. Thus its own contribution is positive in all three searches. The cost of any input component is strictly less than the new total. The unique cost-zero set consists of two colour-one sites at (0,0) and (0,1).

Build the library by increasing cost from zero through a bound B. At each level save exits only at exactly that cost. Any cheaper exit has already been considered. A group of cost g uses shelf g+1 in the programs. When the next contact itself costs one, reserve that unit before trying a group. A free first contact at positive x still requires a group of positive cost. Disallowing such a placement at zero remaining allowance therefore loses nothing.

Inductively any actual component with cost at most B has a representative of no greater cost. Its incoming components have representatives by the strict inequality. Place these on first contact and use the actual zero choices. The same queries and the same retained set result, with no increase in cost. Even if a representative has a different construction, the search can use it wherever an identical set is needed. No compatibility condition on the histories of separate representatives is imposed.

## Testing the last excursion

In the final excursion all its own reads are free. Charge **only** the existing components that supply it. The earlier six-column result forces a direct link with offset five or six. Its site must have |y| ≤ 7 relative to entry. Select one component providing such a link. Pre-place each possible normalized set in each even shift that puts at least one such site in range. Since stored rows run from 0 to 15, all possible shifts are among −22,−20,…,6. Pay its cost and allow other groups on first contact up to the remaining budget. Pre-placement is safe because the chosen set is disjoint from all other placements, and any previous query of one of its sites would already have been a contact.

A free zero-cost group can be selected only through a site in column zero with |y| ≤ 7. Its two sites form an adjacent pair starting at an even height. At most eight such disjoint pairs can occur. All other newly selected groups cost at least one. An infinite final excursion would therefore stabilize its choices after a finite prefix and trigger a guard. All guards abort the run. In fact every terminal trial returned west or violated the radius cap. Thus the supporting components must already carry more than B charges. The least library cost at which a high placement appears gives the right column of the table.

The bounds also have finite deadlines. Suppose a crossing stays east and quiet through the arrival after query 993, or to first arrival at offset 18. The high site must already have been used by the respective deadline. All three terminal tests stop by query 775 and no farther than offset 17, including the stopping position. The same earlier costs are therefore required before such a crossing, assuming that earlier excursions were quiet at seven as well.

## Accounting across adjacent cuts

In a translating tail advancing D > 0 columns per period, sum over nonzero reads u in one sufficiently late period. For each, let v be the previous departure from its site and put

    q = x(u) − min { x(t) : v ≤ t ≤ u },
    f = x(u) − min { x(t) : t ≥ u },
    b = min(q,f).

Here 0 ≤ q ≤ 7. Relative to a cut j put d = x(u)−j. A link occurs exactly when 0 ≤ d < q, since the trip between the two departures must pass west of the cut. It is internal precisely when the future still visits the west side, or d < f. Thus the offsets for this single read are

    internal    0 ≤ d < b,
    direct      b ≤ d < q.

Each offset determines just one cut. Consequently the bound of 27 and the prior direct requirement of 15 give

    Σ b ≥ 27D,       Σ(q−b) ≥ 15D,       Σ q ≥ 42D.

The 23 internal links in the cut's own column use offset zero exactly once per read. At least one direct link must also have offset zero because two initial blanks would exit. Hence

    # {u : q > 0, f > 0} ≥ 23D,        # {u : q > 0, f = 0} ≥ D.

In particular there are at least **24D distinct nonzero reads whose return went west**. Some of the internal links for one cut may be direct links for another. No disjointness across cuts beyond the offset calculation is assumed.

There are at least 34 earlier nonzero reads in column j, all with f > 0 even when q = 0. Together with a direct read in column j, this forces at least 35D distinct nonzero reads per period.

To combine this count with direct links, assign a pre-entry column-j read weight one at offset zero. It cannot also serve as a direct link at that offset. Summing these and direct links over all cuts gives the first inequality below. For the second, weight each direct link by d+1, using the [previous lower bound of 41](https://github.com/lcww1/turmite-field-atlas/tree/dffa023963f680c54703771746c6813aec3dae0e/data/short-sweep/induction/seven/moments). With T(n) = n(n+1)/2,

    Σ max(1,q) ≥ 49D,       Σ T(max(1,q)) ≥ 75D.

Indeed for q > 0 all counted offsets lie between zero and q−1 without repetition. When q = 0 only the pre-entry charge is possible.

For the period argument take mD consecutive sufficiently distant cuts. First and last arrivals at a column both shift by one period under translation by D columns, once clear of the finite preperiod. All reads charged to a cut lie between its first arrival and the last entrance beyond offset six. The endpoints thus cost only a bounded number of extra moves beyond m periods. The visit order at each phase stabilizes since two fixed phases can coincide in space at at most one relative period difference under nonzero translation. The initial paint and preperiod eventually miss all these cells. This makes colours, q and f periodic. Divide by m and let it grow. The argument applies to any positive axis of drift after rotation and to powers by projecting colours modulo three.

## A constraint on the neighbouring cut

Visits to column j come in pairs. The first site in a pair has an incoming horizontal heading and the second an outgoing horizontal heading. If the two headings agree there is exactly one R turn, otherwise zero or two. In a completed excursion with one pair the headings are east and west. With two or more pairs the first pair is east to east, the last is west to west, and all intermediate pairs are west to east. In either case the R count in column j is even.

Each initially blank site reads 0,1,2,0,1,2,… . At least half the nonzero reads in a prefix are ones. Thus 34 prior nonzero reads in column j require at least 18 prior R turns after rounding up to an even number. The first two turns upon final entry must include an R or they would exit west. That R and the 18 earlier ones each require a distinct preceding zero read in this column before tⱼ. Consequently each sufficiently late period has at least 19D right turns and at least 19D zero reads, by counting whole columns as above.

Before tⱼ there are at least 34 + 19 visits in this column, rounded up to an even total of 54. Write Wⱼ for all westward exits across cut j and Aⱼ for westward exits across cut j+1 **before** tⱼ. Each of the Wⱼ completed excursions contributes one pair starting from an eastward arrival. The Aⱼ arrivals from the east give the remaining pairs. Therefore

    Wⱼ + Aⱼ ≥ 27.

In particular, a cut with exactly [twenty exits](../entries20/) requires at least 7 returns across the next cut before its own last entrance.

If equality holds at 27, the actual paint in column j at tⱼ is further restricted. There are 54 prior reads. Twenty or more R turns would require at least 21 zeros, leaving fewer than 34 nonzeros. So there are exactly 18 ones and either 19 or 20 zeros, leaving 17 or 16 twos respectively. At each site the excess of zero reads over one reads is the indicator of current colour one, and the excess of one reads over two reads is the indicator of colour two. Thus the entire column has either one site of each nonzero colour or two sites of each, including any stale paint.

## Independent checks

[continue.cpp](continue.cpp) restores a mutable tape on backtracking and records last visits to lines eight units away. [restart.cpp](restart.cpp) replays each attachment from entry and scans the route directly. It charges the triggering query but skips the already charged prefix. The two programs use different key formats and check full equality on hash collisions.

The [bounds](bounds.csv) summarize the full terminal trials. In [counts.csv](counts.csv), modes all, boundary and reads identify the three rows of the opening table in order. Phase s builds sets at the indicated cost. Calls count search invocations, exits count full-budget returns, stops count radius violations, and over counts branches terminated by overspending. Cheaper exits can also occur. Sets and placements here count newly stored sets and their total sites. Phase t tests the terminal excursion grouped by the pre-placed supplier's cost, with the same total budget B in all rows of that mode. Sets and placements now count eligible high sets and distinct alignments. Every invocation ends at an exit or a radius stop. Counts measure search work, with possible repetitions of physical histories.

With Python 3 and a C++17 compiler, check the saved tables and rerun [small controls](controls.csv), or recompute all six full searches sequentially. The full check needs several GB of memory.

    python3 -B verify.py
    python3 -B verify.py --full
