# Width and speed in an oblique strip

Consider eventual confinement on a finitely painted square lattice, with any initial heading. The word is mixed and each old colour selects the turn before the cell advances. These tests use no time, period or displacement cutoff. They leave recurrence, unbounded nonzero read ages and confinement in wider strips open.

Rotate by a multiple of 90° so the strip has normal coordinate

    h = A x ± B y,                  0 < A ≤ B.

Write W for the difference of the bounding levels, with no +1. For rational directions take coprime positive integers A,B. Put δ = gcd(2,A+B).

**For each of the nine words and its exact powers, eventual confinement requires**

    W ≥ 2B + 2m A − δ.

Here m = 4 for LRL and LRRRL and m = 3 for the other seven words. For irrational A/B the same inequality holds with δ = 0 and any scale. Axis-parallel strips are outside this result.

A separate bound applies to every mixed word. For a translating tail with displacement v having both coordinates nonzero, put g = gcd(|vx|,|vy|), so the absolute drift components in the rotated frame are gB and gA. With a letters L and b letters R per word, n = a+b, put

    β = (2n/a − 1)(2n/b − 1) = 1 + 2n²/(ab).

Then the period satisfies **P/g ≤ C(word) A β^(W/(4A))**. At fixed slope the width must increase at least logarithmically in P/g. For LLLRR, β = 28/3. The program below gives explicit integer bounds without an unspecified constant.

## How the cone bound works

We adapt the [finite incidence argument](../local/PROOFS.md) to the entire visit history of a site, including future visits, working from each side of a strip. We retain the two checkerboard classes separately.

A mixed walk cannot stay in a finite set. Otherwise among the sites visited infinitely often choose one maximal in x+y. Its neighbours to the north and east are used only finitely often. Eventually every visit there uses the south and west edges. At each fixed site the incoming axis is fixed because axes and checkerboard colour both alternate. Thus those visits require the same turn, contradicting the mixed word. Within an oblique strip one longitudinal direction must be unbounded. Choose it to be increasing x by a further half turn if necessary.

At a site call the horizontal and vertical edges increasing h outward, and the other two inward. Exactly one of L,R uses one outward and one inward edge. Call it the bad letter c. The other uses either two outward or two inward edges. This follows by trying the two possible incoming headings on the fixed incoming axis. The bad letter alternates between neighbouring sites and is unchanged when both outward signs reverse.

Let B_c(q) be the longest prefix of the blank site's repeated word containing at most q copies of c. Suppose the outward horizontal and vertical edge counts are at most I and J. Each bad turn consumes one such incidence, so the site has at most K = B_c(I+J) departures. This already rules out infinitely many departures there. Among these departures at most K−I−J use the good letter, since that is the total number in the full allowed prefix. Every inward horizontal incidence uses either a good turn or a bad turn paired with an outward vertical incidence. Thus the inward horizontal count is at most K−I and the inward vertical count at most K−J.

Apply this recursion at depth d below the upper boundary. The outward neighbours have depths d−A and d−B and opposite bad letter. Use their respective inward horizontal and vertical bounds for I and J, with zero outside. This gives the function one_side in [oblique.py](oblique.py). Repeat from the lower boundary, taking the smaller of the two site bounds. The computation uses only neighbours within 1+W/A steps. For all sufficiently large x every site involved started blank and was never approached outside the strip, since the initial paint and the prefix before confinement have finite support. There are no missing endpoints there. Each incoming and outgoing incidence counts a physical move. The induction from the boundary handles the infinite future without assuming transience. Now each distant column contains only finitely many sites in the strip, each used finitely often. Since x is unbounded above, x must tend to +∞.

For a simpler bound let F_c(j) denote K for A=B=1 at depth j, and E_c(j) either inward edge bound there. Start with E_c(−1)=0. Then

    F_c(j) = B_c(2 E_other(j−1)),
    E_c(j) = F_c(j) − E_other(j−1).

These are nondecreasing in j. The three expressions K, K−I and K−J are nondecreasing in each argument because B_c(q+1) ≥ B_c(q)+1. Since both outward steps have size at least A, a site at distance d from its nearer side, measured in h, has at most F_c(floor(d/A)) departures. This version works unchanged for real slopes.

## A compulsory interior site in every distant column

Use the [fresh half-plane returns](../returns/) for the first k entries across each sufficiently distant vertical cut. Since x tends to +∞, the walk makes at least k+1 eastward entries into a distant column from the left and at least k westward entries into it from the right. Thus at least 2k+1 departures have horizontal incoming axis. Each arrival from a different column is followed by exactly one vertical step and then a horizontal step leaving the column. The number with vertical incoming axis equals the number with horizontal incoming axis. Consequently **each bad letter class has at least 2k+1 departures per distant column**.

| Word | k used | Class c | m | F_c(0), …, F_c(m−1) | Outside capacity |
|---|---:|:---:|---:|---|---:|
| LRL | 14 | R | 4 | 1, 1, 13, 13 | 28 |
| LRR | 14 | L | 3 | 0, 6, 6 | 12 |
| LRLL | 14 | L | 3 | 0, 3, 3 | 6 |
| LRRR | 14 | L | 3 | 0, 8, 8 | 16 |
| LLLRR | 26 | L | 3 | 0, 10, 10 | 20 |
| LLRRL | 21 | L | 3 | 0, 6, 6 | 12 |
| LRRLL | 14 | L | 3 | 0, 4, 4 | 8 |
| LLRRR | 18 | L | 3 | 0, 10, 10 | 20 |
| LRRRL | 14 | R | 4 | 1, 1, 13, 13 | 28 |

Down one column the sites of class c are 2B apart in h. In the band at distance strictly less than mA from one side the successive possible depths, starting with the deepest, therefore have indices at most m−1, m−3, and so on. Twice the sum of the corresponding F values bounds the contribution from both outside bands together. The last column is below 2k+1 in every case. In fact k=14 suffices throughout this step. At least one site of the chosen class in every distant column lies at distance ≥ mA from **both** sides.

All sites of that class in one column have the same h modulo 2B. On moving one column to the right the residue increases by A+B modulo 2B, since the class switches row parity. For coprime integer A,B the residues fill a full coset with spacing δ = gcd(A+B,2B) = gcd(A+B,2). Any closed interval meeting all these residues has length at least 2B−δ. For irrational A/B the rotation is dense and the required length is 2B. Applying this to the interior interval of length W−2mA proves the inequality. Passing to exact powers preserves every move after reducing colours modulo the root length.

## Exact column tests and period bounds

For rational slopes use as boundaries the least and greatest levels attained arbitrarily far along the strip, subtracting the lower one to label them 0 and W. If δ=2, h parity determines the class. Both boundary levels must have bad letter opposite the first turn, since there are no outward incidences there. This requires W even and fixes which class has even h. When δ=1 the two classes occur along every lattice level.

Let r be the residue of the L class in a column. Sum the smaller of the two one-sided site bounds for L over levels congruent to r modulo 2B. Do likewise for R over levels congruent to r+B. Denote the lesser of the two sums by Q(r). Both class counts in this column must be equal, so each is bounded by Q(r). A residue with Q(r) < 2k+1 excludes this coset. The checks do not require translation.

For a translating tail, P is even since successive movement axes alternate and repeat at shift P. Thus g(A+B) is even and a block of gB successive columns covers each admissible residue gδ/2 times. Far enough ahead, the total number of departures in this block is exactly P. Indeed for each of the P phases, its translated copies have x coordinates in a progression with step gB, so exactly one is in the block. Therefore

    P/g ≤ δ Σ_r Q(r).

This is strip_cap in the script. The default k=0 requires no fresh-entry theorem. For example LLLRR with exact diagonal width 8 would have P/g ≤ 448. [The table](oblique.csv) reports the first integer W surviving the necessary tests at selected slopes using the stated k values. A surviving width need not occur, and separate tests of narrow diagonal strips can be stronger.

For the asymptotic estimate, if c occurs t times per word then B_c(q) ≤ nq/t + n−1. Hence E_c(j) ≤ (2n/t−1) E_other(j−1) + n−1. Two successive levels multiply the linear coefficient by β. Summing a geometric series gives F_c(j) = O_word(β^(j/2)). In a block of gB columns every integer level occurs at g lattice sites by coprimality. At most 2A levels share any given nearer-side depth index j, and j ≤ W/(2A). Summing the site bounds gives the claimed P/g estimate.

## Reproduction

Run Python 3. The first command checks the depth inequalities and regenerates the width table. The second is an optional diagnostic against trace files from the highway atlas.

    python3 -B oblique.py
    python3 -B controls.py /path/to/turmite-highway-atlas

With the [atlas at 8eb5a51](https://github.com/lcww1/turmite-highway-atlas/tree/8eb5a511687b1a2b02e5ffa80e58524a11a76208/data/traces), 735 diagonal and 137 other oblique periods satisfy the independent k=0 upper bound. The diagnostic skips 47 axial periods. It reads one file per stored trace and checks the period and width. It does not verify the underlying highway certificates. Neither the numerical tests nor these mathematical arguments have been checked in Lean.

An [independent face-based bound](SPEED.md) uses the five phases of LLLRR and does not need the fresh half-plane computations.
