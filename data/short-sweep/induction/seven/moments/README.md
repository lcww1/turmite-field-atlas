# How far inside the cut must earlier writes be reused?

Suppose LRL crosses from (−1,0) to (0,0), reaching the latter at relative clock zero with eastward heading. The initial head and finite paint were west of the cut. The half-plane x ≥ 0 could have been visited many times before this crossing. Suppose the walk stays on the far side and is quiet at seven. This means that at a nonzero read, all positions since the preceding departure from that site lie within distance seven in maximum norm. For the first read of a site since entry, the tests use the positions from (−1,0) onwards.

Let S be the set of sites in the far half-plane whose first read since entry is nonzero, counted once each. Write d for the x coordinate of a site. Every such site has 0 ≤ d ≤ 6. The following conditions strengthen the size and projection restrictions on S.

| Condition on the sites already read | Last query clock | Before first arrival at x | Binary forks |
|---|---:|---:|---:|
| [At least four with d ≥ 3](three.csv) | 852 | 17 | 544,448,513 |
| [At least eight with d ≥ 2](two.csv) | 911 | 18 | 2,531,377,127 |
| [Sum of d+1 at least 41](moment.csv) | 848 | 18 | 1,213,011,471 |

Each deadline works separately. If the walk remains quiet and inside through the arrival immediately following the listed clock, the condition already holds by that clock. Reaching the indicated depth while quiet and still inside also forces it before arrival, even if the read at that depth lies outside the window. The three statements need not refer to the same first few sites.

On the physical walk, the preceding departure from each such site was before the crossing. The resulting first return uses at least 2(d+1) horizontal steps because the trip passes through x = −1. Axis alternation and checkerboard parity give an equal number of vertical steps. Thus the third condition forces **at least 164 moves of summed return ages**. The time intervals overlap. This sum gives no 164-move lower bound on any individual return.

In particular these conditions apply after every sufficiently distant last crossing in the direction of positive drift of a hypothetical translating path with an eventual radius-seven cap. For an exact power of LRL use colours reduced modulo three. The computation concerns the restricted cap and does not exclude it.

## Proof and replay

The three searches impose a budget on the weights of first nonzero reads. Use weight one for the indicated range of columns and zero elsewhere in the first two cases. In the third case use d+1. The excluded budgets are respectively 3, 7 and 40. The [line-clock implementation](weighted.cpp) and [crossing-counter implementation](walk.cpp) extend the half-plane test with the LRL right-face parity condition. The head crosses a diagonal of the right-face graph exactly on L, when occupancy toggles. Thus at entry the four corner bits on each wholly interior right face have even sum. A compatible XOR potential on the opposite faces follows by integrating those bits, as in the [Lean construction](https://github.com/lcww1/turmite-lean/blob/2779a226f0f28e9bf6b8808dbb653abec9602576/studies/radius-induction/Gate.lean).

Only forced initial colours incur a cost. A first right turn charges immediately because the initial colour is 1. If the first turn is an unrestricted L, the initial colour might be 0 or 2. Defer the weight until the second read. Then a right turn proves initial 0, and a left turn proves initial 2 and incurs the weight. A compulsory zero at that second read also proves initial 2. If the remaining budget is smaller than the site's weight at the first read, the only possible initial colour is zero. Ignoring unresolved L choices can underestimate the cost of a partial path, which is safe for excluding a continuation with the specified upper budget.

Both searches agree on every row of each 1,024-job partition. The ten binary choices are taken low bit first, 0 for R and 1 for L. Only the job with zero remaining high bits owns a shared shallow decision or terminal. Query counts include repeated prefix work. The conflicts column combines parity contradictions and budget excesses. The other terminals are exits and known nonzero reads beyond the cap. A guard is a failure. The finite searches are external to Lean.

Run from this directory with Python 3 and a C++17 compiler. The quick check verifies the partitions, tree counts, deadlines and selected jobs in both implementations. The full check recomputes all 3,072 rows twice.

```sh
python3 -B verify.py
python3 -B verify.py --full --jobs 3
```
