# A quadratic duration criterion from final directional counts

The [new Lean proof](lean/TerminalLoad.lean) works for **any finite interval** of the physical LLRR walker. It does not require a return to the origin, any aligned pairs, estimates for the clipped balances, reflection or a bound on the fraction of the footprint already touched. It does require a bound on directional traffic to turn the estimate into a uniform quadratic law. Proving such a bound for arbitrarily late blank-start gaps remains open.

## What to count

Take a list L of m cells containing every site of departure in the interval. The final arrival may be outside. Write w for the larger of the number of distinct rows or columns represented in L. For a discovery gap take the entire known footprint at opening. In this case w is the longer bounding-box side, counting cells, because the walk traverses unit edges.

* Count east departures on x = 0 as X.
* Count vertical departures on y = −1 as V. Let K be the larger of its north and south counts. Thus 2K = V + |north − south|.
* On each column take the east and west counts, and on each row except y = −1 take north and south. East points inward at x ≤ 0, west at x > 0. North points inward at y < −1, south at y ≥ 0. Let Y sum **max(0, outward − inward)** on these lines, once per line, using the final raw counts.

Write H = X + K + Y. All quantities apply only to the interval in question. In the code, `twiceLoad` is 2H and `load` is the simpler upper bound X + V + Y. The target for a long gap of n moves is

$$wH \le m^2.$$

A narrow footprint leaves extra room. For example, on a footprint with w at most twice the square root of m, a bound H ≤ m√m / 2 suffices. The familiar linear test H ≤ m is stronger because w ≤ m. The 64-cell example below separates them.

## How the bound works

Let F be the sum of absolute final directional differences on all columns and rows including the return row. The sign convention and distance identity use ρ(x,y) = |x| + |y+1|. The signed sum of inward minus outward on the included lines is 2X + V + ρ(start) − ρ(end), by [the earlier distance calculation](https://github.com/lcww1/turmite-lean/blob/23949e62679c38ddfd8125df6734f2d72def29d6/TurmiteLean/Parity/OverflowDistance.lean). Changing those signed counts to absolute values adds 2Y. Restoring the omitted row adds 2M − V. Consequently

$$F = 2H + \rho(\mathrm{start}) - \rho(\mathrm{end}) \le 2H + m.$$

The [line potential estimate](https://github.com/lcww1/turmite-lean/blob/23949e62679c38ddfd8125df6734f2d72def29d6/TurmiteLean/Parity/PairedDepartureBudget.lean) gives n ≤ ΔΦ + wF. For each coordinate, moving the head changes the sum of distances to occupied coordinate lines by at most w times its displacement. The **sum** of the absolute coordinate displacements is at most m. Each integer distance below the final distance to the starting point requires a different departure site. Hence ΔΦ ≤ wm and the radial drop is also at most m. Combining gives

$$n \le w(2m+2H).$$

If wH ≤ m², then **n ≤ 4m²**. For n ≤ m the count H is automatically at most n. Each term X or V counts separate departures, and each outward surplus can draw on disjoint outward departures. In particular east at x = 0 points inward. Lean proves the sufficient inequality for F, the duration bound and both the linear and weighted implications. The direct physical replay also checks the equality for F.

If one proves the weighted condition above a fixed area, summing the resulting quadratic durations plus the discovery moves gives a cubic upper bound for the time to reach a specified area. That implication says nothing about the exact growth exponent. Nor does an estimate on final counts control the signed-pair budget on every subinterval, which remains a separate useful goal.

## From individual gaps to a quadratic clock

The [second file](lean/GapClock.lean) makes a different tradeoff. The two coordinate displacements are each at most w, even if the final arrival is new. The ant must leave every intermediate coordinate level. Consequently ΔΦ ≤ 2w² and the radial drop is at most 2w. Inserting these bounds in the same line estimate gives a charge

$$n \le F_m = w(4w + 2H).$$

In this formula Fₘ denotes the fee for gap m. It differs from the raw variation F above. Two applications are useful.

1. When w² ≤ 2m and H ≤ m, the original estimate gives n² ≤ 32m³. This holds under those two hypotheses by `compact_gap`. A finite exception to H ≤ m need not violate that duration bound.
2. Write c₀ = 0 for the very first departure and cₘ for the departure discovering site m+1. Thus cₘ = cₘ₋₁ + 1 + nₘ. For a prefix of M completed gaps, charge Fₘ **only when nₘ > m**. Call the sum of these fees $S_M$. Each shorter interval costs at most m. Summing the looser bound nₘ ≤ m + charged fee gives

$$2c_M \le M^2+3M+2S_M.$$

In particular **$S_M$ ≤ 2M² implies $c_M$ ≤ 4M²**. The inequality is proved for any such decomposition with the specified list sizes, coverage of the intervening departures, initial time and spacing. See `amortised` and `quadratic_clock`. They use the physical LLRR walk but take the discovery records and their coverage as parameters. They do not assert that all future records satisfy the premise. To use this with a full orbit, choose successive virgin departures as the records and the opening footprint as the covering list.

The ratio $S_M$/M² cannot increase on an uncharged step. Hence the maximum among the full observed prefixes can be checked using just [the long rows](data/costs.csv). For each row `running_fee` is $S_M$ and `denominator` is M². Compare to **two**, or equivalently compare $S_M$/(2M²) to **one**. The [milestones](data/milestones.csv) include both normalisations. They separate the four summands 4w², 2wX, 2wK and 2wY, where K denotes the larger of north and south counts on the return row. This distinguishes a high individual charge from costly repetition over many intervals. No unobserved portion of the censored gap enters the calculation.

### One local inequality per dyadic band

The [band theorem](lean/BandClock.lean) gives a way to localise this cumulative question. Suppose S₁₂₇ ≤ 8,192. For N = 128, 256, 512, … suppose the charges in the completed area band N through 2N−1 sum to at most 3N²/2. At its opening, induction gives $S_{N-1}$ ≤ N²/2. At its close, $S_{2N-1}$ ≤ 2N², exactly the opening allowance for the next band. At any intermediate M, monotonicity gives $S_M$ ≤ $S_{2N-1}$ ≤ 2N² ≤ 2M². Thus `band_clock` yields $c_M$ ≤ 4M² for every M ≥ 128 conditional on the stated inputs, including correctly covered intervals through M.

The starting band was selected **after** looking at early data. At N = 64, the four long gaps charge 6,774 against 6,144, so this local claim fails at that scale. Nevertheless the total from area 1 through 127 is 7,442, leaving 750 units of the initial allowance unused. The local inequality is stronger than necessary. Failure in one band does not imply failure of the cumulative condition.

The scalar bound 3N²/2 is an exact sufficient threshold for the inductive estimate using an opening allowance of N²/2. A different proof could use a larger constant and still establish a quadratic law. In particular it is the order of growth that matters for a polynomial lower bound on area. The finite dyadic ratios reported here are descriptive.

## Connection to the clipped outward count

For the earlier convention let O be total outward overflow, D the sum of positive outward-minus-inward **overflow** differences, T_abs the sum of absolute endpoint residuals, and Z_neg the sum of negative retained balances in magnitude. The [prior definitions](https://github.com/lcww1/turmite-lean/blob/23949e62679c38ddfd8125df6734f2d72def29d6/docs/llrr_overflow_growth.md) orient positive signs inward. Lean now proves

$$Y \le 2D + T_{\rm abs} + 2Z_{\rm neg}, \qquad 4Y \le 8O + 9s,$$

where s is the number of distinct departure sites touched in this interval. The first inequality is a line-by-line consequence of the signed balance. For the second, keep only the lines with net outward drift. On that subset the total raw signed count is −Y. The absolute aggregate unmatched-read correction is at most 2s and the magnitude of retained balances at most s/8. Ignoring the inward overflows gives the stated result. No light-site square bound enters either argument.

An alternative theorem in the same file shows that checking **X + V + 2O ≤ m** on long gaps suffices for **2n ≤ 17m²**. This target keeps the old O, tolerates a linear number of outward charges and removes the need to prove that endpoint corrections have a favourable sign. For the original stronger prefix-range and all-subinterval statements use the [previous criteria](https://github.com/lcww1/turmite-lean/blob/23949e62679c38ddfd8125df6734f2d72def29d6/TurmiteLean/Parity/LineOverflow.lean).

## Exact early checks

These two [physical witnesses](lean/Witness.lean) use the [previous cursor evaluator](https://github.com/lcww1/turmite-lean/blob/23949e62679c38ddfd8125df6734f2d72def29d6/TurmiteLean/Parity/PairedDepartureExample.lean). They trace from the blank grid and check both discovery boundaries, site containment and the numerical values by kernel reduction. Their scope differs from an arithmetic proof conditional on extracted rows.

| Area m | Gap [opening, closing) | Width w | X | V | Y | X+V+Y | H | wH | m² |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 64 | [312, 1111) | 8 | 59 | 102 | 1 | 162 | 124 | 992 | 4096 |
| 94 | [1165, 1739) | 10 | 40 | 72 | 0 | 112 | 84 | 840 | 8836 |

The 64-cell gap violates H ≤ m, while both examples fit the weighted allowance. These are concrete counterexamples to unqualified simpler tests. Neither one decides their eventual validity.

## A more focused next question

Read Y directly from the crossing counts on adjacent lattice cuts. For an x cut after column j let e(j) be the number of east crossings. West crossings of that cut differ from e(j) by a signed endpoint indicator. The raw column count therefore differs from e(j) − e(j−1) by a one-unit endpoint correction on the cuts between the start and finish. The same holds vertically. The earlier [cut identities](https://github.com/lcww1/turmite-lean/blob/23949e62679c38ddfd8125df6734f2d72def29d6/TurmiteLean/Parity/SignedCutSurplus.lean) supply this interpretation.

This suggests looking for a proof controlling the sum of outward rises of the two crossing profiles and the central crossings in units of m²/w. The required bound concerns the final profiles in a discovery gap. It need not pay separately for every transient reversal. The stronger cumulative question asks whether the long intervals admit a shared allowance. Target the sum of the four components on bands of doubling area, allowing occasional large individual profiles.

