# The late LRLRRR entrance and four expanding walks

The [Lean study](https://github.com/lcww1/turmite-lean/tree/daa78c05a96bcf2d696c5e1974a9f35bafd7d0d2/studies/short-exclusions) proves from blank that `LLLLLRLL`, `LLLLRLLL`, `LRRRLLLR` and `LLRRLRLL` have no translating tail. Three use expanding square circuits. The last advances west along a widening strip. This directory supplies the **external entrance** needed for the fifth exclusion, `LRLRRR`. The original observations in [rules.csv](../rules.csv) remain fixed.

## Why a later window matters

[T. S. McNamara’s sweeper](https://github.com/lcww1/turmite-autoresearch/tree/9f933d66bcbdf405a81095a7c95a655773cf95b4/experiments/archive/2026-10-rlrlll-macro-transition) proves continuation from a condition on an entire half-plane. Agreement inside a rectangle alone cannot establish it. At the first tested stage, the predicted rectangle already agrees. After 106 more cycles, the required exterior is also clear.

| Physical moves | Head (east, north), facing east | Model q, n | Window origin | Interior errors | Extra exterior cells |
|---:|---|---|---|---:|---:|
| 12,676,237,591 | (1552, 951) | 1, 1 | (−1552, −972) | 0 | 281,226 |
| 12,676,478,447 | (1870, 1057) | 2, 107 | (−1870, −1077) | 0 | 0 |

We count completed steps from a blank lattice with the head at (0, 0) facing north. Each step turns according to the current colour, advances that colour modulo six, then moves. The fixed conversion from atlas `LRLRRR` to model `RLRLLL` is (X, Y, H) = (−x, −y, −d mod 4) for headings N, E, S, W numbered 0–3. The model uses positive Y south. The Lean proof includes the conversion at each step.

At the second clock the constraint is X ≤ −1823, equivalently x ≥ 1823. All **11,667** nonzero colours match, including their positions. Every other site in that half-plane is zero. The sparse snapshots list time, head and heading on the first line, followed by each nonzero x, y and colour there. The model windows list relative head position, heading and row count, then one string per row. The left edge is three columns left of the model origin.

The conditional theorem gives x = 1870 + 9j at clocks 12,676,478,447 + j(10,630 + 108j). A translating tail would have a fixed x increment per period. Taking three late samples spaced by that period in j gives two unequal multiples of the period in time but the same positive gain in x.

## Reproduce the comparison

From this directory run the first command for the saved evidence or the second for three complete blank replays. The full check requires a C++17 compiler and uses fresh temporary storage. The last command also checks the window export against the pinned Lean model with the two repositories in adjacent directories.

```sh
python3 -B verify.py
python3 -B verify.py --full
python3 -B ../../../../turmite-lean/studies/short-exclusions/sweeper/check.py --windows .
```

* [Dense literal replay](entrance.cpp) writes the whole constrained nonzero support at each test clock. [The comparison](check_entrance.py) checks both supports and all colours against the [first](q1-n1.txt) and [second](q2-n107.txt) windows.
* [Reflected replay](independent.cpp) simulates the model rule directly and checks the later plane with a separate transition table. Both dense implementations reject boundary crossings.
* [Tiled replay](audit.cpp) uses a vector heading and 64-bit raw departure counts in allocated tiles. The sum of all counts must equal the physical clock. It reconstructs both comparisons independently, including the failed control. [Audit output](audit.txt) · [Comparison](plane-check.txt) · [Hashes](SHA256SUMS)

The quick check also inserts one extra painted cell beyond the later window and requires rejection. The replay implementations, window export and finite comparison are outside Lean’s kernel. No finite search horizon alone excludes a highway.

## Independent endpoint cross-check

[Five endpoint receipts](endpoints.csv) record a separate Golly 5.0 RuleLoader comparison against TurmiteCore (commit `6ad665468715c47fcc693e4e8adc3d963a3b100f`) and a sparse Python walk. All three agreed after 100,000 physical moves on each literal, heading, head and every nonzero cell. These are endpoints only. Golly visited history was not measured.

The digests use an ASCII JSON object with keys `format` (`turmite-golly-state-v1`), `rule`, `step`, `head` ([x, y, direction, 1]) and `cells` (nonzero [x, y, colour] triples sorted by y then x). Sort keys lexicographically, omit spaces and append one LF. [The offline check](endpoints.py) reproduces these digests without requiring either engine.
