# How long can two rotations stay on the same 52 cells?

**A Lean proof from a blank grid.** Take a word of length n consisting of n−4 left turns followed by RLLR. Start at colour K = n−1−p with p equal to 1 or 2. Equivalently rotate the word K places left and initialise each cell at colour zero. In that spelling the right turns occur at zero-based indices p and n−3+p.

A walk starts at the origin facing north. Coordinates increase east and north. It reads the old colour, turns, increments the colour modulo the word length and moves. A physical clock counts completed moves. The visited set includes the final head.

## The first difference

For n ≥ 8 compare lengths n and m > n, keeping p fixed. The heads and all raw departure counts agree through **4n + 32p** moves. The shorter walk then reads n−3+p at the origin facing north. It steps east, while the longer walk steps west. The increasing delay comes from laps of a unit square. [FirstRead.lean](FirstRead.lean) checks the two finite starts, proves the lap recurrence and verifies the rotation formula. The main theorem is `GapThree.gap_three`.

## A quadratic interval of constant area

For n ≥ p+12 put k = n−p−12, q = floor(k/3), r = k mod 3. Define

- S = 8n + 80 + 72p
- T(j) = S + j(4n + 36)
- B = T(q) + 4n + 9 + 4r.

The walk has visited exactly the same 52 cells at **every integer clock from S through B**, inclusive. At T(j) for 0 ≤ j ≤ q it is at the origin facing north. Each complete block adds n departures to each of four central cells and three departures to each of the twelve cells around them. All other counts stay fixed. No colour is changed in the centre after reducing the increments modulo n.

Each such block has eight right turns. The numbers of left turns preceding them are 17, 11, 0, 11, 4n−35, 11, 2, 11. In the next block, only 4r left turns precede the sixth right. At clock B the head is at (1,0) facing east with departure count n−3+p. The next step is south to (1,−1). B locates a departure from the repeated pattern. Both sites are still within the same footprint.

For n ≥ 32, B−S ≥ n². In particular, for **n = 1,000,000** the p = 1 phase has visited exactly 52 cells from move 8,000,152 through move 1,333,340,000,005. This example is calculated from the theorem. No million-letter trajectory was simulated.

## What the kernel checks

1. [Plateau.lean](Plateau.lean) gives an interpreter for a compressed trace. Each stretch means k full four-move left-turn circuits. It proves that the computed read conditions are sufficient for the physical walk, including the whole interval of possible k and block indices.
2. [PlateauCert.lean](PlateauCert.lean) checks the finite traces, the size of the supporting set, the changes in all departure counts and the three remainder cases by kernel reduction.
3. [PlateauLaw.lean](PlateauLaw.lean) composes the blocks. In namespace `GapThree.Plateau`, `blocks` proves the full state relation, `plateau` gives the time interval and the breaking pose, and `first_52` proves the quadratic lower bound. The visited-set identity between checkpoints follows by monotonicity, with no interpolation assumption.

The proof uses only Lean 4.34.1 and Std. The colour at a cell is the number of prior departures reduced modulo n. The model keeps an exact departure history, so returning to zero cannot erase a visit. The checked dependencies for the main results are propext, Classical.choice and Quot.sound. These theorems give an early mechanism for arbitrary lengths. They do not imply an eventual expanding square for every length.

## Reproduction

From a writable copy of this folder run the following with the pinned Lean toolchain and Python 3.11 or newer.

~~~sh
lake build
lake env leanchecker FirstRead Plateau PlateauCert PlateauLaw
python3 -B check.py
~~~

The separate [Python check](check.py) turns directly from literal rotated strings. It tests both phases at all lengths 8 to 128 and at 256, 244 replays altogether. [The clock table](clocks.csv) also includes formula evaluations for lengths 1,000 and 1,000,000. The blank cells for smaller n indicate that the plateau theorem does not apply there.
