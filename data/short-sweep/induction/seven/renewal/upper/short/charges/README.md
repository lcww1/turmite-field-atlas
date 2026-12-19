# How often can a write last just one or two entrances?

Consider a translating LRL tail with all sufficiently late nonzero returns within radius seven. Start from finite paint and rotate the largest component of drift to the east. Write P for the period and D > 0 for its advance in columns. A gap i runs from the final eastward arrival tᵢ into column i up to but excluding tᵢ₊₁. Count a useful write once if the next read at its site is nonzero and in a later gap. If these gaps are i and i+ℓ, the write has lifetime ℓ. Write L₁ through L₇ for the counts per period and U for their sum. For powers of LRL count after reducing colours modulo three.

Three constraints address different features of rapid replacement.

* **Two entrances.** At most 24D writes last exactly two entrances. Longer writes and some one-entrance writes use the same capacity.
* **One entrance.** A gap of height zero supplies nothing and consumes at most two sites. If zero gaps alternate with productive gaps, at most D writes have odd lifetime, including all one-entrance writes. In that pattern, a mean active count of at most 17 would require at least 54D/13 two-entrance writes.
* **Total cost.** The new [cost search](bounds.csv) gives 12U + 398D ≤ 11P. At P = 82D it reduces the ceiling from 44D to 42D. This still leaves room above the [required 92D/13](../../../).

These are necessary conditions. They do not exclude replenishment by a suitable mixture of lifetimes.

## Counting the odd offsets

Fix a sufficiently distant physical column x. For every useful write there, let v be its departure and u its next nonzero read, and put

    q = x − min { x(t) : v ≤ t ≤ u },
    f = x − min { x(t) : t ≥ u }.

The [gap identity](../../charges/) puts its birth in gap x−q and its read in gap x−f. Consequently 0 ≤ f < q ≤ 7 and ℓ = q−f. At entrance tⱼ the site lies at offset x−j. This particular write is active at exactly the ℓ consecutive offsets f through q−1, in descending order. Each offset has capacity eight, since the first read of either of two active sites must stay within seven rows of the other until both are read. Two different writes at a single site cannot be active at the same entrance.

Count only offsets 1, 3 and 5. Every two-entrance write uses exactly one, and every one-entrance write read with f odd uses one as well. In general let F count writes with **both** f and ℓ odd. A length-ℓ interval uses ⌊ℓ/2⌋ odd offsets plus one precisely in that case. Summing over columns gives

    F + L₂ + L₃ + 2L₄ + 2L₅ + 3L₆ + 3L₇ ≤ 24D.

Thus the bound on L₂ can be tightened whenever some of the competing counts are known. The same argument at stride k, selecting d with d+1 divisible by k, gives

    Σ⌊ℓ/k⌋ Lℓ ≤ 8⌊7/k⌋ D.

In particular L₃ + L₄ + L₅ + 2L₆ + 2L₇ ≤ 16D, and L₄ + L₅ + L₆ + L₇ ≤ 8D. For lifetimes of five or more the [intervening vertical pair](../../) gives the stronger limit 6D.

For each per-period sum one may take mD complete distant columns, then divide by m. The last entrances recur after P steps for a shift of D columns. After the transient, the previous-visit offsets also recur, since any two phases can coincide at only one relative period difference. Only bounded endpoint corrections arise from the seven-entrance lifetime limit.

## Restrictions at the producing gap

Write Hᵢ for the greatest offset x−i reached in gap i, and Aᵢ and Bᵢ for the numbers of writes born there with lifetimes one and two respectively. Here Bᵢ counts only lifetime two. The six-column condition gives [Hᵢ ≥ 7 or Hᵢ₊₁ ≥ 6](../../../pressure/). All formulas below are unchanged if each height is clipped at seven.

For lifetime one, a site in column i+r needs 1 ≤ r ≤ 7, r ≤ Hᵢ and r−1 ≤ Hᵢ₊₁. It occupies one of the eight places in that column at tᵢ₊₁. Thus

    Aᵢ ≤ 8 min(7,Hᵢ,Hᵢ₊₁+1).

If Hᵢ₊₁ = 0 then Aᵢ ≤ 2, since the next gap consists of a single vertical pair before moving east. Let N₀ count zero-height gaps per period. The height disjunction means at most one of 7−Hᵢ and 6−Hᵢ₊₁ can be positive. Summing and writing z₊ = max(0,z) gives

    L₁ ≤ 56D − 8Σ[(7−Hᵢ)₊ + (6−Hᵢ)₊] − 6N₀.

For lifetime two, the possible birth offsets are 2 through min(7,Hᵢ,Hᵢ₊₂+2), giving b = max(0,min(7,Hᵢ,Hᵢ₊₂+2)−1) columns. The middle gap reaches min(b,Hᵢ₊₁) of these. In every reached column it visits a vertical pair, since the first arrival from the west must be followed by a vertical step before returning to the starting column. The two-entrance writes must survive this gap untouched. Both visited rows are forbidden and all surviving rows must be within seven of both. Deleting the two forbidden rows leaves at most six distinct rows by the [same compression argument](../../). In the remaining columns the upper bound is eight. Thus

    Bᵢ ≤ 8b − 2 min(b,Hᵢ₊₁).

Use this local bound together with the odd-offset inequality, taking the more restrictive one for the quantity under consideration.

## Alternating gaps

Every odd-lifetime write either ends in a zero-height gap or crosses an entrance between two consecutive positive-height gaps. Indeed its birth gap must have positive height, and a sequence alternating between positive and zero heights would reach a zero after an odd number of transitions. No two zero gaps are consecutive by the peak disjunction.

Let Sⱼ be the number of active sites at tⱼ. Charging each write of the second kind to one such entrance it crosses gives

    L₁ + L₃ + L₅ + L₇ ≤ 2N₀ + Σ Sⱼ,

where the sum is over j with Hⱼ₋₁ and Hⱼ both positive. There is no double counting at a site and an entrance because it holds at most one active write. In exact alternation this gives L₁ + L₃ + L₅ + L₇ ≤ D.

Now let S be the sum of **all** D active counts. The [lifetime identity](../../limits/#how-many-supplies-must-be-used-within-two-gaps) gives S = Σℓ Lℓ, so

    4U − S ≤ 3(L₁ + L₃ + L₅ + L₇) + 2L₂.

In exact alternation, 13U ≥ 92D and S ≤ 17D imply 26L₂ ≥ (368−221−39)D = 108D. This is the stated conditional lower bound. The mean stock hypothesis is not automatic. In fact each zero gap drops the stock by at least one and leaves at least sixteen active sites, so exact alternation requires mean stock at least 16½.

## The strengthened cost search

Use the [earlier cost construction](../../charges/#costs-before-the-last-entrance) with penalty one and raise the budget from 29 to 31. Across a sufficiently distant cut j, let Wⱼ count completed excursions to its east. Let Qⱼ count nonzero repeats within those excursions whose path since the preceding departure touched column j. Each such read has q < f because its excursion subsequently exits west. The minimum between departures assigns the read to a unique column. It cannot supply a later gap.

A group of completed excursions pays one per excursion and one per such repeat. Store disjoint groups by increasing cost, attaching prior groups on first contact and retaining the least cost of each normalised surviving tape. A charge for a repeat applies only when the earlier departure was in the current excursion. The terminal excursion pre-places one group capable of supplying column 5 or 6 by the [six-column condition](../../../../columns/). It pays for previously completed groups, with its own reads free. All terminal trials ended by an exit or a radius violation, with maximum depth 15 and clock 693, both below the earlier deadlines. Guards abort the run. The [31 storage levels and 31 terminal totals](counts.csv) therefore force Wⱼ + Qⱼ ≥ 32 before the last entrance.

Summing gives W + Q ≥ 32D, where P = 2D + 4W. The earlier [checkerboard bound](../../charges/#a-stronger-zero-count-from-the-checkerboard) gives 3Z ≥ P + 2D for zero reads Z. The disjoint counts U + Q + Z ≤ P give **12U + 398D ≤ 11P**. This improves the previous bound by 2D useful writes. It applies to the entire period, including all one- and two-entrance writes, and gives 42D at the minimum period ratio. At P/D ≥ 98 the elementary 56D ceiling is at least as strong.

## Reproduction

Run from this directory with Python 3 and a C++17 compiler. The default checks the packing identities, all clipped height triples, the archived counters, the previous library through level 29 and both programs on smaller controls. The full check reruns both searches sequentially. Allow several minutes per search and roughly 12 GiB of available memory.

    python3 -B verify.py
    python3 -B verify.py --full

The programs are the same [in-place forest](../../charges/derive.cpp) and [direct replay](../../charges/review.cpp) as in the previous work. Their output uses the [same counters](../../charges/#reproducing-the-searches), with the penalty fixed by the command instead of repeated as a leading column. The full searches are external computational evidence.
