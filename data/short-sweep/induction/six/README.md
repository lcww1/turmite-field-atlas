# LRL cannot keep nonzero returns within radius six

**Every 3,636,021 consecutive departures from blank include a nonzero first return after a trip of radius at least seven.** Every fresh band of 16 columns crossed forces such a read based in that band. Thus the returns happen arbitrarily late at distinct cells. These conclusions apply to LRL and its positive powers, including LRLLRL. They leave unbounded ages and recurrence to any particular cell open.

[Inspect the first trip](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/returns/#LRL-first) · [Summary](bound.csv) · [All 32,768 partitions](r6.csv) · [Lean proofs](https://github.com/lcww1/turmite-lean/tree/2779a226f0f28e9bf6b8808dbb653abec9602576/studies/radius-induction) · [Next obstruction](../seven/)

A clock labels a departure, before the read, turn, increment and move. A first return joins two consecutive departures from the same cell. Radius is the largest change in either coordinate relative to the cell during that trip. A window is **quiet** at six if, at every nonzero read, all positions since the last departure from the same site are within six of it. For a first visit in the window, test every earlier position in the window. A departure before the window may therefore start the trip.

## What was checked

At a crossing, take the incoming step to be from (−1,0) to (0,0) by translation and rotation. Continue until the head returns to x < 0. Allow earlier visits to the far side. Require that the walk began strictly behind this cut with no paint ahead, and that the portion starting with the pre-entry position is quiet. There are two restrictions on the initial colours the head can read.

1. **Memory.** An unseen cell must read zero unless it is within six of every position from (−1,0) on. So the only initial nonzero reads are in 0 ≤ x < 6 and |y| ≤ 6. A repeated query checks distance only since the previous departure. Equivalently, move a seven-by-seven square one step only when the head would leave it. A write is retained exactly until the first position at distance seven. A discarded nonzero cannot be read again in a quiet window. The checkers implement this recurrence by line crossings, retaining the actual colour to catch forbidden rereads.
2. **Boundary parity.** A nonzero-colour bit toggles exactly at an L turn. The unit face to the right of the incoming edge stays fixed on R and moves diagonally across the departure site on L. Thus the four corner bits of each right face, plus the indicator that the head is attached to that face, have constant sum modulo two. At entry the attached face straddles the cut. Every right face wholly ahead has even corner sum.

This last law yields a simultaneous assignment of bits to the opposite class of faces. Label a face by its lower-left corner. At an even site (x,y), the initial nonzero bit is the XOR of the potentials at (x−1,y) and (x,y−1). At an odd site use (x−1,y−1) and (x,y). The [constructive proof](https://github.com/lcww1/turmite-lean/blob/2779a226f0f28e9bf6b8808dbb653abec9602576/studies/radius-induction/Gate.lean) extends the potential column by column. We impose equations only for **queried** initial colours. Unseen paint can be essential to parity. Setting it all to zero at the moment of crossing would be unsound.

### Reading an uncertain cell

* A first R means initial 1 and writes 2. A first L permits initial 0 or 2 and writes 1 or 0 respectively. If the first read must be zero, take L, bind bit zero and write 1.
* At a second read following an ambiguous L, an R proves the initial colour was 0. An L proves it was 2. When the second read must be zero, only the latter case survives. Both choices now have known phase.
* Reject a known nonzero read beyond six, or an inconsistent potential equation. Stop normally on returning through the cut. Leaving an ambiguity unresolved until the next read only enlarges the search.

[potential.cpp](potential.cpp) uses the latest time on each coordinate line and a reversible forest of XOR equations. [epochs.cpp](epochs.cpp) counts outward crossings of offset lines, stores explicit equivalence classes and recolours the smaller class on merger. Neither discards branches by a similarity test. Both abort on a clock guard, and the second also aborts on leaving its coordinate panel. A guard failure cannot count as a closed branch.

Both searches agreed on every counter and maximum for **all 32,768 jobs** across the M2, M5 Pro and Ryzen. The first 15 binary choices specify a job, least significant bit first, 0 for R and 1 for L. For earlier terminals and branch counts only the job with zero unused high bits owns that prefix. The query column counts actual work including repeated prefixes. At cap five the parity filter reduced the earlier 8,104,645,420 branch points to 71,384,696.

The searches found **113,613,451,955 binary branch points**. Their 21,018,657,977 normal exits, 12,717,348,700 forbidden nonzero reads and 79,877,445,279 parity conflicts add up to one more than the branch count. They made 1,262,002,951,519 queries apiece including shared prefixes. **No branch survived.** The deepest position was x = 15, and the latest query was at clock 780 after entry. These maxima include stopping positions. See the [second implementation notes](EPOCHS.md).

[Two explicit finite starts](witness/) attain depth 15. One also reaches the final query clock. They test the sharpness of the tree statistics for freely chosen paint. Neither seed is claimed reachable on the blank walk or after an initially clear cut.

The [third checker](regions/) tests distances against intervening positions and parity by connected regions. It agrees through cap five and on 132 predetermined cap-six jobs, also under undefined-behaviour checks. This sample is supplementary. Lean proves the moving-square lifetime, conservation, construction and `CutBarrier r ↔ Barrier LRL r` at every radius. The finite searches and the following time estimates are external to the Lean kernel. The unconditional kernel-checked radius guarantee remains four.

## From depth to a forced return

**A new band.** Take a line beyond the starting head and all finite paint. Before first reaching column 16 relative to the cut, take the last crossing into column zero. It must reach depth 16 before exiting. If no qualifying read has occurred in the band, the entry is quiet up to that arrival. Every nonzero read there has an actual preceding departure, even if it predates the crossing. The maximum depth 15 contradicts the arrival. This works in all four directions, and a mixed walk leaves every finite box. Disjoint bands therefore give distinct base cells, with both ends of a trip after any specified time if the band is far enough.

**A window anywhere.** The original starting face can lie on the wrong side of a cut through a later window. To avoid this issue, suppose two positions in chronological order have displacement at least 23 in one coordinate, directed east after rotation. Restart at the earlier position, now (0,0), erasing all paint at x ≥ 7. This preserves every move up to the other position. The first departure from any erased site had to read zero because it was more than six from (0,0). Apply the entry search at the last crossing from x = 6 to x = 7 before reaching x = 23. The reset start is strictly behind this cut. The arrival would be at depth 16, even if no read is made there. Thus both coordinate spans of any quiet window are at most **22**.

**How many shifts?** The [boundary argument](zigzag/) assigns each confirmed reversal of seven units to previously unused sites on its extreme line. The first read there is zero, and the two ends of a component of reflecting turns are left nonzero and become unavailable. Counting sites gives at most 3,201 blocks in fixed squares. Accounting for incompatible final turns on crossing row and column pairs gives 2,641 blocks, hence at most **2,640 unit shifts**.

**How long?** [Signed edge charges](moving/) cancel on internal edges of the moving square. The two endpoints and the initial and final colours cost 3,604 moves. A shift costs at most 1,315 more. An evicted nonzero costs at most 304 once per physical site. Thus the quiet duration is at most

    3,604 + 1,315 × 2,640 + 304 × 23² = 3,636,020.

One further departure forces a violation. This is an upper bound, with no claim of sharpness. From blank this violation is a true nonzero return. For finite paint use windows after the last first visit to an initially painted cell that is ever read. For powers reduce the colour modulo three. A nonzero projected read is nonzero in the literal word.

## An example and a replay

The [first example](first.csv) leaves (0,−2) at clock 100, reaches (1,5) at 162 and (0,5) at 163, then reads colour 2 at (0,−2) at 204. LRLLRL reads 5. We checked Golly 5.0 RuleLoader against TurmiteCore at all 204 successive endpoints for each literal word, starting from the same blank north-facing head. The trip follows from the head trace. No visited history is inferred from the final paint. [trace.py](trace.py) recomputes the state hashes and the face invariant. Each trace digest hashes the 205 newline-terminated SHA-256 strings of the canonical states including the seed. This small check concerns semantics only.

From this directory, use Python 3 and a C++17 compiler. The quick check verifies receipt hashes, partition completeness, binary tree counts, small unsplit and split controls, a 64-job sample, clocks and arithmetic. The full run recomputes both trees, the controls and the independent region checks. Each program can also take a half-open range of jobs.

```sh
python3 -B verify.py
python3 -B verify.py --range 1344 1408 --jobs 2
python3 -B verify.py --full --jobs 4
```
