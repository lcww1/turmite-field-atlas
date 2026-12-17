# What the records measure

[Results](README.md) · [Reproduction](REPLAY.md)

All t values count single physical moves. At departure t the head reads the old colour, turns, advances that site's colour modulo 19 and moves. The literal word is LLRLRRLLLRLLLLLLLLL. A half-turn of the coordinate system makes the north-facing blank start point south in these tables. Let T(x) be the first arrival time at column x and A(x) the number of different positions visited up to and including that arrival. We call the interval [T(x), T(x+1)) crossing x. Let d and g be the increments of T and A. Reach is x minus the smallest abscissa of a departure in that crossing.

For every doubling scale k set b = 90+3·2ᵏ, D = 3·2ᵏ⁻¹ and j = x−b. The reference crossing is z = x−D, the same offset on scale k−1. We test short and long increments 16D and 20D in d. F is the first j ≥ 1 outside both choices. Comparisons after F still count in the unconditional evaluation. For k = 15, D = 49,152 and the new range starts at j = 17,711. The first 17,710 offsets from this scale were already known.

## Frozen predictions

The [original registration](prior/next.md) chose the first-failure window. We froze the [follow-up plan](plan.md) and [all 21,895 rows](output/predictions.csv.gz) before starting this replay. The primary window is 36,373 ≤ j ≤ 39,321 by integer rounding. The narrower interval 36,716 ≤ j ≤ 37,716 is a separate test from the new registration. Local locks establish the intended order of these computations. They supply no independent timestamp.

The old point predictor uses the previous scale's increment twice. Its value is 3d(z)−2d(z−D/2). If d(z)−d(z−D/2) already lies outside {8D,10D}, then this point predictor is inconsistent with both new options. At the first new crossing the older increment missed its short option by 60, giving a point forecast 120 below the new short option. The old point forecast is retained throughout.

The always-short forecast uses the smaller candidate. The median classifier picks the larger when 3d−8R at z exceeds the median of that statistic over z−4 through z+4 by more than 6D, where R counts right turns. The linear classifier uses 60 old-colour counts observed on the earlier scale, covering colours 4 to 15 in the five crossings centred at z. Divide all 60 features by z and include an intercept. The [optional fit](source/fit.py) uses two prior panels chosen at comparable offsets. Its threshold of 0.4 was selected after looking at earlier scales. [forecast.py](source/forecast.py) evaluates all rounded coefficients by integer arithmetic. All these forecasts use only the older record. None of them consults the newly observed durations to choose a branch.

## Geometry and the two lower passages

The tested arrival at x is (x, 41−x) east. The tested gain is g = 2x−28+7p for parity p and the tested bounds are 8g ≤ d ≤ 14g. At x ≥ 140 use the [six-phase templates](prior/gates.json). Choose row (x−140) mod 6. The beginning, ⌊(x−140)/2⌋ copies of the climb and the top reach (x−6, x−92) south. The middle should remain at u ≤ x−4, 17−x ≤ v ≤ x−92, u−v ≥ 55 and u+v ≥ 0, on old sites only. Its first exit should be at (x−10, 16−x) south, followed by the prescribed 181 moves to the next arrival.

We also test a finer cut. After the top piece the first arrival at row −4 should be at x−6+p south. Record the next return to row −3 at x−5−p north and the next descent to row −4 at x−4−p south. There should be no further return above −4. These events are recognised from the physical path. Their timings are never supplied to the simulator. The two lower durations are predicted to be 4x−370 and 2x+469+32p. The second upper duration is predicted to be 18−12p plus an extra 12·2ᵏ+16k−40 at x = 90+3·2ᵏ.

At the exceptional crossings, old-label strings are recorded in full. Byte zero is virgin. Positive bytes 1 through 19 encode old colours modulo 19, so byte 19 identifies a previously departed site back at colour zero. [tiles.py](source/tiles.py) uses the strings and literal word to reconstruct every departure in order. During the two upper passages the first read at each site reveals the colour there at the upper gate. No writes from the lower pieces can touch those same sites as long as the measured row separation holds. Every subsequent read there has to be the preceding value advanced by one. The inferred starting colours are checked against every required entry in the proposed strip from x−8 to x−4. All unqueried entries remain unspecified. [Previously locked chronological hashes](prior/resetpath.txt) permit order-sensitive checks in addition to the 20 counter comparisons.

## From read counts to the actual field

Write Mᵢ(x) for the number of departures at old colour i in crossing x. It includes both virgin and previously visited zeros at i = 0. Nᵢ(x) is the number of sites of colour i at T(x), defined here for 1 ≤ i ≤ 18. For a nonzero colour,

    Nᵢ(x+1) − Nᵢ(x) = Mᵢ₋₁(x) − Mᵢ(x).

Only a departure changes a cell. Entering colour i gains one site, leaving it loses one. The identity holds even on palette wraparound. By [Inventory.census](proof/Inventory.lean), the resulting cumulative count on a blank walk is the cardinality of the physical colour class at every time. In these computations the field sizes are recovered from counts. No second field scan was used.

The profile table compares M(x)−M(z) divided by D. For clarity, the first two columns below aggregate colours with common values. All colours from 12 to 18 have zero difference in the ordinary profiles.

| Profile | Each of 0…3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | Duration difference / D |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| A | 2 | 2 | 1 | 2 | 1 | 1 | 1 | 0 | 0 | 16 |
| B | 2 | 1 | 2 | 1 | 2 | 1 | 1 | 0 | 0 | 16 |
| C | 2 | 1 | 1 | 1 | 1 | 1 | 2 | 0 | 1 | 16 |
| H | 2 | 1 | 1 | 1 | 1 | 3 | 2 | 2 | 1 | 20 |

The exact empirical profile test separates the two kinds of zero as in the earlier study. The ordinary profile adds 2D virgin departures and no extra old-zero departures. The formal clock theorem only requires their sum.

### Two coordinates and a check on the remaining colours

Compare changes in current populations from just before each reset through the end of offset j, including the reset crossing itself.

    Zᵢ(j) = Nᵢ(b+j+1) − Nᵢ(b) − Nᵢ(b−D+j+1) + Nᵢ(b−D).

The coordinates of interest are Z₇ and Z₉. The profile table gives their successive changes.

| Profile | Change in Z₇ | Change in Z₉ |
|---|---:|---:|
| A | D | 0 |
| B | −D | 0 |
| C | 0 | −D |
| H | 0 | D |

Consequently staying in {0,D}² forces A and B to alternate in their own subsequence, and C and H to alternate in theirs. The initial conventions at j = 1,2 are B and C. The observed exceptional start places the pair at (0,0) at j = 2. From this origin, alternation conversely keeps the pair on the square whenever the indicated increments apply. H is recognised by the upward transition. This is information about the completed crossing. The two choices are still unresolved before it starts.

The [four-coordinate test](inventory.md) also checks Z₅ = Z₇−D and Z₁₁ = Z₉+D−2. A transfer of e reads from old 5 to old 4 changes Z₅ by 2e. Both colours turn right. This transfer preserves both core coordinates, the duration and the number of right turns.

### Two ways to remove the branch from a measured clock

H differs from C by 2D extra reads each of old colours 8 and 10. Suppress both colours when counting departures. All four profiles then give exactly 15D extra counted departures. This holds even with the transfer e. It does not permit deleting moves from the physical walk.

A second identity only needs two field populations at the endpoints of each interval. Subtract twice the change in N₉+N₁₂ from the elapsed time. For every ordinary profile the adjusted duration difference is exactly 16D. This adjusted quantity need not increase at every move. Summing from the observed anchor at j = 9 gives the test

    T(b+j+1) − T(b) − T(b−D+j+1) + T(b−D)
       = 20D + 16 + 16Dj + 2(Z₉(j)+Z₁₂(j)).

The initial constant uses the exceptional reset crossing and the early cancellations. The formal statements [Inventory.clocks and Inventory.switches](proof/Inventory.lean) establish the local implications under the profile hypotheses. The actual occurrence of a profile, the initial offsets and the subsequent break locations are empirical. The [link test](link.md) was added during replay after examining older records.

