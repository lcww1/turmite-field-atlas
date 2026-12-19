# What does one gap need to supply the next entrance?

Assume a translating LRL tail with positive eastward drift and all sufficiently late nonzero returns of maximum-norm radius at most seven. Let tᵢ be the final eastward arrival in column i. Use sufficiently distant columns beyond the initial head and finite seed. Gap i runs from tᵢ inclusive to tᵢ₊₁ exclusive. Use offsets d = x − i during this gap.

Write Sᵢ for the sites whose first read at or after tᵢ has nonzero colour. Each has 0 ≤ d ≤ 6. Write Cᵢ for the number of these sites first read **in the gap**, Wᵢ for the sum of their offsets, mᵢ for the largest such offset and Hᵢ for the greatest offset reached in the gap. At least one of the Cᵢ sites has offset zero, since otherwise two initial L turns would send the head back west.

Write cᵢ(k) for the number of consumed sites with d ≥ k. Write Bᵢ for the number of sites in Sᵢ₊₁ whose immediately preceding write was made during gap i. In particular a consumed site can be supplied again if it is rewritten.

For j = 6 or 7, count in nⱼ all sites in column i+j that the gap writes, leaves nonzero and keeps within distance seven of every subsequent head position from their last write through tᵢ₊₁. A site counts even if the ant never reads it again. These counts include every new contribution to Sᵢ₊₁ in its two highest columns.

The following restrictions hold **in each gap**.

| Condition | Necessary consumption in the gap |
|---|---|
| Any gap | Wᵢ ≥ n₆ + 2 n₇ |
| Hᵢ ≥ 5 | mᵢ ≥ 1 |
| Hᵢ ≥ 6 | cᵢ(2) ≥ 2 and Wᵢ ≥ 5 |
| Hᵢ ≥ 7 | mᵢ ≥ 3 and Wᵢ ≥ 9 |
| n₆ + 2 n₇ ≥ 3 | cᵢ(1) ≥ 4 |
| n₇ ≥ 3 | cᵢ(2) ≥ 3 |
| n₇ ≥ 5 | cᵢ(2) ≥ 5 |

For example, a gap leaving four such sites at offset six and five at offset seven must consume sites with offsets summing to at least 14. Sites saved across the whole gap contribute nothing to Wᵢ.

The [six-column condition](../../columns/) gives Hᵢ ≥ 6 or Hᵢ₋₁ ≥ 7. Thus every two adjacent gaps have combined W at least five. Over a cycle advancing D columns we have 2 Σ Wᵢ ≥ 9D. Pair each gap with H ≤ 5 with the preceding gap, which contributes at least nine. These pairs are disjoint, and every unpaired gap contributes at least five. The argument works on the cycle including the wraparound.

## At most 36 untouched sites after a gap reaching offset six

Let Rᵢ = |Sᵢ| − Cᵢ count the old sites that pass untouched through gap i. **If Hᵢ ≥ 6 then Rᵢ ≤ 36**, and hence |Sᵢ₊₁| ≤ 36 + Bᵢ.

These sites have offsets 1 through 6. Each will have a nonzero read after the gap, so its radius-seven square contains every head position during the gap. Let r be the number of rows from the lowest to the highest untouched site inclusive, assuming at least one such site. The first read of the earlier of any two lies in the tested history of the later one. Thus r ≤ 8.

When Hᵢ ≥ 6, the first eastward arrival at each offset 1 through 6 is followed by a vertical step. Both ends of that step are visited in the gap, since the head must still come back to offset zero before the final eastward crossing into offset one. They therefore cannot be untouched sites.

* For r ≤ 6 there are at most six untouched sites per column immediately.
* For r = 7 the gap can use at most one extra row above the seven and one below, by intersection of the extreme sites' radius-seven squares. Each vertical pair therefore occupies at least one of the seven rows in its column.
* For r = 8 the entire gap stays within those rows. Each vertical pair takes two positions in its column.

This leaves at most six untouched sites per column in all cases, giving 36 altogether. Since at least one gap of every adjacent pair reaches offset six, every two consecutive gaps with B ≤ 7 include an entrance at their end or between them with at most 43 active sites.

## Seven gaps and their surviving sites

Number seven consecutive sufficiently late gaps 0 through 6, translating the coordinates accordingly. A consumption in gap i with i+d ≥ 7 must use a write from an earlier gap in this block. Otherwise the position just before the first entrance is at least eight columns away. That earlier supply counts once in the B total, and its consumption prevents it from also surviving to S₇. A subsequent write at the same site is a separate supply. Every site of S₇ also needs a write in this block by the same distance argument.

At least one of gaps 5 and 6 has H ≥ 6. This forces at least two such internal consumptions by cᵢ(2) ≥ 2. All sites of S₀ lie in columns 0 through 6 and must be consumed by the end of the block. Thus **every seven gaps consume at least 17 sites** and Σ Bᵢ ≥ |S₇| + 2.

If |S₇| ≥ 45, **at least five supplies are consumed inside the block**, so Σ Bᵢ ≥ |S₇| + 5. In particular, if every Bᵢ ≤ 7 then |S₇| ≤ 44.

To see this, the first five columns of S₇ contain at most 40 sites since each column contains at most eight. The remaining five or more sites lie in columns 12 and 13. Their preceding writes were made in gaps 5 or 6. In fact, before the last entrance into column 5 the head was at column 4, too far west to retain either. A write at column 13 must even be in gap 6. Split by T = n₆ + 2 n₇ for gap 6.

* If T ≥ 3, gap 6 consumes at least four sites at offsets ≥ 1. Also H₅ ≥ 6 or H₄ ≥ 7. Therefore c₅(2) ≥ 2 or m₄ ≥ 3, giving at least one more.
* If T is one or two, gap 6 can supply at most two of the five sites, and H₆ ≥ 6 forces at least two internal consumptions. Gap 5 must supply at least three sites at its offset seven, forcing at least three more internal consumptions there.
* If T is zero, gap 5 must supply all five at its offset seven, so it consumes at least five at offsets ≥ 2.

## A local inequality for the fifteen sites

Put sᵢ = |Sᵢ| and Fᵢ = Σ(d−4) over Sᵢ. Each of the sᵢ−Cᵢ surviving sites loses one offset. The consumed sites remove Wᵢ−4Cᵢ. Every remaining member of Sᵢ₊₁ must have had a write in the gap, since its first nonzero read after tᵢ₊₁ would otherwise already qualify it for Sᵢ. The positive contributions of these new writes to Fᵢ₊₁ are bounded by n₆ + 2 n₇. Write Lᵢ for the sum of 4−d′ over new contributions with offset d′ < 4 at the next entrance. Thus

    Fᵢ₊₁ − Fᵢ ≤ 5 Cᵢ − sᵢ − Lᵢ.

For a run of gaps [a,b), this gives

    5 Σ Cᵢ ≥ Σ sᵢ + Σ Lᵢ + Fᵦ − Fₐ.

Thus a proposed replenishment must account for where its sites lie even when enough old sites are consumed overall. For example, if exactly fifteen sites are reused at an entrance and only two are consumed in the gap, F must drop by at least five. Extra new sites in the four lowest columns increase the required drop further. The conditions leave open whether a walk can keep replenishing its sites.

## Consequence for finite blocks

Any n consecutive sufficiently late gaps consume **at least 3n−11 sites**, counting a renewed site separately in each gap. For n ≤ 5 this follows from Cᵢ ≥ 1. At n = 6 it requires seven consumptions. In any adjacent pair at least one gap has H ≥ 6 and W ≥ 5, so that gap consumes at least two sites including a site of offset zero.

Now take a block [a,b) of n ≥ 7 gaps. Use the [old-site bounds](../../) sᵢ ≥ 15 and at least six columns including zero. Each column contains at most eight old sites. This follows by applying the radius condition to the later first read of any two such sites. The block inequality gives

    5 Σ Cᵢ ≥ (sₐ − Fₐ) + 15(n−1)
               + Fᵦ + Σ Lᵢ + Σ_{a<i<b} (sᵢ − 15).

At the start, sₐ − Fₐ = Σ(5−d) ≥ 3. The required columns contribute at least 5+3+2+1 among offsets zero through four. Offset six can subtract at most eight.

Every site in Sᵦ has its preceding write in the block. A site at offset d ≥ 0 there would be at least eight columns from the position just before tₐ if its write were earlier. A negative term d−4 in Fᵦ is partly or wholly offset by the L at its creation. If the site survived h transitions since its first entrance as an old site for this particular write, its initial offset was d+h. The remaining loss is at most min(h,4−d).

For each r from 1 to 4 let kᵣ count sites at b with h ≥ r and d ≤ 4−r. Then Fᵦ + Σ Lᵢ ≥ −Σ kᵣ. At the entrance b−r these kᵣ sites were among the old sites in offsets r through four. Since six columns must be represented, at least r+1 other old sites occur there. Thus

    kᵣ − (s_{b−r} − 15) ≤ 14−r.

For r = 4 the loss is at most eight, since d must be zero. The four losses therefore total at most 13 + 12 + 11 + 8 = 44. This gives 5 Σ Cᵢ ≥ 15n−56. Integrality gives the stated lower bound.

## Exhaustion and replay

Translate the first crossing to (−1,0) → (0,0). As in the [half-plane tests](../../), first queries branch over all three entry colours when a nonzero is possible. Otherwise only zero is tried. Occupancy at the first entrance must satisfy the right-face parity equations on queried cells. At a first nonzero read of an old site the cost for W is x and the cost for c(k) is one if x ≥ k, zero otherwise. Repeats evolve modulo three. A known nonzero after leaving its radius-seven square terminates the branch.

Each eastward arrival at x = 1 is a candidate for the **second** last entrance. Try every candidate that would violate the tested inequality. Continue there in a separate tree with x ≥ 1, lifting the first-stage cost or column restriction. All prior assignments, departure histories and parity constraints persist. Also continue the original tree with x ≥ 0 so the candidate may be passed over. Either an exit below the applicable lower bound, a stale nonzero or a parity contradiction closes each branch. There is no prescribed deadline for accepting a candidate. Hitting an implementation guard is an error.

| Mode | First-stage restriction | Candidate test |
|---|---|---|
| −1, −2, −3 | m < 1, 2, 3 respectively | H ≥ 5, 6, 7 respectively |
| 4, 8 | W ≤ 4, 8 respectively | H ≥ 6, 7 respectively |
| 9 | c(1) ≤ 3 | n₆ + 2 n₇ ≥ 3 |
| 10 | c(2) ≤ 1 | H ≥ 6 |
| 11 | c(2) ≤ 2 | n₇ ≥ 3 |
| 12 | c(2) ≤ 4 | n₇ ≥ 5 |
| 23 | W ≤ 23 | n₆ + 2 n₇ > W |

In each output column there are at most eight eligible sites. The earlier of two last writes was still within distance seven at the later write. Thus a violation of the weighted inequality necessarily has W ≤ 23. The first-stage restrictions apply only through the departure immediately before the candidate. Unqueried sites can have arbitrary initial colours.

[lines.cpp](lines.cpp) tracks last visits to lines at distance eight and maintains a forest of XOR equations. [steps.cpp](steps.cpp) tracks outward crossings with counters and maintains explicit lists of potential labels. Both use C++17, independently track the proposed gap and agree on [every counter](counts.csv). The computations are external to Lean. In the CSV, extra branches count two per three-way choice. Exits, stale reads and parity conflicts across both stages sum to the extra branches plus one plus the number of proposed second entrances. The largest clock for the second stage is relative to its own entrance.

Run the small checks or repeat all ten tests in both implementations with Python 3 and a C++17 compiler.

    python3 -B verify.py
    python3 -B verify.py --full
