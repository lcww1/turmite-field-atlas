# Four distinguishable expanding paths for the same rule

*Exploratory control study · 13 December 2026*

Any rule whose cyclic repetition starts `LRLLL` can follow **at least four permanently distinguishable clockwise expanding paths** when given different finite seeds. This includes `LRLL` and `LRLLL`. All four have the same limiting visited area per move, ¼. The distinction is visible in how often the head leaves individual sites. The lower bound concerns possible seeded trajectories. It gives neither a complete classification nor a prediction about which path a blank start reaches.

## Selection and previous work

Fifteen of the [236 oriented representatives](https://github.com/lcww1/turmite-field-atlas/blob/601b674e8d8c0b4d5d5c088b4eb677d3370e87f5/data/short-sweep/rules.csv) pass the five-turn test. The [comparison table](compatible.csv) identifies them, with exact source rows and mirror words.

- Seven were already displayed as squares. The [Highway Atlas roster](https://github.com/lcww1/turmite-highway-atlas/blob/d777db3ba801089c8569ac8eb30ad8950f8ba64f/data/coverage/evidence/non-highway-roster.csv) already lists all seven as clockwise squares.
- Seven others belong to the [92 paired long records](https://github.com/lcww1/turmite-field-atlas/blob/601b674e8d8c0b4d5d5c088b4eb677d3370e87f5/data/short-sweep/trillion/depth/fits.csv) and have compact labels there. These are `LRLLL`, `LRLLLL`, `LRLLLLL`, `LRLLLRL`, `LRLLLLLL`, `LRLLLLRL` and `LRLLLRLR`.
- The remaining word `LRLL` has a separate long record. Its cyclic repetition starts `LRLLL` even though the literal word has length four.

Corvid's [square-ring study in Tim McNamara's repository](https://github.com/timClicks/turmite-autoresearch/blob/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/experiments/archive/2026-10-square-ring-fillers/README.md#L213-L234) already reports different offsets at the same visit rate, nonuniform corner counts and finite transplants including reflected `LRLL`. The accompanying [P6 table](https://github.com/timClicks/turmite-autoresearch/blob/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/experiments/archive/2026-10-square-ring-fillers/results/p6_classes.csv) assigns ring(1) to the seven reflected squares. The checks below reproduce their seven areas at 134,217,728 moves and all 343 [short-sweep sample rows](samples.csv), 49 per square. The additions to these seven controls are the separate [formal eleven-letter case](https://github.com/lcww1/turmite-lean/blob/3f87fc8d87abc4e61f92ad000ad06677f0f7da45/TurmiteLean/Highways/LRLLLRRLRLL.lean) and the [twelve-letter case](../report.md). These comparisons make no priority claim.

## The nine traces

Use the [same two-lap certificate](../PROOF.md) for each trace. The entrance is the first northern arrival at the specified y. The [cut file](cuts.txt) gives word, y, upper and lower x cuts, then eastern and western y cuts. Each strip is four cells wide. The omitted rectangle is the initial box inset by 12 layers for the short seven, eight layers for the eleven-letter case and four layers for the twelve-letter case.

| Source word | Entrance move | y | Width × height | Duration | New sites | 8 × limiting vector |
|---|---:|---:|---:|---:|---:|---|
| `LRLLLR` | 61,880 | 64 | 127 × 127 | 4,028 | 1,020 | (12, 10, 12) |
| `LRLLLLR` | 65,672 | 64 | 129 × 131 | 4,124 | 1,044 | (10, 10, 8) |
| `LRLLLRR` | 70,280 | 64 | 130 × 130 | 4,124 | 1,044 | (10, 16, 14) |
| `LRLLLLLR` | 654,772 | 64 | 127 × 127 | 4,028 | 1,020 | (12, 12, 14) |
| `LRLLLRRL` | 65,052 | 64 | 130 × 131 | 4,140 | 1,048 | (10, 10, 8) |
| `LRLLLLRR` | 62,780 | 64 | 127 × 129 | 4,060 | 1,028 | (10, 10, 8) |
| `LRLLLRRR` | 62,652 | 64 | 127 × 129 | 4,060 | 1,028 | (10, 10, 8) |
| `LRLLLRRLRLL` | 2,678 | 13 | 29 × 28 | 876 | 232 | (10, 10, 8) |
| `LRLLLLLLLLRL` | 17,582,860 | 44 | 90 × 89 | 2,828 | 720 | (10, 10, 8) |

[Native checks](checks.log) and an [independent Python replay](series.py) agree on all nine cases, with 18,101 image comparisons in each implementation. The Python replay tracks raw counts and visit flags, while the native check tracks colours and visits. The [full table](output/series.csv) gives the finite inputs to the arguments below. All blocks enlarge the box east, south, west and north twice. Every added strip passage has exactly four reads each at raw indices 0 through 3, with no higher read. All corner reads also have index at most four.

For width W and height H at a two-lap entrance, the duration is D = 16(W + H) − 36 and the gain is G = 4(W + H) + 4. These identities hold at the nine checked entrances. Both dimensions increase by four, raising D by 128 and G by 32 as required by the strip counts. Thus at successive two-lap entrances 4A − t rises by 52 and WH − A rises by 12. These identities apply at the chosen phase of each original blank-start example. Prepared starts have their own initial visited history.

## Why four different paths persist

For a head path beginning at local time zero let Nⱼ(t) count the sites from which the head departs exactly j times in moves 0 through t−1. This uses only the path, with no dependence on the colours used to encode it. The last column is

**8 limₜ→∞ (N₂(t), N₃(t), N₅(t)) / √t.**

Let mᵢ count departures in the reference block with exactly i prior departures from that site, *including* the initial blank-run history. Let Hᵢ(t) accumulate these counts over the subsequent t moves. By the raw-count induction, each reference block repeats with eight extra balanced passages per increment in the block index. After n complete blocks, t = nD + 64n(n−1), and

- Hᵢ(t) = nmᵢ + 16n(n−1) for 0 ≤ i ≤ 3
- H₄(t) = nm₄ and H₅(t) = 0.

Now compute H′ᵢ using only departures since local time zero. The initial history affects a finite set of sites. For any i, each such site contributes at most once to either count, so H′ᵢ − Hᵢ is bounded independently of t. Since each site's local indices start at zero and are consecutive, Nⱼ(t) = H′ⱼ₋₁(t) − H′ⱼ(t) for j ≥ 1.

The common quadratic terms cancel for j = 2 and 3. For j = 5 the only unbounded term is H₄. At a time inside the next block, all completed 16-move passages cancel in the same differences. There is at most one incomplete passage and a bounded total length of translated corner portions. The errors in these differences are therefore bounded even at arbitrary intermediate times. Since t = 64n² + O(n), the stated vector equals

**(m₁ − m₂, m₂ − m₃, m₄).**

The finite histories of two paths agreeing after a fixed time shift and lattice isometry could change these counts by only bounded amounts. Their limiting vectors would coincide. The first four rows have different vectors, ruling out such eventual agreement. Equal values in any remaining rows are inconclusive.

The [finite-seed construction](../PROOF.md) applies separately to each source, since after its entrance the raw reads are confined to 0 through 4. For a fixed target rule with repeated prefix `LRLLL`, put the source entrance counts modulo the target length on the closed set of required sites. Leave all other cells zero and retain the source pose. Positions can be translated together with the seed to place the starting head at the origin. Thus all four limits are attainable by that same rule. This lower bound leaves open how many other paths exist.

The [eight JSON examples](output/) instantiate the first four rows for both `LRLL` and `LRLLL`. A [full-state check](matches.csv) compares each to Golly 5.0 and the pinned CPU bridge at nine local times, through four two-lap blocks. These 72 checks supplement the 100 in the twelve-letter study. They confirm finite states only. The departure statistics and visit claims use the recorded paths and the induction.
