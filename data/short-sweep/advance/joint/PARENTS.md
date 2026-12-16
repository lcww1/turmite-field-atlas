# How far back does the failure go?

**The original square estimate fails twice. The direct packing argument still works in both gaps.** The [earlier conjecture](https://github.com/lcww1/turmite-lean/blob/23949e62679c38ddfd8125df6734f2d72def29d6/docs/llrr_outward_excursions.md) was $O^2\le40s_{32}$. Its purpose was to imply $64O\le s$ eventually. Here $s$ counts all distinct departure sites in the gap, and $s_{32}$ counts those with at most 32 departures. The distinction changes the answer.

| Blank opening area | O | O² | 40s₃₂ | 40s | 64O | s |
|---:|---:|---:|---:|---:|---:|---:|
| 7,472,366 | 12,802 | **163,891,204** | 115,273,480 | 176,669,640 | 819,328 | 4,416,741 |
| 8,063,730 | 12,515 | **156,625,225** | 144,831,080 | 216,742,680 | 800,960 | 5,418,567 |

The examples refute the pointwise conjecture. They do not establish the behaviour of $O/\sqrt{s_{32}}$ in the limit. In particular, the earlier conditional theorems and finite tables are unaffected. The [earlier sufficient conditions](https://github.com/lcww1/turmite-lean/blob/23949e62679c38ddfd8125df6734f2d72def29d6/docs/llrr_overflow_growth.md) for the full exploration budget also require other hypotheses.

## Counting outward overflow

Group horizontal departures by column and vertical departures by row. Omit vertical departures on row −1. A horizontal exit is outward when it goes east from a positive column or west from any other column. A vertical exit is outward when it goes north from a nonnegative row or south from below the omitted row. The quantity $\rho(x,y)=|x|+|y+1|$ measures distance from the gate.

Use the actual LLRR phase to pair the L reads and the R reads at each site. Skip any orphan at the left boundary. Two identical exits of a pair contribute a sign at the second exit, positive for outward and negative for inward. For each line, start the balance at zero and clip it after every sign to the interval $[-b,b]$, where $b$ is the floor of the number of distinct departure sites on that line divided by eight. Count every unit discarded at the upper end. Their sum over the lines is O.

[The published code](source/reference/) was replayed with a loader for a blank-derived field at the opening departure. A [second calculation](source/details.cpp) recovered each line and each record from the same field. A [third calculation](source/shells.cpp) used a transposed board, consecutive turns and a moving centre for the score interval. The line and record totals agree with the earlier algorithms. The third calculation checked O, site counts and the radial tests. See [replay instructions and independence](REPLAY.md).

## The individual gains

Here B denotes gains from below the record threshold, and L the total gain at piece boundaries. In the [spatial test](README.md) those same letters denote ring size and light gain. Use U and V for recent and older portions of gain **at** the threshold. Then $A=U+V$ and $L=A+B$. Write P for the sum of peak excesses over all physical prefixes on each line. The one-round cancellation upper bound on P is $J_1$. The remaining allowance is $E=(J_1-P)+(O-L)$.

| Area | U | V | A | B | L | P | J₁ | E | Record events |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 7,472,366 | 5,100 | 2,807 | 7,907 | 4,253 | 12,160 | 12,599 | 13,086 | 1,129 | 4,860 |
| 8,063,730 | 5,259 | 2,649 | 7,908 | 4,030 | 11,938 | 12,297 | 12,672 | 952 | 4,413 |

The older-gain test fails only in the first gap. Both break the recent-gain, threshold, below-threshold, boundary, age-budget and record-budget estimates. In fact **the peaks P alone** already exceed the square budget in both examples. Improving the allowance for reversals cannot suffice. [Values of every test](output/criteria.csv) · [Totals](output/parent.csv) · [First gap lines](output/lines.csv) and [events](output/events.csv) · [Second gap lines](later/output/lines.csv) and [events](later/output/events.csv).

For the definitions see [peak excess](https://github.com/lcww1/turmite-lean/blob/23949e62679c38ddfd8125df6734f2d72def29d6/docs/llrr_outward_peaks.md), [record laps](https://github.com/lcww1/turmite-lean/blob/23949e62679c38ddfd8125df6734f2d72def29d6/docs/llrr_record_laps.md) and [survival of older pairs](https://github.com/lcww1/turmite-lean/blob/23949e62679c38ddfd8125df6734f2d72def29d6/docs/llrr_pending_survival.md). [Lean](source/Overflow.lean) checks the inequalities and [the eight per-line sums in each gap](checks/overflow.log) by kernel reduction. The summands and their extraction come from external computations.

## A way forward through radial assignment

Give each overflow a quota of q distinct light sites. No site can be reused by another overflow in the same gap. A site may be d steps nearer the gate than the overflow's landing point. It may be on either side and visited at any time in the gap. For each integer radius r, count the overflow landings at distance at least r, with repetitions. Multiply this count by q. It must be at most the number of distinct light sites at distance at least $r-d$. Conversely, sort both lists from farthest to nearest. If any request fails under this assignment, the count at its own radius fails too. This is the [published packing criterion](https://github.com/lcww1/turmite-lean/blob/23949e62679c38ddfd8125df6734f2d72def29d6/TurmiteLean/Parity/OutwardPacking.lean).

At d = 0 the **greatest feasible quotas are 225 and 289**. Even at these quotas every radial condition passes. A larger quota fails simply by running out of light sites at radius two. The [5,086 cumulative comparisons](output/radii.csv) are checked in Lean for both the maximum and the exclusion of every larger quota. [Theorem](source/Radii.lean) · [Generated proof audit](checks/quota.log).

### All complete gaps in the new interval

[Explore the radial assignments](packing.html) · [The 15 exceptional gaps](output/exceptions.csv) · [First 792,514 gaps](output/earlier.csv.gz) · [Last 604,818 gaps](output/shells.csv.gz) · [Audit log](checks/packings.log)

The follow-up scored **all 1,397,332 complete gaps**, including those with zero older gain. Of these, 15,646 had a north-facing origin return, 15,471 had positive outward overflow and together they supplied 1,134,554 overflow units. The two gaps above were the only failures of $O^2\le40s_{32}$. No gap failed $O^2\le40s$ or $64O\le s_{32}$.

| Quantity | Largest ratio | Opening area |
|---|---:|---:|
| O² / s₃₂ | 56.8704 | 7,472,366 |
| O² / s | 37.1068 | 7,472,366 |
| 64O / s₃₂ | 0.2843 | 7,472,366 |
| 64O / s | 0.2043 | 7,341,034 |

Only 13 positive gaps require any retreat for quota 64. The largest minimum retreat is **seven** at opening area 7,283,970. Its 177 overflows compete for 1,903,609 light sites. Without retreat the radial constraints allow a quota of just 34, even though the total population could cover more than 10,000 per overflow. At minimum landing radius 1,869, eleven charges need 704 sites. Retreating six steps allows only 683 sites there. Seven steps allow 732, and every other radius passes too. For all 13 cases, [kernel replay](checks/retreat.log) checks the largest quota on both sides of the reported minimum, using the [recorded threshold counts](output/retreat.csv). As the eligible pool can only increase with retreat, testing the successful distance and its predecessor suffices. The earlier allowance of 12 covers every gap here. The two square failures have no such scarcity at the required distances.

This follow-up uses the same published constants. It was run after identifying the two failures. The largest observed ratios are descriptive and the earlier intervals outside this range are not included in this table.

The numerical distinction suggests two next tests. First try to control the radial counts directly, looking for mechanisms in the few gaps requiring retreat. Second test $O^2\le40s$ on a fresh interval. The latter is sufficient for $64O\le s$ when $s\ge163{,}840$, since $4096O^2\le163{,}840s\le s^2$. This is a test with a different population. Changing the population after seeing failures requires new evidence.

