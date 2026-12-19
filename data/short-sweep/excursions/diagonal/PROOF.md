# A diagonal strip obstruction independent of period

Take a mixed L-initial rule on a tape with finitely many nonzero cells. Let m be the length of its initial L run. Let ℓ count the Ls between the first R and the next R in the infinitely repeated word. Consecutive Rs give ℓ = 0.

**Theorem.** If the head eventually stays in a strip of diagonal width at most five, then ℓ = m. Here width means the largest minus smallest value of x+y or of x−y on the tail, measured on the actual head sites. A translating tail with displacement parallel to a diagonal is one application. The proof imposes no bound on onset, period or longitudinal speed.

| Words | m | ℓ |
|---|---:|---:|
| LRL | 1 | 2 |
| LRLL | 1 | 3 |
| LRR, LRRR, LRRLL, LRRRL | 1 | 0 |
| LLLRR | 3 | 0 |
| LLRRL | 2 | 0 |
| LLRRR | 3 | 0 |
| LLR, LLLR (controls) | 2, 3 | 2, 3 |

Thus each of the nine target roots and every literal power requires diagonal width at least six for any such tail. LLR and LLLR attain width four from blank. The theorem does not decide wider strips or any other drift direction.

## From sites to faces

By the mixed-rule [escape theorem](https://github.com/lcww1/turmite-lean/blob/2f9e597075ba7234190c3e9b0aa0c8505f4b1632/studies/short-powers/Memory/NoTrap.lean), the head cannot stay in a finite set. In a diagonal strip at least one longitudinal direction is therefore unbounded. Choose it as east. No convergence in that direction is needed.

Attach the head to the unit face left of the incoming directed edge. These faces all have the same checkerboard parity. The current vertex is shared by two diagonally opposite such faces and is called their gate. L keeps the face, R transfers to the other face. The next gate in either case is the next corner counterclockwise on the resulting face. Face centres form a square grid with axes along the original diagonals. Label the gates E,U,W,D in counterclockwise order starting east. A transfer across E arrives at the next face through W, so the next test there is D.

Let q be the transverse coordinate x+y or x−y, with sign chosen so the face axes E,U are positively oriented. Suppose a ≤ q ≤ b along the tail. Each attached centre has the same q as one endpoint of the incoming edge. Far enough east, the centre cannot have q = a or b. Indeed, an extreme site can only have arrived from the interior and must depart back into it. The incoming axis is fixed on repeated visits by checkerboard parity. Hence the turn there is fixed, and it must be L since the first visit in this distant region reads blank. The left face used by both incident edges then has centre one level inside the extreme. This excludes a centre at either extreme. Earlier finite paint and the finite path before the strip condition can be put strictly west of the argument.

The possible centre levels have a common parity and are separated by two. With b−a ≤ 5, the interior interval [a+1,b−1] admits at most two rows. We may enlarge to a pair of adjacent rows and forbid leaving them. Choose record advances sufficiently far east that every gate used below started blank and no earlier excursion approached the rows from outside.

## First transfer into a new column

Each exterior gate, U on the top row or D on the bottom, can only be tested from inside. It admits at most m tests, all misses (L). Consider the first transfer to a previously unreached column. Before this transfer the E gates of the preceding column can have been tested only from its west side. Reaching the first R there requires m misses and one more test.

On the bottom row each E test follows a D miss. There can be at most m such tests. Thus the first transfer must come from the top. Each of its m E misses was followed by a U test, so that top face's U allowance is exhausted. Any transfer back into it through E would force a forbidden U test. Another E miss there is also forbidden.

Write A for that old top face, B for the new top face. On B, the D,E,U gates are untouched. The W gate, shared with A, has just transferred. B starts with D,E,U,W in succession, continuing on misses.

* If ℓ < m, W transfers back on its (ℓ+1)st test, after at most m misses at each of D,E,U. This forces the forbidden U test on A.
* If ℓ > m, B completes m circuits of misses, then transfers down through D on the next test. Its U allowance is exhausted. On the shared gate between A and B the next letter is still L. That gate can never change again. Testing it from A would force a forbidden U test there. Testing it from B requires a preceding U miss on B, now impossible.

In the latter case consider the time before the next advance into a new column. B cannot be re-entered from the west or north, or from the still unreached east. To enter it from below, the shared vertical gate would require ℓ misses and a further test since its downward transfer. These tests would have to come from the bottom face, at U. Until the next advance each such U test follows an E miss there, and there are at most m of those since each bottom E test requires a bottom D miss. So re-entry from below is also impossible. Yet the next record advance requires B by the top-row argument. This contradiction leaves only ℓ = m.
