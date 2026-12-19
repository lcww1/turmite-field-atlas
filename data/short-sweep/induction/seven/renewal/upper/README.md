# How fast can LRL replace useful paint?

**An eventual radius-seven cap is still open.** Long-lived writes alone cannot supply successive crossings fast enough. A translating tail needs at least 92/13 useful writes per column. **At most six per column can survive five or more final entrances.** Hence at least 14/13 per column, or at least 7/46 of all useful writes, must be read after just one to four entrances.

Use a finite seed and suppose all sufficiently late nonzero first returns have maximum-norm radius at most seven. Rotate a direction of greatest drift to the east. Write P for a period of the resulting translating tail and D for its advance in columns. For LRLLRL and other powers apply the tests to colours reduced modulo three.

The [replacement accounting](../) uses the arrival time tᵢ of the last eastward entrance into column i. Gap i runs from tᵢ up to but excluding tᵢ₊₁. A write counts once if it supplies a nonzero first read in a later gap. Its **lifetime** is the number of last entrances it crosses before that read. A later write at the same site starts a new count. Let U be the number of useful writes per period.

## Why long-lived writes fall short

1. At a nonzero return in column x let m be the minimum column from the preceding departure through the read and k the minimum column from the read onwards. Put q = x−m and f = x−k. The read occurs in gap k. The earlier write occurred in the gap indexed by min(m,k). Thus the lifetime is q−f when positive, and otherwise this return does not contribute to U. The cap gives q ≤ 7.
2. A lifetime of five or more requires m ≤ x−5 and k ≥ x−2. Every such write in column x has already occurred by tₓ₋₄. Its site remains untouched from tₓ₋₄ through the departure immediately before tₓ₋₂. Two such writes cannot be at the same site, since their intervals overlap.
3. At the last entrance into x−2 the [six-column condition](../../columns/) requires earlier paint at x+3 or farther east. Its write must follow the pre-entry visit to x−5 just before tₓ₋₄. Accordingly the intervening path crosses column x and takes a vertical step there. Both rows p and p+1 of that step are forbidden to the untouched sites.
4. All those sites must be within seven of **both** visited rows. Their possible rows are p−6 through p−1 and p+2 through p+7. They also have pairwise distance at most seven, since the earlier first read lies in the trip ending at the later one. If they lie on just one side there are at most six. Otherwise remove the two forbidden rows and the remaining span is at most five. This proves the six-site limit.

In a periodic tail the cuts and first-return histories translate by D columns after P moves once clear of the finite preperiod. A fixed pair of phases can coincide at at most one relative period offset, so the sequence of previous visits and the old colours stabilise. Count D consecutive complete columns, or take mD columns and divide by m. The endpoint corrections in the latter count are bounded since each link spans at most seven entrances and each phase has a fixed return lag. Thus the number L of long-lived replacements per period satisfies L ≤ 6D. The earlier 13U ≥ 92D gives

    13(U−L) ≥ 14D,       46(U−L) ≥ 7U.

[Lean's lifetime proof](https://github.com/lcww1/turmite-lean/blob/c04afa13fc5f8e907878cbaa4b2f49c402aeba80/studies/radius-induction/Lifetime.lean) verifies the common interval, the intervening vertical pair, the bound on distinct read clocks and the final arithmetic. The numerical premise about deep reuse and the period summation are separate.

## What remains possible?

* **Total rate.** [The strengthened return count](short/charges/) gives 12U + 398D ≤ 11P. At P = 82D this gives U ≤ 42D, still well above 92D/13. The general bound U ≤ 56D also applies. The two numbers 6 and 42 concern different populations.
* **Active sites.** [The fifteen-site search](stock/) rules out even one sufficiently distant entrance with only fifteen active sites. At least sixteen are needed. This concerns the number used in the entire future. It does not require sixteen replacements at each transition.
* **One gap.** [Paired tests](limits/) bound useful supply in terms of consumption. With sixteen active sites, consuming at most six permits at most seven replacements. A [prepared example](limits/witness/) replaces eight of sixteen in one gap and later violates the cap. Its two crossings are provisional. The example is a check of the local mechanism only.
* **Earlier visits.** Before tᵢ, at least [sixteen excursions](early/) into i+1 and nine into i+2 must have returned. There must also have been at least [29 vertical pairs of visits](charges/) in column i. These costs overlap.
* **Space for surviving writes.** A gap with [85 westward returns](strips/PAIRS.md) to its starting column cannot carry any untouched site. Independently of the cap, a translating tail needs [transverse span](strips/) at least seven on axis and at least eight off axis in the coordinate y−(E/D)x for drift (D,E).

With the new stock floor, the [36-site estimate](../pressure/#at-most-36-untouched-sites-after-a-gap-reaching-offset-six) also shortens the varying-stock window from 379 to **366 gaps**. If supplies are always at most seven, one of the first two gaps leaves stock at most 43. Each subsequent prefix selected by the [13-gap test](../) loses at least one. A further 28 such blocks bring stock below 16, and 2 + 28·13 = 366.

To close the obstruction one must bound the combined output including **short-lived writes**. The [new deadline checks](short/) force a write lasting one or two entrances in every pair of gaps. At constant stock 16 they raise the [earlier estimate](limits/#how-many-supplies-must-be-used-within-two-gaps) for writes lasting one or two entrances from 34D/13 to **59D/13**. If also 13U = 92D then at least 31D/13 last exactly two. The remaining question is whether these fast replacements can come from compatible successive excursions while maintaining every required earlier colour.

## Check the results

Run `python3 -B verify.py` for the complete receipt checks and selected small replays. Use `python3 -B verify.py --full --jobs 4` to rerun the component searches, the strip tests, the paired searches and both full stock trees. The full computation is expensive. Each subdirectory documents separate checks. The [formal checks](https://github.com/lcww1/turmite-lean/tree/c04afa13fc5f8e907878cbaa4b2f49c402aeba80/studies/radius-induction/) do not import the external programs as oracles.
