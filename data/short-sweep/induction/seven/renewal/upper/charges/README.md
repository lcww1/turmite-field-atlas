# Which nonzero returns cannot replenish a later crossing?

Assume LRL starts from finite paint and all sufficiently late nonzero returns have maximum-norm radius at most seven. Orient the greatest drift east. Write P for a translating period and D > 0 for its eastward advance in columns. Let U be the total number of [useful replacements](../../) in D consecutive gaps between sufficiently distant last crossings. These are final writes in a gap that supply a nonzero first read after the next crossing. Counting reads fed by previous gaps gives the same period total.

The following are **upper bounds** under this assumption.

    12U + 374D ≤ 11P,       48U + 458D ≤ 35P,       3U + 2D ≤ 2P.

At the [minimum permitted ratio](../../slab/entries20/) P = 82D the first inequality gives U ≤ 44D. The interval between this ceiling and the [required rate](../../) of 92D/13 remains open. For P/D ≥ 96 the elementary bound U ≤ 56D is stronger. All conclusions apply to powers of LRL with colours projected modulo three.

## Count a return at its westernmost column

At a nonzero read u of a site in column x, let v be the preceding departure from that site. Put

    q = x − min { x(t) : v ≤ t ≤ u },
    f = x − min { x(t) : t ≥ u }.

Write tⱼ for the final arrival from column j−1 to j. At either departure clock, the current gap is indexed by the minimum column from that clock onwards. This is x−f at u and x−max(q,f) at v. Therefore **q > f** exactly when the previous write comes from a strictly earlier gap. The read then counts once in U, even if the write survived multiple crossings.

Write Q for the count per period with **q < f**. At the cut immediately west of column j = x−q the two departures are in the same eastern excursion, with a visit to column j between them, endpoints included. This excursion returns west afterwards because f > q. Conversely, each such nonzero repeat in a completed excursion has q < f and identifies its cut uniquely. In particular, no event counted in Q can also be counted in U. The case q = f contributes to neither.

## Costs before the last entrance

Choose a sufficiently distant cut between columns j−1 and j. All paint and the head at the start of the quiet tail are strictly west. Denote the number of completed eastern excursions by Wⱼ. Let Qⱼ count nonzero repeats in those excursions whose intervening minimum column is j, and Aⱼ count westward arrivals into j from j+1 strictly before tⱼ.

The [two independent searches](bounds.csv) give

    Wⱼ + Aⱼ ≥ 29,          Wⱼ + Qⱼ ≥ 30,          Wⱼ + 4Qⱼ ≥ 35.

In the first inequality, Wⱼ + Aⱼ counts pairs of visits to column j before tⱼ. Each horizontal arrival there begins one such pair. Wⱼ come from the west and Aⱼ from the east. This improves the [earlier lower bound of 27](../../slab/links/#a-constraint-on-the-neighbouring-cut). The last two inequalities count excursions plus one or four units per qualifying repeat. For instance, a cut crossed west exactly twenty times requires at least ten such repeats. The three budgets are tested separately.

These are bounds on charges within the earlier excursions supplying the final one, including their own earlier suppliers. The totals over all completed excursions are at least as large.

### Summing the inequalities

Over one period the total number W of west steps satisfies P = 2D + 4W, by alternation of movement axes. Summing Wⱼ over D consecutive distant cuts gives W. Likewise the sum of Qⱼ gives Q. To justify these counts one may take mD consecutive distant cuts. First and last arrivals shift by a period for each advance of D columns. All assigned events at cut j occur between the first arrival in j and tⱼ. The difference from m whole periods is bounded independently of m. The finite preperiod eventually misses the sites concerned and the visit order at each phase stabilises, since any two phases coincide in space for at most one relative period offset. The same argument counts whole columns of reads, through the last departure from each column. Dividing by m gives the period totals. Thus

    Q ≥ max(0, 30D − W, (35D − W)/4).

The last term strengthens the lower bound on Q once 3W > 85D.

## Blank visits and paint left behind

In a sufficiently distant column j the total number of visits is

    Nⱼ = 2(Wⱼ + Wⱼ₊₁ + 1).

There are Wⱼ + 1 arrivals from the west and Wⱼ₊₁ from the east. Each arrival initiates a vertical pair. A pair starting and ending with the same horizontal heading has one right turn. A pair with opposite headings has zero or two.

A completed excursion has an even number of right turns in its first column. With one pair the headings are opposite. With more, the first pair is east to east, the last west to west, and the intervening pairs west to east. The final excursion has a first east-to-east pair and any further pairs are west to east. Hence the entire column has an **odd** number of right turns. Since Nⱼ is even, its number of left turns is also odd. Exactly the left turns toggle nonzero occupancy, so at least one site is left nonzero.

### A stronger zero count from the checkerboard

Let Zⱼ be the number of zero reads. In each checkerboard class the counts z, a, b of reads of colours zero, one and two satisfy z ≥ a ≥ b. This follows site by site from the order 0, 1, 2 on a blank column. Every vertical pair visits one cell in each class, so each class has the same total n = Nⱼ/2.

In either class 3z−n = (z−a)+(z−b) ≥ 0. The two deficits are congruent modulo three. Their sum cannot be one. If both are zero, both classes have exactly n/3 reads of colour one. That makes the total number of R turns even, contradicting the column parity. It follows that

    3Zⱼ ≥ Nⱼ + 2,       3Z ≥ P + 2D.

The three upper bounds follow by eliminating W, Q and Z using P = 2D+4W, U + Z + Q ≤ P and the bounds on Q. The fourfold penalty gives a further constraint on Q at low speeds even where the capacity of 56 is the better bound on U. [Lean](https://github.com/lcww1/turmite-lean/blob/964bc27b2e70287212ce7acc43303e9db2afc887/studies/radius-induction/Ceiling.lean) verifies the floor and pair identities, the zero-count implication, summation and arithmetic. Numeric costs, passage to periods and identification of the physical pairs remain external arguments.

## Reproducing the searches

Use Python 3 and a C++17 compiler. The default checks the [tables](counts.csv) and reruns the [controls](controls.csv) through cost 18. The full run uses several GB of memory. The programs run one search at a time.

    python3 -B verify.py
    python3 -B verify.py --full

These are finite external computations. Both adapt the [earlier component induction](../../slab/links/#how-the-components-carry-cost). An excursion begins heading east in column zero and ends on moving west out of it. Store groups of earlier excursions linked by actual nonzero first contacts. Add each supplying group's cost once when it first supplies the current excursion. Add the current excursion's own cost when storing its merged group, with the following accounting.

* Penalty zero charges one for each horizontal arrival in column zero, including the initial arrival.
* Penalty one or four charges one for the excursion plus the indicated penalty for every nonzero repeat in this excursion with a visit to column zero since the preceding departure. A first contact with an earlier group's nonzero colour is never such a repeat.

Every completed excursion has strictly positive cost, so each input group has strictly smaller cost than the merged one. At exit omit nonzero cells too far from any intervening head position since their latest write. A quiet walk cannot read those cells before writing them again. Retain the remaining colours, normalise heights by even shifts, and keep the least cost for identical sets. A group that has not yet been selected may still contain stale colours. A quiet walk does not read a stale nonzero. Choosing zero or an entire compatible group upon first contact covers the true walk in each case.

The final excursion pays only for supplying groups. The [six-column bound](../../../columns/) requires a site at offset five or six, so pre-place one group capable of providing that site in all possible even vertical alignments. Other groups are selected upon first contact. All terminal branches exited west or violated the cap. An infinite branch would eventually exhaust its finite number of group selections and trigger a step guard, which aborts the run. The maximum terminal depth is below 18 and the latest terminal query precedes the six-column deadline of 993. No exhaustion claim is made beyond the tested budgets.

[derive.cpp](derive.cpp) restores the current tape on backtracking and checks the latest visit to column zero against each preceding departure. [review.cpp](review.cpp) restarts from the entrance upon each new placement, skips previously charged departures, and scans the intervening path. Both compare full keys after hash collisions. The two arguments are the total budget and the penalty.

In [counts.csv](counts.csv), phase s stores groups at the given cost and phase t tests the final excursion grouped by the pre-placed supplier's cost with the full budget. Calls count search invocations, stops count radius violations, and over counts rejected charges. During storage, exits count returns using the exact budget and cheaper returns may occur. Sets and placements count new groups and indexed sites in phase s, eligible suppliers and alignments in phase t. Clocks start at zero on entry. The terminal check requires exits plus stops to equal calls at each level.
