# Transverse space needed by LRL

A walk cannot keep supplying successive entrances if it is confined to an eight-row band that keeps shifting monotonically up or down by unit steps. This obstruction is independent of the radius cap. It holds for a finite initial colouring, any initial heading and every positive power of LRL, by projecting colours modulo three.

Rotate by a multiple of 90° so a translating tail has drift (D,E), with D > 0 and |E| ≤ D. Measure span as maximum minus minimum over the head positions of a full period.

* If E ≠ 0, the span of **y − (E/D)x is at least eight**.
* If E = 0, the span of **y is at least seven**, so at least eight rows are needed. At equality every sufficiently distant column must visit **both extreme rows** before the first arrival 14 columns farther east.
* A further bound below applies to shallow rational slopes. For example a drift of (100,3) needs span at least 802 for 100y−3x.

These tests exclude entire classes of possible translating tails. They give no upper bound on the rate of useful writes in wider bands. The [replacement requirement](../../) still applies there under the radius-seven hypothesis.

The [paired-turn argument](PAIRS.md) bounds how often the head can move back into a column while retaining an untouched active site. In an eight-row strip the bound is 24 such returns per gap.

## Finite profiles

Choose a vertical cut sufficiently far east that the region beyond it starts blank and has not been reached by any exceptional prefix before the proposed confinement. Translate its first column to x = 0. A profile gives each column a bottom row b(x) and h consecutive allowed rows starting there. Set b(0) = 0 by translation. A step digit 0, 1 or 2 means a change of −1, 0 or +1 in b. Thus 13 digits specify 14 columns.

The movement axis and the parity of x+y both alternate at every step. At a given column, arrivals from the west therefore always have the same row parity. Call this parity relative to the bottom of the first column the phase. The following profiles cannot support even a first advance to x = 14 without going outside the allowed rows somewhere in the panel. Nothing is required of the walk to the west of the panel.

| Rows | Entry phase | Initial steps | Remaining steps |
|---:|---:|---|---|
| 8 | either | down | down or flat |
| 8 | even | up | up or flat |
| 8 | even | flat, up | up or flat |
| 8 | odd | up four times | arbitrary |
| 7 | odd | flat seven times | arbitrary |

Start with the empty tape inside the panel. Try every allowed arrival row of the specified parity at x = 0, with heading east. Turn according to the old colour, advance that colour modulo three and move one step. A row violation closes this branch. An exit west saves the entire panel tape and permits a new entrance at any allowed row. Continue until all saved tapes have been processed. Exterior movement cannot change the panel. Every actual sequence of entries therefore appears among these choices. Merging identical tapes is exact since no timing, age or exterior constraints are used. A step reaching the column just beyond the tested profile, even outside its possible rows, aborts the check. A guard failure also aborts.

The [375 receipts](bands.csv) include 373 prefixes for the first three rows of the table and two individual tests for the last two rows. A shorter prefix suffices when the head cannot reach the column immediately beyond it. The verifier tests every 13-digit completion of each monotone family for exactly one covering prefix. The single profiles already prevent reaching offsets five and eight respectively. Across all tests the searches process 13,056,409 tapes, counting each profile separately, and 283,758,274 departures. The largest excursion takes 313 moves and the largest offset reached is 13. These are external finite computations.

## Consequences for whole bands

Suppose the head reaches arbitrarily large x. Consider an eventually confining band of eight consecutive integer rows per column. Let b be its bottom row, with steps all down or flat, or all up or flat. Infinitely many downward steps contradict the first profile. If there are infinitely many upward steps and infinitely many flat steps, there are arbitrarily late flat steps immediately followed by an upward step. At such a rise, an even phase contradicts the second profile. With odd phase, move the cut one column west. The bottom there is the same, and the phase switches to even. The third profile gives the contradiction. If the steps are eventually all upward, the second or fourth profile applies.

Thus such a band must eventually be horizontal. In particular, a strip of slope s with 0 < |s| ≤ 1 and span less than eight in y−sx cannot confine the walk. Its lower bounding line rounded up gives an eight-row envelope whose bottom has infinitely many nonzero steps. This includes irrational slopes.

For a horizontal band of only seven rows, choose the cut parity for the last profile. For eight rows numbered 0 through 7, if a sufficiently distant column omits row zero, use rows 1 through 8 there and 0 through 7 in the following columns. This is the first profile. If a column with odd arrival rows omits row seven, use rows −1 through 6 there and 0 through 7 subsequently. The relative phase becomes even, so the second profile applies. This forces a top-row visit in every column with odd arrival rows.

To see why the top row is visited in the remaining columns as well, consider the first visit to (i,7) in a sufficiently distant column with odd arrival rows. The incoming axis there must be horizontal. The site was initially blank. An eastward arrival would turn left and leave the strip to the north, so the first arrival must be westward, from (i+1,7). These pairs cover both parities of sufficiently distant columns. The forced visits in column i occur before the first arrival 14 columns farther east. The argument for the remaining top-row sites only uses the left neighbour, so it preserves the deadline.

## A stronger estimate at shallow slopes

Write E/D = ±A/B in lowest terms with 0 < A/B ≤ 1/2. Let W be the integer span of By ∓ Ax on the translating tail. Then

    W ≥ 8B − 1 + ⌈A / ⌈15A/B⌉⌉.

In particular W ≥ 8B + A − 1 if 15A ≤ B. The estimate is immediate if W ≥ 9B−1. Otherwise the previous result gives 8B ≤ W ≤ 9B−2.

Take the tight strip bounded by the minimum and maximum normal coordinates. The bottom row of each column is its lower line rounded up. The bottom takes exactly A unit steps per B columns, and there are at most ⌈15A/B⌉ steps in any 15 consecutive steps by rounding. No two unit steps are adjacent at these slopes. Every column has eight or nine available rows. In one period of B columns, the integer residual of the bottom row above the lower line in normal coordinates takes each value 0 through B−1 once, since A and B are coprime. A column has nine rows precisely when this residual is at most W−8B. Thus exactly W−8B+1 columns have nine available rows.

For every sufficiently distant unit step from column i to i+1, some column from i−1 through i+13 must have nine available rows. Otherwise a downward step gives the first profile at i. An upward step gives the second at i or, since the preceding step was flat, the third at i−1. Each nine-row column can witness at most ⌈15A/B⌉ unit steps. Count modulo B, counting window positions with multiplicity if B is small. This gives A ≤ (W−8B+1)⌈15A/B⌉ as claimed.

## Reproduction

Run with Python 3 and a C++17 compiler. The default checks coverage and selected profiles. The second command replays every profile in both programs.

    python3 -B verify.py
    python3 -B verify.py --full

[packed.cpp](packed.cpp) stores ternary columns and processes a queue with vector headings. [bytes.cpp](bytes.cpp) uses a byte per site, compass headings and a stack. Both compare full keys in their hash tables. The counters include the last move into an excluded row or back across the cut. Neither calculation assumes an undiscovered period or a return-radius deadline.
