# A clock bound from a moving seven-by-seven square

Consider a radius-six quiet LRL window, with positions p₀ through p_T and T departures. For each nonzero read in the window, every earlier position in the window since the last departure from its cell must be within maximum distance six of it. For a first read in the window use all preceding positions in the window.

Assume both coordinate spans are at most D. Track the head with the two running intervals from the zigzag argument. Let Cₜ denote the square assigned to position pₜ. Let J be an upper bound on the number of unit shifts. Then

    T ≤ 3,604 + 1,315 J + 304 (D+1)².

With D=22 and J=2,640 this gives **3,636,020 moves**. A window of 3,636,021 departures cannot be quiet under these hypotheses. The implications of the separate diameter and shift estimates enter only through D and J.

## The tracking rule

In each coordinate, fit the positions before their span first reaches seven into an integer interval of span six. If they never reach that span use a fixed covering interval. Otherwise the initial interval is uniquely determined by the positions just before the trigger. Whenever a position would fall outside, move that interval one unit to include it. Each step changes only one coordinate. A shift takes place exactly when the next position lies one step beyond an old side.

A shift in the positive direction introduces a line at coordinate q. At some earlier clock the coordinate was at most q−7, with no intervening occurrence of q. Indeed at the first trigger the statement follows from the previous span. While setting new running highs use the low preceding that rise. On switching from tracking a running low b to tracking highs, the new line is b+7. Taking the last such low works. Negating the coordinate gives the same statement for a negative shift. **Every site on the entering line therefore has first subsequent read zero**, if it is ever queried, by quietness.

The departing side is seven units from the triggering position. A nonzero colour left there cannot be read again in the window, since its next read would follow a distance of seven without any intervening departure from that site.

## Charges

Use the [open square construction](../../ages/QUIET.md) on each square. For clarity, the local rules and all constants are specified here. Choose coordinates in which the sites with even x+y receive vertical steps. In each square C, put the origin at its centre, rotating by a quarter-turn when necessary so the local even sites receive vertical steps. This convention fixes the incoming axis at every lattice site, even when the square shifts. Only rotations are used.

At a site p assign charges to the four ends of its incident edges and a coefficient λ. Opposite ends of an edge have opposite charges. Set λ=0 on the local axes. At (x,0) assign 0 to both horizontal ends and 1 to both vertical ends. At (0,y) assign (−1)^|y| to both vertical ends and its complement to 1 to both horizontal ends. For each remaining site, let a,b denote the two outward charges from the neighbours one horizontal or vertical step closer to the axes. The inward ends at the site have charges −a,−b. Set

    s = sign(xy) (−1)^(x+y)
    d = (1+a+b)/(1 if s=1, otherwise 2)
    λ = s d.

The outward charges are 3d−a horizontally and 3d−b vertically. Extend λ by zero off the square. With F(0)=0, F(1)=1, F(2)=−1, the difference F(new)−F(old) equals 1 on L and −2 on R. For every intermediate departure whose two incident steps belong to C,

    incoming charge + outgoing charge + λ(p) [F(new)−F(old)] ≥ 1.

Indeed the expression is 1 on the axes. Off the axes it is 1 for two inward neighbours. Switching one end to the outward side adds 3d to the charges and subtracts 3d from the weighted turn. Switching both increases the total by 6d. The finite checker also verifies these inequalities directly.

## Aligning squares with departures

For T≥2 sum the inequalities at departure clocks t=1,…,T−1, using **Cₜ₊₁**, the square containing the next position. The start and end are unpaired. The edge from pₜ to pₜ₊₁ lies in Cₜ₊₁. If the square shifted, pₜ was on its old boundary, and pₜ₋₁ differs from pₜ only in the perpendicular coordinate by alternation of axes. Thus pₜ₋₁ is also covered by Cₜ₊₁. If no shift occurred, pₜ₋₁ lies in Cₜ since the step into pₜ has both endpoints in that square. Consecutive perpendicular shifts cause no exception.

The unmatched first incoming charge is at most 158 and last outgoing charge at most 157. Other edge charges cancel except at a change of assigned square. On a shift Cₜ to Cₜ₊₁ the residue on the edge from pₜ₋₁ to pₜ is the new incoming charge at pₜ minus the old incoming charge there. Its maximum is 115.

## Summing the colour changes

For a fixed site sum its weighted F differences over the assigned squares **in each consecutive run of membership separately**. If it is never read in a run, ignore that run. Within a run the ordinary telescoping formula gives a final λF, an initial −λF, and at each internal change of square a term (λ_old−λ_new)F using the colour just before that departure. An unqueried clock contributes zero to the original sum at that site.

* The initial run of the whole calculation and the final run together cost at most 2·1,644, since the sum of |λ| on any square is 1,644.
* A later run begins on the entering line. Its first read is zero, as proved above. If it has a read, the colour at the start of that run must already be zero because no earlier departure in the run could have changed it. This accounts for physical tape colours without assuming anything about unqueried cells.
* A run ending at a shift contributes a final term only when its site finishes nonzero. This site cannot have a subsequent read. Since unqueried runs were ignored, at most one such end term is needed per physical site, and each costs at most 304. The number of distinct queried sites is at most (D+1)².
* For sites belonging to both squares, the sum of |λ_old−λ_new| over the overlap is 1,200 for every shift. This bounds all internal colour terms at that shift. Restricting to runs with at least one query only reduces the absolute-value bound.

Consequently T−1 is at most

    158 + 157 + 2·1,644 + (115+1,200) J + 304 (D+1)².

This proves the claim. The cases T≤1 are immediate. Run `python3 -B check.py` to verify all local numerical inequalities and the arithmetic by exact rational computation.
