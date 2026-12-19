# How much of a short block can come from its own writes?

Assume a finite-seed LRL trajectory with all sufficiently late nonzero returns confined to radius seven in maximum norm. Rotate the resulting translating tail to drift east. Use sufficiently late last eastward entrances tᵢ and the [gap accounting](../../../). The conclusions also apply to LRLLRL by reducing colours modulo three.

Let Eₙ(i) count distinct sites already nonzero at tᵢ which are first queried in the next n gaps, from tᵢ inclusive to tᵢ₊ₙ exclusive. Let Rᵢ(q) count useful **last** writes in gap i whose next read is in gap i+q. The [calculation](counts.csv) gives the following lower bounds.

| Block | Eₙ(i) at least | Additional hypothesis |
|---|---:|---|
| Two gaps | 9 | None |
| Two gaps | 12 | Sᵢ = 16 |
| Three gaps | 12 | None |
| Four gaps or more | 13 | None |

## Upper bounds on short lifetimes

In the sum of individual gap counts C, each charged first contact in a gap either uses a colour already present at the initial entrance or follows a previous gap's last write inside the block. A site first read as zero still contributes later if a subsequent gap uses its new nonzero paint. Tracking writes individually gives

    Rᵢ(1) = Cᵢ + Cᵢ₊₁ − E₂(i),
    Rᵢ(1) + Rᵢ₊₁(1) + Rᵢ(2) = Cᵢ + Cᵢ₊₁ + Cᵢ₊₂ − E₃(i).

For n gaps, subtract Eₙ(i) from the sum of C to count every useful write and its read both lying inside the block. Summing over a period of advance D, each write of lifetime q < n is counted n−q times, including multiplicity if D is small. With L_q the periodic total for lifetime q, U = Σ Cᵢ, and N₁₆ the number of entrances at stock 16, we obtain

    L₁ ≤ 2U − 9D − 3N₁₆,
    2L₁ + L₂ ≤ 3U − 12D,
    3L₁ + 2L₂ + L₃ ≤ 4U − 13D.

**At any entrance with sixteen active sites, at most four supplies from the preceding gap can last three or more entrances.** Indeed they are still active at this entrance and untouched in its next two gaps, so they are among the Sᵢ − E₂(i) ≤ 4 remaining sites. This limits long supplies directly, even if stocks at nearby entrances differ.

If the mean stock is at most 16, every stock is exactly 16 by the lower bound. Summing the four-site limit over a period and using U ≥ 92D/13 gives

    L₁ + L₂ ≥ U − 4D ≥ 40D/13,
    (L₁ + L₂)/U ≥ 10/23.

This strengthens the [earlier short-supply bound](../../) of 34D/13. Also L₁ ≤ 2U − 12D, hence L₂ ≥ 8D − U. For example at U/D = 92/13 the two-entrance count alone must be at least 12D/13. These conclusions at stock sixteen leave the general radius-seven question open.

## Exact restrictions when Cᵢ is one or two

[Eleven candidate gaps](pairs.csv) survive a smaller independent test with only the entry parity equations. Each read word gives the old colours in order, including repeats. Translate the initial entrance to (0,0) heading east. Columns 1 and 2 list the nonzero last writes there as row=colour. A possible write in column x can last at most x entrances because the walk stays at or east of column q after entrance q. The final field gives every next two-read prefix passing parity and staying in the new half-plane. These sets can include unrealizable paths.

* When Cᵢ = 1, the words 01 and 10 supply nothing. The only other word, 010002, ends at (1,1) with two candidates in column one. The next two reads must be 12. The first uses a replacement immediately, and a second replacement can only be consumed in this same gap.
* When Cᵢ = 2, only **21000210002100** has a candidate surviving a second entrance. Its last writes eligible for two entrances are at (2,0) and (2,1), both of colour 1. It ends at (1,−1), where the next pair must be 10 or 12. A left turn there would meet colour 2 at (1,0) and immediately leave west.
* Thus when Cᵢ ≤ 2, Rᵢ(2) ≤ 2 and Rᵢ(q) = 0 for q ≥ 3. Only the displayed exceptional word can supply more than two useful writes in total.

The [small checker](pairs.py) branches on initial colours at first contact, recomputing parity by graph traversal. It charges only nonzero first contacts. It checks each eastward arrival at x = 1 as a possible final entrance and continues looking for later ones. It drops the radius test, so it covers every quiet possibility. The two new turns must be opposite to stay east of x = 0. The checker raises an error if the gap search reaches its guard or finds a candidate in any column beyond two.

The short lifetimes give a stronger consequence for light consumption. If Cᵢ ≤ 2 then

    E₂(i) = Sᵢ − Sᵢ₊₁ + Cᵢ₊₁ + Rᵢ(2),
    E₃(i) = Sᵢ − Sᵢ₊₁ + E₂(i+1).

Indeed all Bᵢ supplies are consumed in these next two gaps and Sᵢ₊₁ = Sᵢ − Cᵢ + Bᵢ. If also Sᵢ = 16, then **E₂(i+1) ≥ Sᵢ₊₁ − 4 ≥ 12**. Furthermore Cᵢ₊₁ ≥ Sᵢ₊₁ − 4 − Rᵢ(2), hence at least 12 except in the exceptional word, where it is at least 10. For Cᵢ = 1 the stock floor requires Bᵢ ≥ 1, so the 010002 case is forced.

## Why the block search covers the true entrances

For each receipt, write k for the tested contact cap, n for the number of gaps and s for the stock cap. We exclude Eₙ(i) ≤ k with 16 ≤ Sᵢ ≤ s. The upper limit 56 covers every possible stock. The [sixteen-site bound](../../stock/) counts actual later contacts.

1. Start with the eastward step from (−1,0) into (0,0) and follow paths in x ≥ 0. Each first contact may read any colour satisfying the [entry parity constraints](../../../../../six/) and radius test. Charge one if that colour is nonzero. A repeat uses the last written colour, without a charge. A nonzero read is forbidden after any position more than seven from that site since its last write. For a first contact include the point (−1,0) and every position since arrival. In particular all charged sites have 0 ≤ x ≤ 6 and |y| ≤ 7.
2. Before the charge count exceeds k, test each eastward arrival at x = n as a proposed tᵢ₊ₙ. Also keep searching independently for a later crossing. At a genuine proposal, for each j from 0 through n−2, a visit to column j+7 must occur after the last visit to column j−1 in this prefix. For j = 0 use the pre-entry point. Indeed the [two-gap peak condition](../../../) supplies that visit between the final entrances at j and j+2. Comparing just the last visits through the entire prefix is a necessary, possibly weaker, test.
3. Add to the charges so far the number of untouched sites in columns n through 6 and rows −7 through 7 still within seven of all previous positions. This overestimates Sᵢ since every later charge is among these sites. Reject the proposed entrance if the sum is below 16.
4. Retain all colours, parity constraints and departure times. Continue the proposal with x ≥ n and at most s total charges since the original entrance. On reaching x = 21, all possible charges have already occurred. Any later nonzero first contact from the initial stock would be in x ≤ 6 and would violate the radius bound. A translating tail eventually reaches this depth. Both programs abort if the charge count there is at least sixteen, or if any clock or panel guard is hit.

[lines.cpp](lines.cpp) uses the last visits to lines at distance eight and a forest with binary offsets. [epochs.cpp](epochs.cpp) counts outward steps through a site's square and maintains explicit parity components. Both adapt the earlier [supply checks](../../). The checks are external finite calculations. No endpoint is claimed attainable.

## Reproduction

Use Python 3 and a C++17 compiler. The default replays all eleven small-cost cases, checks the receipts and reruns five control searches in both implementations. The full command recomputes every numerical threshold twice.

    python3 -B verify.py
    python3 -B verify.py --full --jobs 4

The three counters are calls within the initial half-plane, proposals passing both tests, and calls within the proposed half-plane. The last two fields give maximum clocks relative to each stage's entrance. Both implementations agreed on every field. Both also passed address and undefined-behaviour sanitizer checks on the five controls.
