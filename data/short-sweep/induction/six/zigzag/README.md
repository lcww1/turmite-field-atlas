# From a quiet diameter to a time bound

[Counting script](sweep.py) · [Arithmetic receipt](bounds.csv)

A **quiet window** at radius r has positions p₀,…,p_T and T departures. For every nonzero read, the positions since the preceding departure from that site are within maximum-norm distance r of it. If the site has no preceding departure in the window, use all positions since the window began. A subwindow is again quiet.

Suppose r ≥ 1 and both coordinate spans are at most D. Let Q bound the moves in any path with both spans at most r. We bound the number of consecutive blocks of **positions**, each with both spans at most r. A block has at most Q+1 positions. Consequently if there are at most B blocks, a quiet window has

    T ≤ B(Q+1) − 1.

For LRL the two numerical inputs used here are D = 22 and Q = 3605 at r = 6. The latter is the [seven-by-seven square estimate](https://github.com/lcww1/turmite-field-atlas/blob/main/data/short-sweep/induction/ages/QUIET.md) with arbitrary initial colours. This argument assumes the diameter bound separately. It uses no information about the location of the initial head.

## Partition at confirmed reversals

Translate the coordinate ranges into [0,D] and put R = r+1. Do the following separately for x and y, writing z for that coordinate.

1. Begin with one block. Stop immediately before the first time t₁ that the range so far reaches R. If there is no such time the whole coordinate fits in that block.
2. Suppose t₁ is a new high. Let e₀ be the low so far, so z(t₁) = e₀+R. Begin tracking the running high from t₁. The next switch t₂ is the first time the coordinate has dropped R from that running high. Call the high e₁. At t₂ begin tracking the running low, switching again when the rise reaches R. If the first record was a low, start with the directions reversed.
3. Continue until the window ends. Include the last running extremum even without a further switch. For each tracking phase, use one block per distinct value of its running extremum. A switch position belongs to the new phase.

Each block has coordinate span at most r, by the first-switch condition. A phase between successive extrema h and b, h > b, uses exactly h−b−r blocks. Indeed its running extremum starts R units from the preceding extremum and changes in unit increments. This also holds for the final phase. Together the two partitions give at most the sum of their block counts minus one, by taking the union of their cut positions.

### Exactly one unit per shift

Each block admits a box of span r in both axes. In one coordinate, use the interval [h−r,h] while tracking the running high h, or [b,b+r] while tracking the running low b. If there is a first trigger, the range just before it has span exactly r. Use that range as the initial interval. If there is no trigger, keep any fixed covering interval of span r.

An interval changes precisely when the new coordinate would be outside it. A new high shifts the interval by +1. At a switch from high h to low h−r−1, the new interval is [h−r−1,h−1], a shift by −1. The other direction is symmetric. A first trigger also moves the initial interval by one. Since one step changes just one coordinate, both intervals cannot shift on a single step. Thus for B blocks there are **B−1 unit shifts**. The step causing a shift joins the old boundary to the new boundary. Both endpoints belong to the new box, even for consecutive shifts on different axes.

## A confirmed extremum consumes two sites

Consider an interior high h, confirmed when the coordinate drops to h−R. There was a preceding position at most h−R. From the last occurrence of the preceding low before the tracking phase to confirmation there is no coordinate above h. In particular no earlier visit to h between that low and the trigger is missed. A larger rise would already have caused the switch.

The first read at each site on the line h during this part must be zero. The earlier low is too far away for a nonzero first read. All visits to the line are complete reflection pairs. The walk enters from h−1, takes a step along the line, and goes back to h−1. These two turns must agree. The incoming axis on each site is fixed by checkerboard parity, so each unit edge of the line has a fixed possible direction and a fixed label L or R. The labels alternate along the line.

In any nonempty connected component of the used line edges, both endpoint edges must be L and each fires exactly once. Each endpoint has only that edge available and its first two letters would be L,R. Thus each endpoint finishes with colour 1. These two sites cannot be used later in the window. A later first return would read that nonzero colour after the confirming displacement R. The same proof holds at a confirmed low.

Consecutive confirmed extrema of **one** coordinate use disjoint phases. Their marked sites are distinct, even for repeated extrema at the same level. The first and last extrema can lack a witness on one side. No sites are charged to them.

## Bound using only site counts

If D ≤ r, one block suffices. Otherwise put L = D−r. Split the cost of a phase between its two extrema by

    h−b−r ≤ max(0, h−(D+r)/2) + max(0, (D−r)/2−b).

The two endpoint extrema cost at most L together per coordinate. Each interior extremum occurs in two phases. Its full possible charge is therefore max(0,2h−D−r) at a high and max(0,D−r−2b) at a low. At level z at most one of these is positive. Denote their sum by

    w(z) = max(0, |2z−D|−r).

At most floor((D+1)/2) confirmed extrema can be charged to any one level of either coordinate. Summing the two arithmetic progressions gives

    Σ w(z) = 2 floor((L+1)²/4)       for 0 ≤ z ≤ D.

Counting x and y separately and adding the initial block yields

    B ≤ 1 + 2L + 4 floor((D+1)/2) floor((L+1)²/4).

For D = 22 and r = 6 this gives 3201 blocks. With Q = 3605 the resulting forcing window is 11,542,806 moves.

## Refinement using the last turn at a shared site

A candidate pair consists of the two cells of one possible L edge on a charged line. Call such a pair a domino. For each positive-charge extremum choose one nonempty component.

* A one-edge component assigns coefficient 1 to its sole domino. Both sites finish with L.
* A longer component assigns coefficient ½ to each of its two end dominoes. They are disjoint since the edge labels alternate and the end edges are L. All four sites finish nonzero. Indeed each has just one available L edge, used exactly once. Its stack starts at zero and can therefore use only the prefix L or LR.

All assigned sites are permanently unavailable after confirmation. Within one coordinate the candidate dominoes are disjoint, so no coefficient is used twice. For a component charging weight w(z), the assigned coefficients contribute exactly w(z) in total.

Each assigned site has a unique last departure in the window. If two assigned dominoes intersect and either has coefficient 1, the shared site must finish with L. Its incoming and outgoing directions must then be those of the L edge in **both** dominoes. Their only other possible final turn, the R of a longer component, cannot coincide with the short component's L.

Call a crossing incompatible if the two candidate L directions at its site disagree. The coefficients of the two crossing dominoes then sum to at most 1. Indeed if both are present they must both have coefficient ½. Relative to counting each candidate at full weight, this loses at least the lesser of their two weights.

These incompatible crossings form a matching. Write sₓ = +1 for a charged x high and −1 for a charged x low, and similarly for sᵧ. At a horizontally arriving site the x domino requires arrival along sₓ and the y domino along −sᵧ. At a vertically arriving site they require sₓ and sᵧ respectively on the vertical axis. The two sites of any domino have opposite incoming axes. When both have positive weight on the other axis, their other signs must agree because opposite positive ranges are separated by at least one zero-weight level. Thus at most one site can give an incompatible crossing on any domino. The losses can be subtracted simultaneously.

## Reproduce

The script tries both choices of incoming-axis parity. It lists geometrically available L edges inside [0,D]², checks disjointness per axis and the matching property, and subtracts the certified losses. Its inputs are D, r, Q in that order.

```sh
python3 -B sweep.py 22 6 3605 | cmp - bounds.csv
```

Both parities have total candidate weight 3168. There are 98 incompatible crossings with total loss 560. After including the endpoints and initial block this gives **2641 blocks**, at most **2640 unit shifts**, and **9,523,446 moves** as a forcing window. This last number is one greater than the upper bound on the duration of a quiet window.
