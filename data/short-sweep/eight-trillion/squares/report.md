# Three starting colours of one cyclic family

*13 December 2026 · Prediction test, exploratory extensions and proof record*

The blank-start prediction for `LRLLLLLLLLLLLLRL` succeeded. At 100 million moves it had visited just 1,276 cells. After 124,255,940 moves a verified two-lap block determines the entire future walk. Its visited area grows asymptotically by **one cell per four moves**. The neighbouring phase grows by **one cell per six moves**. A third phase gives a period-18 highway.

Two further results distinguish the time taken to reach a square from the possibilities once a square is available.

- **From blank**, a whole progression of lengths has an exact cubic delay before it reaches the same growing square. This is a computer-assisted result with two independent arithmetic verifiers.
- **From finite seeds**, each of the two square phases at every length n ≥ 10 admits infinitely many pairwise inequivalent head paths. The Lean kernel checks this theorem for every cyclic word meeting either short prefix condition, including `LRLL`, `LRLLL` and `LLRLLL`.

The [reproduction guide](README.md) gives commands and proof boundaries. The [main induction](INDUCTION.md), [cubic proof](affine/PROOF.md) and [path comparison](COMPARISON.md) give the detailed arguments.

## The three phases

Write the circular word as n−4 copies of L followed by RLLR. A zero-based background colour K corresponds to rotating this word K places to the left and starting on colour zero. The head starts at (0,0) facing north, x points east and y points north. No reflection or heading change is used.

| K | Word at n = 16 | Outcome at n = 16 | Scope |
|---|---|---|---|
| n−6 | `LLRLLRLLLLLLLLLL` | Period-18 highway | All n ≥ 10 by the [earlier prefix theorem](https://github.com/lcww1/turmite-lean/blob/a00e6b68752959d9ab8b95544621697a3939b6f7/docs/llrllr_prefix_highway.md) |
| n−3 | `LLRLLLLLLLLLLLLR` | East square, A(t)/t → 1/6 | Previously [listed as an east square](https://github.com/lcww1/turmite-highway-atlas/blob/7bd5d410a97c5b744ceac8c4ace1e883a9a2044d/data/coverage/evidence/non-highway-roster.csv#L21) |
| n−2 | `LRLLLLLLLLLLLLRL` | Clockwise square, A(t)/t → 1/4 | Tested here from a previously [finite ledger row](https://github.com/lcww1/turmite-highway-atlas/blob/7bd5d410a97c5b744ceac8c4ace1e883a9a2044d/data/coverage/rules.csv#L49150) |

A(t) counts all distinct head positions from time zero to t including the terminal head. The historical names distinguish the two square families. Both of these growing rectangles extend their sides in clockwise order at the chosen northern checkpoints.

## The prediction and its controls

The [prediction](prediction.md) was frozen on 13 December 2026 at 20:01:45 UTC before a new trajectory was run. The earlier ledger already gave a ten-million-move screen. The success criterion required a closed induction with independent blank replay. The particular clock, cuts and area coefficient were exploratory.

The primary phase has right turns at indices 1 and 14. A sparse native simulation, direct Python simulation and a second native implementation that skips complete all-left loops agree on entire boards of unreduced departure counts at the first northern arrivals y = 30, 32 and 128. All 510 extent changes through y = 128 agree between the two stepwise replays. The later control at y = 128 matches all 64,747 old departure counts and independently closes with 4,442 image comparisons.

The sufficient entrance at y = 32 has head (−28,32) facing north, Kbox = [−32,31] × [−31,32] and A = 3,884. Its [2,012 moves](data/primary-lap.csv) add 516 visited cells. The first lap takes 982 moves and adds 248. The [four strips and corner segments](data/primary-parts.csv) use horizontal cuts −1 and −6 and vertical cuts −1 and 19 on the east and west respectively. The omitted rectangle is [−28,27] × [−27,28]. There are 886 distinct visited positions in the block including its endpoints. Closing the [dependency set](data/primary-sites.csv) gives 1,110 sites and [1,178 comparisons](data/primary-checks.csv), 560 against the virgin exterior. Clearing only the terminal visit flag breaks one comparison.

Every move from this entrance onward remains outside the growing omitted rectangle. The origin was last visited at move 124,245,760. The blank walk therefore has exactly **10,412,132 positive-time returns** to the origin. This excludes the initial position at time zero.

| Moves | A(t) | Width × height | Evidence |
|---:|---:|---:|---|
| 10,000,000 | 966 | 32 × 32 | Direct |
| 100,000,000 | 1,276 | 38 × 36 | Direct |
| 124,255,940 | 3,884 | 64 × 64 | Direct and induction base |
| 124,496,900 | 64,748 | 256 × 256 | Direct, derived and later certificate |
| 140,967,172 | 4,188,140 | 2,048 × 2,048 | Direct and derived |
| 1,000,000,000 | 218,987,790 | 14,800 × 14,799 | Derived |
| 1,000,000,000,000 | 249,970,564,602 | 499,972 × 499,972 | Derived |
| 2,000,000,000,000 | 499,971,237,726 | 707,088 × 707,087 | Derived |

The [direct extent log](data/primary-extents.csv) ends at the first y = 1,024 arrival. All 3,969 extent changes from the certificate entrance agree with the induction. The [later queries](data/queries.csv) use exact block and phase arithmetic, with no fitted exponents.

At the first northern arrival y = h ≥ 30 let p = h mod 2. The head faces north at (4 − h + 2p,h). The visited box is [−h,h−1] × [1−h,h]. The exact clock and area are

- Tₕ = 16h² − 50h + 124,241,156 − 8p
- A(Tₕ) = 4h² − 6h − 20 − 6p.

The induction begins at h = 32 and the previous two values are verified directly. At h = 29 the formula is eight moves late and four cells high. The tested candidate blocks at h = 30 and 31 each fail eight future comparisons. At h = 32 a near-central choice fails 16, while the shifted west cut succeeds. This is a sufficient entrance. The test does not establish the earliest possible entrance.

## An exact progression from blank

The east phase at n = 6k + 3, k ≥ 9, first reaches y = 10 after

**48k³ + 120k² + 264k + 2,184 moves.**

Only 403 cells have then been visited, whatever k is. The blank walk has used 16k² + 32k + 396 right turns. The pose, entire visited set and unreduced departure counts at all 220 exterior departure sites match the fourteen-letter east reference at move 2,804. Consequently the *absolute* head paths after their own entrance times agree, as do their visited sets.

The [integer-affine proof](affine/PROOF.md) covers every k ≥ 20 by induction over a finite packet description with unbounded repetition counts. From k = 9 through 19, literal blank replays supply the finite cases. Lengths with 3 ≤ k ≤ 8 reach the same state on the required sites with different clocks. At k = 8 the cubic misses by 24 moves. Only the prepared continuation and its block dynamics are kernel-checked here. The cubic approach, finite smaller cases and exact visit accounting use the reported computations and written argument.

## What first depends on length?

For the two square phases write p = 1 or 2, so K = n−1−p. The two right turns are at p and n+p−3. For n ≥ 8, the first read distinguishing this length from every longer one with the same p occurs at t = 4n + 32p, at the origin facing north. It is the turn taken **after** these t complete moves. The word of length n then turns right while every longer one turns left.

For n ≥ p+12, after 8n + 80 + 72p moves the walk has visited 52 cells. At the origin facing north it begins a series of floor((n−p−12)/3) repeated circuits of length 4n + 36, remaining on those 52 cells. Each circuit adds n departures at each of four central sites and three at each of twelve surrounding sites. The next attempted circuit first changes in its sixth left-turn run, at (1,0), and turns south. [Direct controls](data/plateau.csv) check this description. The companion first-read proof treats these early clocks separately. They alone do not imply the later square.

## Different histories, same or different tails

The [exploratory sample](data/entrances.csv) supplies successful blank-start blocks for both phases at every n from 10 through 22, plus further lengths. The east side was checked through 64. The clockwise side was checked through 32, with the [budget-limited cases](data/budget.csv) listed separately. For n = 23 the [bracketing records](data/n23.csv) show 1,674 visited sites at one trillion moves and 1,858 at two trillion. The run stopped after 180 billion right turns, at move 2,069,999,996,442. A finite stop is neither a proof of confinement nor evidence that the predicted regime can never start. The sample does not establish both blank-start square outcomes for arbitrary n.

The 83 successful templates include eight earlier controls, with the previous twelve-letter example already among the family entries. The [marker analysis](COMPARISON.md) separates all six templates that shared the earlier limiting vector (10,10,8). It finds 28 distinct clockwise and 15 distinct east classes when finite prefixes and square-lattice isometries are allowed. Thirty-three of the 55 east entries share a common tail. All 545 matching pairs have explicit witnesses.

With **prepared finite seeds**, the result is stronger. Independent horizontal stretch a gives a family with an eventual width-minus-height difference of either 4a or 4a+1 at every sufficiently late integer time in the sixteen-letter clockwise template. Different a cannot give equivalent paths even after independent time shifts, translations, rotations or reflections. The [kernel proof](Main.lean) establishes the infinite lower bound using more widely spaced stretches. It fixes every head at the origin facing north and checks the actual modulo-colour semantics. The sharper per-move width statement and visit formulas are proved in the [induction notes](INDUCTION.md).

## Earlier recurrence tests

- The [twelve-letter entrance](https://github.com/lcww1/turmite-field-atlas/blob/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion/crosscheck/PROOF.md) was replayed from blank at T = 17,582,860. [Twelve.lean](Twelve.lean) verifies all 2,828 moves of the two-lap reference and the closure checks. [Checkpoints.lean](Checkpoints.lean) verifies the repeated clocks and poses from that finite-band condition, with 128 extra moves per block. The blank approach is a separate computation.
- The six-letter `LRRRLR` reference at T = 120,843,081,688 used its [published rim](https://github.com/lcww1/turmite-field-atlas/blob/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion/squares/early-18749.rim.gz). The [fresh check](half.py) replays 273,628 moves, verifies 2,365,613 image comparisons and tests three nonsymmetric stretches. Its recurrence adds 64 moves and 32 discoveries per block index, giving the same 1/2 limit as in the [original result](https://github.com/lcww1/turmite-field-atlas/blob/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion/squares/PROOF.md). We did not rerun the long blank ancestry. The general Lean transport theorem and the geometry of this cut plan are checked, while this large particular trace is verified computationally.

Golly 5.0 and the pinned production CPU engine matched **156 full finite states** on twelve explicit short-word seeds. The bridge does not accept the sixteen-letter rule. Visited histories for these controls come from head positions. Golly endpoint history was not measured.
