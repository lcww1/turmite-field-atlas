# How far must the ant go before it comes back?

[Explore nine first returns](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/returns/) · [Bounds CSV](bounds.csv) · [Proof criteria in Lean](https://github.com/lcww1/turmite-lean/tree/a74e6c8a26c4624b93f7ce435c37ad01c7f6cac1/studies/return-excursions) · [Open problems](https://lcww1.github.io/turmite-highway-atlas/open-problems.html#short-bounds)

All nine rules below and every exact positive power force **infinitely many first returns to distinct cells after leaving the 7 × 7 square around the cell**. Each ends by reading a nonzero colour. The theorem holds from any finite initial colouring, including blank. It gives no fixed recurrent site.

There is also an infinite sequence of nonzero reads at distinct cells whose ages meet the lower bounds below. Age counts moves since the immediately previous departure from the cell. The two sequences need not coincide. These finite lower bounds alone do not force arbitrarily large ages.

**Update, 31 December 2026.** For [LLLRR](https://github.com/lcww1/turmite-lean/tree/9b4d631c229ab18913abc1131300162fc13b6da5/studies/lllrr) a separate proof from every valid finite seed gives arbitrarily late first returns with age and radius exceeding any prescribed thresholds together. Some fixed site also recurs. The other eight roots in the table are [still open from blank](https://lcww1.github.io/turmite-highway-atlas/open-problems.html#OP-08).

| Rule | Age at least | Columns per age witness | Radius / columns per witness | Forced returns K | Period factor S | Diagonal span at least |
|---|---:|---:|---:|---:|---:|---:|
| LRL | 48 | 8 | 7 / 16 | 16 | 66 | 12 |
| LRR | 44 | 11 | 4 / 7 | 14 | 58 | 10 |
| LRLL | 44 | 7 | 4 / 6 | 14 | 58 | 10 |
| LRRR | 40 | 8 | 4 / 7 | 14 | 58 | 10 |
| LLLRR | 36 | 6 | 4 / 6 | 26 | 106 | 10 |
| LLRRL | 36 | 6 | 4 / 6 | 21 | 86 | 10 |
| LLRRR | 36 | 7 | 4 / 7 | 18 | 74 | 10 |
| LRRLL | 36 | 9 | 4 / 6 | 14 | 58 | 10 |
| LRRRL | 36 | 8 | 4 / 6 | 14 | 58 | 10 |

For LRL the [boundary calculation](../induction/six/) forces radius at least seven within each fresh band of 16 columns and in every 3,636,021 moves from blank. The earlier [radius-six return in 14 columns or 105,850 moves](../induction/) and radius-four return in seven columns still hold.

## What the numbers mean

* The [age](age/) and [radius](radius/) proofs start at a vertical cut beyond the head and all initial ink. Before the first advance across W new columns, the walk must complete a qualifying return based in those columns. The intermediate path may leave the band. The result rotates to all four directions. A mixed rule escapes every finite set, so successive disjoint bands give infinitely many disjoint time intervals. Two separate programs agree on each computation, covering 60,460,138 age states and 56,023,363 radius states across the nine rules.
* At a [fresh half-plane](returns/), each of the first K entries, if made, must exit again. This bounds every translating tail of period P and displacement (dx,dy) by **P ≥ S max(|dx|, |dy|)**, where S = 4K + 2. For example LLLRR would need at least 212 moves to translate two cells in either coordinate. There is no onset or period cap.
* A tail cannot fit into [six consecutive rows or columns](axis/). For LRL and its powers the [new panel test](../induction/seven/renewal/upper/strips/) also rules out seven. A mixed rule cannot remain in a finite box, so confinement in one coordinate would force unbounded advances along the strip in at least one direction. Rotate that direction to the east. The [diagonal result](diagonal/) bounds the span of x+y or x−y, measured as maximum minus minimum. The [oblique test](oblique/) gives a width bound for every other slope and an upper bound on the period relative to drift for a given nonaxial width. These restrictions allow wider, slower highways.
* [Actual trips](trips/) give 273 exact finite examples. An LRR trip from a retained checkpoint reached radius 38,988. The first nine examples can be replayed directly from blank on the web page. [Exterior modifications](local/) can delay first returns and nonzero reads at the origin arbitrarily while preserving a fixed interior taken from each blank walk. They use a different finite exterior for each delay.

## Where an unbounded proof could enter

The Lean criterion allows the return site to vary. To rule out a highway it suffices to force a first return with unbounded radius somewhere in arbitrarily late parts of the walk. One concrete target is to show that for **each** radius r the half-plane search in [radius](radius/) must stop or return before some depth W(r). This would give unbounded ages even outside any finite exceptional region. For LRL the [radius-six calculation](../induction/six/) forces excursions beyond the radius-six square. The [next step](../induction/seven/) is to exclude an eventual cap of seven. Search exhaustion at a larger r would be inconclusive. Even a counterexample to that stronger half-plane statement might depend on re-entries unreachable from blank.

The table uses mathematical arguments and external finite searches. The [Lean development](https://github.com/lcww1/turmite-lean/tree/a74e6c8a26c4624b93f7ce435c37ad01c7f6cac1/studies/return-excursions) proves the general equivalences and a quantitative test for diverging turn histories. It does not check these exhaustive state spaces.

## Verify

Use Python 3.10+ and a 64-bit C++17 compiler from this directory.

```sh
python3 -B verify.py
python3 -B verify.py --full
```

The first command checks agreement of archived searches and the derived table, tests controls, reruns the axis test and replays short blank examples. The second recomputes the supporting exhaustive searches sequentially, the CPU local comparison and longer blank examples. Allow about 24 GB of free memory. The separate [trip commands](trips/) reproduce the long observations, and the [local study](local/) gives the optional Vulkan check. Use the separate [induction checks](../induction/) for the new LRL thresholds. These measurements are independent of the infinite claims.
