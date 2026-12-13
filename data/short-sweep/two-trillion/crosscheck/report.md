# A late switch to expanding squares

*13 December 2026 · Exploratory follow-up to the phase and square studies · Computer-assisted results for review*

The twelve-letter rule **`LRLLLLLLLLRL`** visits only 3,028 cells in ten million moves. By 17.5 million moves the total is still only 3,485. It then enters a clockwise expanding square. **After 17,582,860 moves, a block of 2,828 moves determines the entire remaining walk.** The visited area A(t) satisfies A(t)/t → ¼. Exactly 431,625 positive-time returns to the origin occur, the last at move 17,565,564.

The square uses a short sequence of turns that other rules share. A seed of **349 nonzero cells** makes either `LRLL` or `LRLLL` follow the same head path forever. A comparison with seven short squares gives **at least four** permanently distinguishable expanding paths available to each compatible rule from different finite seeds. Compatibility alone gives no prediction about entry from a blank start.

## Which initial condition?

Start at the origin facing north. Zero-based background colour K = 10 for `LLLLLLLLRLLR` gives `LRLLLLLLLLRL` on a zero background after shifting the colour names. Neither the coordinates nor the heading change. The two R letters in the shifted word are at indices 1 and 10. The orientation matters because shifting the rule without the corresponding change of background can change the orbit.

The family study prompted this follow-up. This selection was made after seeing the measurements and does not enter any preselected comparison.

## How the measurements fit

| Moves | Visited including current head | Width × height | Evidence in this supplement |
|---:|---:|---:|---|
| 10,000,000 | 3,028 | 56 × 56 | Direct |
| 17,500,000 | 3,485 | 61 × 60 | Direct |
| 17,582,860 | 7,725 | 90 × 89 | Direct and induction base |
| 100,000,000 | 20,626,483 | 4,544 × 4,542 | Direct and derived |
| 1,000,000,000 | 245,662,663 | 15,676 × 15,674 | Direct and derived |
| 10,000,000,000 | 2,495,774,084 | 49,960 × 49,958 | Derived and matched to family replay |
| 100,000,000,000 | 24,996,125,552 | 158,104 × 158,102 | Derived and matched to family replay |
| 1,000,000,000,000 | 249,997,236,713 | 499,999 × 499,998 | Derived |
| 2,000,000,000,000 | 499,997,909,813 | 707,107 × 707,106 | Derived |

The [direct replay](samples.csv) stops at one billion moves. Its 31,172 changes of extent at or after the proof entrance all match the derived state. All six [family samples](family.samples) agree in visited count, dimensions, position, heading and four extents. The [exact queries](queries.csv) beyond one billion use the two-lap recurrence and a partial final block. No extrapolation of a fitted exponent is involved.

For the first arrival at each new northern ordinate h ≥ 40, put p = h mod 2. Then

- Tₕ = 16h² − 26h + 17,553,028 − 4p
- A(Tₕ) = 4h² − 19
- The head faces north at (4 − h − 2p, h) in [−h−1, h] × [−h, h].

The box contains 6h + 21 unvisited cells at these times. Its fill fraction tends to one. The large initial delay can conceal that the area rate eventually exceeds ¼ at northern checkpoints. Here Tₕ − 4A(Tₕ) = 17,553,104 − 26h − 4p. This decreases strictly and first becomes negative at h = 675,120, move 7,292,592,230,308. This statement concerns the checkpoints h ≥ 40 only.

At h = 39, the actual time 17,576,338 and area 6,061 differ from the formula's 17,576,346 and 6,065. The formula starts four northern arrivals before the induction base. A numerical recurrence for a few consecutive arrivals does not establish that the intervening paths already repeat.

## What had already been observed?

The [Highway Atlas coverage row](https://github.com/lcww1/turmite-highway-atlas/blob/d777db3ba801089c8569ac8eb30ad8950f8ba64f/data/coverage/rules.csv#L3070) records the literal rule as a finite case with volunteer number 3069 and a completed one-billion-step pass. Independently, Corvid's square-ring study in Tim McNamara's `turmite-autoresearch` already classified the reflected rule `RLRRRRRRRRLR` as [ring(1)](https://github.com/timClicks/turmite-autoresearch/blob/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/experiments/archive/2026-10-square-ring-fillers/results/p6_classes.csv#L375). Exchanging L and R while keeping the initial heading north corresponds to reflecting x. Both the direct and derived calculations reproduce the [earlier window](https://github.com/timClicks/turmite-autoresearch/blob/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/experiments/archive/2026-10-square-ring-fillers/results/p6_footprint.csv#L375) exactly.

- At 134,217,728 moves the area is 29,183,714 and the reflected box is [−2,701, 2,702] × [−2,701, 2,701].
- From move index 117,440,512 up to but excluding 134,217,728 the counts of reads at indices 0 through 4 are (4,195,616, 4,194,608, 4,193,595, 4,192,590, 807). The interval adds 4,195,616 visited cells.

Corvid [proved the straight-edge mechanism, observed alternating clocks and corner behaviour and tested finite transplants](https://github.com/timClicks/turmite-autoresearch/blob/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/experiments/archive/2026-10-square-ring-fillers/README.md#L205-L234), including `RLRR`, the mirror of `LRLL`. The [formal eleven-letter expanding square](https://github.com/lcww1/turmite-lean/blob/3f87fc8d87abc4e61f92ad000ad06677f0f7da45/TurmiteLean/Highways/LRLLLRRLRLL.lean) gives a separate exact example and a blank-start transfer theorem using fifteen turns. The present five-turn transfer starts from a prepared seed. The [earlier eight-letter proof](https://github.com/lcww1/turmite-field-atlas/blob/601b674e8d8c0b4d5d5c088b4eb677d3370e87f5/data/short-sweep/trillion/square/PROOF.md) motivates the check of all future reads, including the corners. This comparison makes no claim of priority.

## What the proof covers

The [induction](PROOF.md) gives the blank-start trajectory, visited counts and the finite-seed transfer. The [short-rule comparison](controls/README.md) explains the four-path lower bound. The [reproduction guide](README.md) distinguishes the native and Python checks, Lean geometry lemmas and 172 short-rule Golly 5.0 comparisons. The infinite dynamical claims depend on the finite computations and the written induction. Only the geometry has been checked in Lean here.
