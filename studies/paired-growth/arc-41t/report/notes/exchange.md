# What the middle pair does

A pose specifies a cell and an incoming heading. Freeze the colours and follow just the turns. At each visited site, the two possible headings of the reachable parity point in opposite directions. Changing the turn exchanges their outgoing edges. Below, a circuit length counts poses.

## The calculation

Call the original lengths n at home and m on the other circuit. There are two distinguished consecutive poses A and B on the home circuit, and their opposites a and b on the other one.

First apply all other turn changes to the frozen successor map. This is a calculation on the final permutation. The moving ant must still read and write its colours in physical order. Suppose the intermediate map still has two circuits on the same union, A followed by B on the one containing home, and both a and b on the other. The home pose must lie outside the detached part.

Measure y along the second circuit from b to a, excluding b and including a. Exchanging the successors at the two middle sites sends B along that arc, and a closes it back to B. Home inherits the other arc. The two resulting lengths are

- detached, 1 + y
- home, n + m − (1 + y).

The home circuit takes the original second length exactly when y = n − 1. This works even when the preparation changed both lengths. If n = m the equality also holds for exchanges of equally sized circuits. The tables distinguish those cases. Preservation alone does not say which individual poses were transferred.

[Seam41](../lean/Seam41.lean) proves the two new paths, disjointness, conservation of the vertices and the length identities for arbitrary finite lists satisfying the arc conditions. [Prepare41](../lean/Prepare41.lean) uses the combined length of the original pair and checks the factorisation of the earlier twelve-move permutation. The 12 and 868 example passes through 4 and 876. Its arc has length 11. The proof does not assume the intermediate arc always equals the original one.

## How we tested it

The complete [two-switch census](../data/sizes41.csv) classifies by the original home trip length. The upper half of a trip is replayed to the next crossing. The reflected half supplies the rest at a home cut. The upper digit board is checked at every measured cut. A qualifying trip has exactly one upper turn change, at the last upper departure. Restoring the former turn there recovers the original successor map for this test. We trace the original and both resulting circuits.

- **internal** counts cases where the opposite already belongs to the home circuit. Revisiting the same site can delay the lower physical switch beyond the middle pair.
- **separate** counts cases where the opposite headings lie on different circuits outside home.
- **valid** counts the remaining cases. Each is tested against both measured output lengths. The labels lose and gain compare the new home length to the old second length.
- **keep** counts exact length preservation and **equalKeep** identifies the equal-length subset.

The [full-board sample](../data/multiple41.csv) uses a second C++ program. It walks both halves of each trip, compares all digits with the measured endpoint, and reconciles the two-switch counts. It also records trips with additional switches according to the [sampling plan](design.md). The delayed column counts upper final switches with a later lower switch. The mid column requires both physical middle switches. The remaining filters test the original orbit, the two opposite poses, closure under all swaps and the intermediate arrangement. The altered column compares arc lengths before and after preparation. Misclass counts errors that would arise by using the original arc instead. These tests concern a subset of trips and supply no general proof about how often it occurs.

## Small replays

Run [seam41.py](../examples/seam41.py) to step the 40-trillion board to seven early examples and the three preserving trips of length 52 or more. [prepare41.py](../examples/prepare41.py) checks the previous twelve-move trip and the first unequal-length preservation for every successful combination of length and switch count in sample block 0. The boards were extracted by replaying every move from 40 trillion without reflection. It verifies both ordered resulting circuits, including every pose in the detached arc. See [the table](../data/examples41.csv).
