# How LLRR pays for a long wait

Two questions guide this study. How much of the earlier proof strategy survives its two counterexamples? Can the duration question be attacked by a simpler count? The answers differ. **The two failures of the light-site square inequality survive exact reconstruction.** The discovery-gap duration can also be bounded with a new Lean theorem using only final directional counts.

[The mathematical argument](Terminal.md) · [Registered tests](protocol.md) · [Exploratory comparison](terminal-plan.md) · [Reproduction](REPLAY.md)

## A discovery gap in physical time

The walker starts north at the origin with all cells at zero. It reads phases 0 and 1 as left, 2 and 3 as right, advances the phase modulo four and takes a unit step. A first departure discovers the cell. We start counting immediately after this departure and stop just before the next first departure. The n intervening departures are all on previously visited cells. Write m for the number of sites known at the opening, s for the distinct departure sites used during the gap and u = m − s for the untouched area. We use “long” for n > m throughout the budget audit. The [older reflected-traffic study](https://github.com/lcww1/turmite-lean/blob/23949e62679c38ddfd8125df6734f2d72def29d6/docs/llrr_reflected_traffic.md) uses the stricter n > 2m + 1 for a different purpose. Both counts are included below.

## What happens after 180 billion?

The new comparison begins with opening area 8,077,184 at clock 179,999,134,931. This gap crossed the boundary and closed at 180,005,584,529. It is counted in full once. At exactly 250 billion moves the ant was at (−614, 490) facing south. A gap had been open since 249,918,631,096 on a footprint of 9,780,368 cells. Its **81,368,904** observed departures, covering 3,418,901 sites and 272,432 returns, are censored. None of the final-gap statistics below uses this partial record.

For the clipping test on each column, count matched horizontal departures. On each row except y = −1, count matched vertical departures. At a site the two L reads form one pair and the two R reads form another. Count only whole pairs within the gap that leave in the same direction. Add one for inward, subtract one for outward and clamp the score to either side of zero at one eighth of the line's total touched population, rounded down. Each unit lost at the outward end counts once towards O. The distance is |x| + |y+1|. At the column-zero tie east is inward. A light site has between one and 32 departures, and s₃₂ counts such sites.

| Measured count or largest ratio | 130 to 180 billion, with crossing gap | 180 to 250 billion, with crossing gap |
|---|---:|---:|
| Closed gaps | 1,397,332 | 1,703,184 |
| Positive outward overflow | 15,471 | 18,662 |
| Outward overflow units | 1,134,554 | 1,363,798 |
| Gaps needing radial retreat | 13 | 6 |
| Largest minimum retreat | 7 | 1 |
| O² / (40s₃₂) | **1.4218** | 0.4060 |
| O² / (40s) | 0.9277 | 0.3041 |
| 64O / s₃₂ | 0.2843 | 0.2617 |
| 64O / s | 0.2043 | 0.2307 |

Each ratio is maximised separately on gaps with outward overflow. A ratio above one contradicts the corresponding pointwise bound. The fresh sweep found no additional light-square failures. It preserves earlier counterexamples at areas 7,472,366 and 8,063,730. The all-site square inequality and the two linear inequalities passed throughout both windows.

The [earlier square failures](https://github.com/lcww1/turmite-field-atlas/blob/4cd95bac23cceff39930fbfdaf13c739da95187b/data/short-sweep/advance/joint/PARENTS.md) have ample light supply even with no retreat. The [six new radial exceptions](data/radial.csv) fail for a different reason. Their bottleneck is the outer part of the footprint. Each needs just one step of radial retreat to assign 64 **distinct light sites** per outward landing. A light site must be at least as far from the gate as its assigned landing, less the retreat allowance. No light site may be used for two requests. Positions may be anywhere in the gap. The general mechanism remains open. The new interval is part of the same deterministic path and supplies no independent population estimate.

## Testing the proof itself

Use the [Lean reduction's notation](https://github.com/lcww1/turmite-lean/blob/23949e62679c38ddfd8125df6734f2d72def29d6/docs/llrr_overflow_growth.md). The sign is inward-positive. For each line subtract twice its total matched-pair sign from the raw signed count. T sums these endpoint residuals. Z sums the final clamped balances. Count north-facing returns r, east departures at x = 0 as X and vertical departures on y = −1 as V. Central traffic A is 2X + V. Let ρ be the starting distance from (0,−1). At that gate count south departures d. The return-row allowance is B = r/2 − ⌊d/2⌋. E sums the greater of inward and outward overflow **on each line**.

The audit checks virgin opening and closing sites, a nongate opening discovery, phase, even return parity, the exact times and x coordinates of each reflected pair of odd-lap contacts, the orphan correction and the signed distance identity. If U counts the upper contacts, U ≤ B suffices for the gate without subtracting any orphans. This condition is tested on the long gaps. It is already known to fail on some short ones.

| Long-gap check | Earlier | New |
|---|---:|---:|
| Gaps with n > m | 1,257 | 1,416 |
| Of these, n > 2m + 1 | 549 | 624 |
| Smallest T + 2Z, required ≥ 0 | 4,704 | 6,642 |
| Largest s / (4u) | 0.5121 | 0.4578 |
| Largest 64O / s | 0.2043 | 0.2307 |
| Largest 4(A + ρ + r) / (7u) | 0.8407 | 0.3866 |
| Largest U / B | 0.6223 | 0.6184 |
| Largest (B + E) / u | 0.6737 | 0.2988 |
| Largest conservative bound / allowance | 0.8004 | 0.3824 |

All listed inequalities pass in both windows. The largest central, conservative and actual gate fractions in the new window occur at area 8,541,564. There, the actual cost was 944,562 against 3,161,324 untouched sites.

At opening area 8,063,730 the actual gate and overflow charge was 292,693 + 1,489,441 = 1,782,134 against 2,645,163 untouched sites. The central condition used 84.1% of its allowance. T itself was negative in four old long gaps and one new one. The required sign concerns T + 2Z, so inspecting T on its own would have been misleading. The conservative condition charges every line residual in absolute value and adds twice the magnitude of negative retained balances to r + A + ρ + 4O.

## A different mathematical target

For the **duration alone**, count X and take K, the larger number of north or south departures on the return row. On all other lines take the positive outward excess of raw departures over inward after the entire gap. Sum those excesses to obtain Y. Let H = X + K + Y and let w be the longer side length of the opening footprint's bounding box. The new [Lean theorem](lean/TerminalLoad.lean) gives

$$n \le 2w(m+H).$$

This is unconditional given a list of sites covering the departures. Therefore **wH ≤ m² implies n ≤ 4m²**. Unlike stronger targets used for every subinterval of a gap, the estimate allows reversals to cancel all the way to the final departure. The inequality wH ≤ m² itself is a research question.

The independent replay from blank closed **9,780,367 gaps**, with **12,223** longer than their opening area. All passed the width-weighted check. The largest wH/m² on the long subset was 0.25000 at area 4. The simpler charge that pays for every vertical departure on the return row exceeded m at areas 64 and 94. Using the larger directional count K leaves just area 64. Lean checks both physical exceptions.

Among long gaps the largest w²/m was 1.66897 at area 290. Combining w² ≤ 2m with H ≤ m suffices for n² ≤ 32m³. The observed 64-cell gap satisfies that duration bound directly despite failing the simpler H test.

The [argument and the two smaller witnesses](Terminal.md) distinguish what Lean proves from measurements on the large trajectory. The [complete diagnostic rows](data/raw.csv) cover n > m only. The short case follows from H ≤ n, proved for every physical interval. A next step is to bound total outward rises of the adjacent-cut traffic profiles and the two central counts in terms of m²/w. This may prove a polynomial discovery clock even if a stronger clipped-traffic conjecture fails.

## Cumulative time

The [additional Lean theorem](lean/GapClock.lean) combines the two coordinate bounds. Every interval costs at most w(4w + 2H) moves. Add these charges only on gaps with n > m, up to M completed gaps. Denote the sum by $S_M$ and the physical time of the first departure at the next new cell by $c_M$. Starting at c₀ = 0, Lean gives

$$2c_M \le M^2 + 3M + 2S_M.$$

Thus **$S_M$ ≤ 2M² would suffice for $c_M$ ≤ 4M²**. This is a different goal from bounding the duration of each gap separately. The clock may be quadratic even if a small number of individual gaps overspend. The proof assumes correct spacing and site coverage of the supplied discovery records. There is no theorem yet that bounds $S_M$ for all M.

![Cumulative long-gap charge and its components in complete area bands](charges.png)

The largest $S_M$ / M² was 1.5 at M = 4, or 75% of the sufficient ceiling. This calculation needs only the charged rows because the numerator stays fixed on shorter gaps.

| Completed gaps M | Long gaps charged | Running charge $S_M$ | $S_M$ / M² | Fraction of ceiling |
|---:|---:|---:|---:|---:|
| 4 | 1 | 24 | 1.50000 | 75.00% |
| 64 | 4 | 2,908 | 0.70996 | 35.50% |
| 127 | 7 | 7,442 | 0.46140 | 23.07% |
| 100,000 | 614 | 1,197,232,646 | 0.11972 | 5.99% |
| 1,000,000 | 2,798 | 98,564,311,334 | 0.09856 | 4.93% |
| 4,254,537 | 7,089 | 1,552,072,642,146 | 0.08574 | 4.29% |
| 6,679,851 | 9,550 | 3,689,403,579,570 | 0.08268 | 4.13% |
| 8,077,183 | 10,807 | 5,332,429,422,714 | 0.08173 | 4.09% |
| 9,780,367 | 12,223 | 7,703,488,963,102 | 0.08053 | 4.03% |

The [dyadic implication](lean/BandClock.lean) supplies a specific proof target. The observed S₁₂₇ = 7,442 is below 8,192. Starting at N = 128, try to show that the charge within each band from N through 2N−1 stays below 1.5N². That would propagate the cumulative allowance by induction. In the 16 observed complete bands starting at 128, 256, …, 4,194,304 the largest charge divided by N² was 0.91650, at N = 128. The prior band N = 64 violates this stronger local condition. These thresholds and the starting scale were explored after inspecting data.

At the final complete prefix the charge separates into 274,321,985,412 for the width term, 3,007,551,103,444 for east exits from the central column, 2,109,718,280,120 for the return row and 2,311,897,594,126 for outward surplus. The cumulative comparison is finite. The uniform clock bound remains open.

[Charges per long gap](data/costs.csv) · [Cumulative sums](data/milestones.csv) · [Dyadic bands](data/bands.csv)

## Evidence and limits

The [old and new long-gap rows](data/audit.csv), [new full census](data/fresh.csv.gz), [threshold data](data/profiles.csv.gz), [worst cases](data/worst.csv), [failures](data/failures.csv) and [terminal field](data/final.bin.gz) accompany the scripts. [Cross-checks](checks/validate.txt) and [integer comparisons](checks/outcomes.txt) are reproducible locally. The large-run claims use physical simulation. Lean checked the [imported arithmetic for 2,673 rows](checks/counts.log) and [cumulative charges](checks/fees.log) separately. The recorded trajectories, their extraction and cross-block linkage remain external. All overlapping phase and shell tuples agree. The [independent Golly check](checks/golly.log) used the 1,740 [clock-by-clock states with recorded hashes](data/history.csv) from the blank start through both early witnesses and compared them to the production Swift walker. Their visited sets were reconstructed from their respective head traces. The duration inequality and the two early examples use Lean. They do not prove a polynomial bound for every blank gap.
