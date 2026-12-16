# Which endpoints matter?

A proof of the proposed LLRR bounds needs to respect how a discovery is defined. Ending a gap at a north-facing return, or taking the field at a later clock as a prepared start, can change which inequalities pass. The [new blank counterexamples](README.md) have two genuine discovery endpoints. The experiments here ask why the old, closest success was so close.

![The final 21,625 moves of the older critical gap. The two requirements fall below the available population at different clocks.](output/terminal.png)

## Truncating the old gap

At area 1,434,966, the interior of the measured discovery gap runs from clock 9,340,743,729 inclusive to 9,346,843,321 exclusive. It contains 33,432 north-facing returns to the origin. A lap is the path between such returns. The first and last pieces can be partial.

| Departure interval, end excluded | V | H | s₃₂ | 11s₃₂ − 5V² |
|---|---:|---:|---:|---:|
| Full gap | 681 | 287 | 211,935 | +12,480 |
| Stop 2,168 moves early | 681 | 287 | 210,789 | −126 |
| Stop at last return | 677 | 287 | 207,577 | −8,298 |
| First return to last return | 688 | 289 | 201,506 | −150,154 |

The last row keeps 33,431 complete laps. This is a counterexample to extending the direct inequality to all blocks of complete laps inside a gap. It says something different from a failure on an entire discovery gap. The [482 selected cuts](source/cuts.cpp) gave 481 [positive rows](output/cuts.csv). A [second implementation](source/checkcuts.cpp) checked seven selected intervals, including all four above, by reconstructing matches from consecutive physical turns. [Independent rows](output/second.csv).

At the last north-facing return the direct inequality fails. In the remaining 21,625 steps the walk reaches 4,539 additional light sites and promotes 181 sites beyond 32 visits. The net gain in the light population is 4,358. The final piece supplies four units of V. The [clock-by-clock calculation](output/terminal.csv) starts at the last return and updates the affected line at each departure. The direct test first recovers at 9,346,841,183, with 2,138 moves left. The joint test recovers at 9,346,841,333, with 1,988 moves left. Neither fails again before this gap closes.

For three of the endpoints and both of the selected cuts around north-facing returns, native Golly 5.0, pinned TurmiteCore and a literal sparse simulator compared exact states. Each of five local fields starts 32 moves before the anchor and keeps all cells at most 64 units away on each coordinate. A head cannot leave this crop in 64 moves. The 25 comparisons cover offsets 1, 31, 32, 33 and 64. Each final field was also compared to the actual recorded patch. Only pose and nonzero colours are compared. Golly endpoint data do not measure visited history. [Records](output/golly.csv) · [Runner identities](checks/golly.log).

## Starting the history later

Take the exact LLRR field at a visit to the origin facing north at **9,224,973,596** moves. There are 948,138 nonzero cells. Keep all colours, coordinates and the heading, and start the clock and visited history afresh. The origin counts as visited at the new clock zero. Initial paint contributes no visits. The next steps reproduce the old path, but discoveries depend on the new history.

The prepared walk has a complete discovery gap from arrival 115,770,132 at (298, −542) to arrival 120,460,247 at (288, 547). Its interior has V = 628, L = 437, H = 191, W = 164,984 and s₃₂ = 184,621. The direct demand is 179,266. The joint demand of **190,600** exceeds the entire pool by **5,979 sites**. The [phase engine](output/seedrun.csv) and [direction engine](output/seedcheck.csv) agree. This prepared-grid example was found before checking the later blank failures.

The [seed](output/seed.bin.gz) is reproducible from blank. It is also independently usable by both replayers. It begins with one ASCII line giving word, original clock, x, y, heading, minimum x, maximum x, minimum y and maximum y. The remaining bytes are literal colours 0 to 3, row by row from south to north with x increasing.

### A criterion for every restart time

Let p(t) be zero for a first visit and one plus the most recent earlier visit time otherwise. If visited history begins at r, the position at t is fresh exactly when p(t) ≤ r. Two arrivals at i and j, with r ≤ i < j, are consecutive discoveries exactly when

$$\max(p(i),p(j))\le r < \min_{i<k<j}p(k).$$

An empty interior imposes no upper bound. [Boundary.gap_iff](source/Boundary.lean) proves the pointwise version for any path with correct stamps. Splitting an interval at the interior minimum gives a search tree. That position becomes a new discovery as soon as the restart passes the corresponding prior visit. Each surviving subinterval can then be searched separately. [Candidate restarts](output/restarts.csv) include interior spans of at least three million moves in the old case. [Recomputed gains](output/reset_scores.csv) use original absolute clocks and a zero area placeholder because the area depends on r. The [literal seed replay](checks/seedrun.log) reports the actual new opening area of 1,429,114.

## A general bound when appending the final piece

A line has a tolerance equal to the floor of its number of distinct departure sites divided by eight. A record on that line has p outward matches and q inward matches, of which o of the outward matches have older openings. If d is the entering deficit, the next deficit is max(0, d + q − p). The older gain on that record is max(0, o − q) at d = 0 and zero otherwise.

Cut the gap at its last north-facing return. The earlier matches do not change when the last piece is appended. A line's tolerance may increase by δ. Recomputing its deficits can only suppress earlier gains. Write M for the largest older gain in any one piece on that line before the extension. If δ = 0 no gain is lost. Otherwise the lost gain is bounded by **δ + max(0, M − 1)**. Every lost unit consumes deficit difference until a single last piece overshoots the remaining difference. The proof allows every other piece to have arbitrary valid match counts. [Terminal.loss](source/Terminal.lean).

Write V₀ and H₀ for the earlier totals. The last piece contributes E and E_H in total and heavy older gain at the final tolerance. C counts the increase in forced heavy units from changing the frequency classification on earlier records that remain active, after opposing matches are deducted. Put

$$\bar V=V_0+E,\qquad \bar H=H_0+E_H+C.$$

The [combined theorem](source/Combined.lean) proves that V, H and V − H are bounded above by the corresponding barred quantities. The result gives a sufficient upper estimate for the joint demand without subtracting any suppressed records. The [history theorem](source/Boundary.lean) also gives a direct sufficient test using V₀ + E and the balance of newly touched and promoted sites. In this section E is the final piece's gain. The [parent tests](PARENTS.md) use E for a different allowance.

[Historical terminal rows](output/boundary.csv.gz) · [Additional rows including the 120-billion join](output/future.csv.gz) · [Predeclared transfer test](plans/envelope.md) · [Numerical checks](checks/reconcile.log)

## What the last piece explains

Among the 55,435 earlier positive gaps, stopping at the last return creates exactly one failure of the direct test, the gap at area 1,434,966. The upper estimates after appending the last piece pass both tests on all these rows. The separately recovered gap across 120 billion also passes.

Among the 10,151 new positive gaps, area 7,472,366 fails both before and after the last piece. The upper estimate fails there for the direct test and at both 7,472,366 and 8,063,730 for the joint test, even using the full light population. These are precisely the actual failures. Using the larger of W and B introduces no further failure of the joint upper estimate.

| Opening area | Light sites before | Added | Promoted | V₀ | E | Suppressed | V |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 1,434,966 | 207,577 | 4,539 | 181 | 677 | 4 | 0 | 681 |
| 7,472,366 | 2,873,229 | 9,190 | 582 | 2,821 | 3 | 17 | 2,807 |
| 8,063,730 | 3,609,238 | 14,076 | 2,537 | 2,653 | 1 | 5 | 2,649 |

In the first failing gap, the last piece increases the supply by 8,608 sites and reduces V by 14. Both changes help, but the gap still lacks 699,640 light sites. The endpoint effect that rescued the early case is far too small here.
