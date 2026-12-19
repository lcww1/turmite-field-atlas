# A uniform temporal consequence for LRL

Every **105,850 consecutive departure clocks** on the blank LRL walk contain a nonzero read whose site was last departed before an excursion of radius at least six. The same assertion holds on every finite seed after a finite warm-up and for every exact positive power by reduction modulo three. The earlier departure may precede the chosen window. This gives a fixed lower threshold on radius, without proving unbounded radius or recurrence to any fixed site.

Use a window of T moves, positions z₀ through z_T, with the reads at indices 0 through T−1. Call the window quiet if for every nonzero read at j, every earlier position zᵢ in the window with no departure from zⱼ at times i through j−1 lies within maximum distance five of zⱼ. This definition tests first visits against the whole window so far. On a blank start each nonzero read has a previous departure. For a finite initial colouring, first visits to initially nonzero cells give at most finitely many exceptions. Thus a violation of quietness supplies the stated read.

## What the r=5 computation supplies

The exhaustive LRL entry tree has maximum penetration 13, with entry at depth zero, and latest queried clock 536 relative to entry. Both statistics include stopping positions. Apply it at any step of a quiet window by rotating and translating that step to the eastward crossing (−1,0) to (0,0). As long as the walk remains on the far side x≥0, an unseen cell can read nonzero only within distance five of the pre-entry position and of every position since entry. This follows by taking those earlier positions in the definition of quietness. The same reasoning applies from immediately after a previous departure for a previously seen cell.

Consequently a portion from entry through first exit, or through the window endpoint if earlier, lasts at most **536 moves**. For a complete exit, its last departure is at an odd relative clock because horizontal and vertical moves alternate. Hence that clock is at most 535. If the window ends inside, its arrival position is still reached by the tree, even if the read there would stop a branch. Its clock is at most 536. In either case all far-side positions have depth at most 13.

In particular the coordinate spans of any quiet window are at most **14**. For any two positions differing in one coordinate, orient the displacement positively along x. Use the last crossing from the first x level to the next before reaching the second position. The subsequent depth is the displacement minus one.

## Base case for a smaller square

For arbitrary initial and terminal positions and headings inside a 7 by 7 square, any LRL path remaining inside for T moves satisfies **T≤3,605**. This step does not require quietness.

Use the [signed edge construction](README.md), centring the square at the origin. Rotate by a quarter-turn if necessary so even sites have vertical incoming steps and odd sites horizontal incoming steps. Apply the corner sums only to the T−1 intermediate visits, leaving the first and last positions unpaired. The case T=0 is immediate.

Change the charges on the axes. At every (x,0) take horizontal charge 0 and vertical charge 1. At (0,y) take vertical charge (−1)^|y| and horizontal charge its complement to 1. Set λ=0 there and use the same outward recurrence off the axes. Now every local corner sum is at least one, including the origin. All internal steps between paired visits cancel. At most two charges on physical edges remain, one from each end of the path. With S the sum of |λ| and M the largest absolute charge on a physical edge in the square,

    T ≤ 1 + 2S + 2M.

The factor two on S follows from the arbitrary cyclic starting phase of LRL at each site. [quiet.py](quiet.py) checks every edge and corner using exact arithmetic. At radius three S=1,644 and M=158. At radius seven the same calculation gives S=12,081,540 and M=1,128,854, hence 26,420,789 moves in a 15 by 15 square. The induction below gives the much smaller bound for quiet windows.

## Induction on diameter

Let Q(d) bound the duration of quiet windows whose two coordinate spans are at most d. The preceding base gives Q(6)=3,605. For d from 7 through 14, stop at the first position where either coordinate span becomes d. If none exists use Q(d−1). Otherwise the preceding positions have both spans at most d−1, so this first record occurs by clock Q(d−1)+1.

Rotate and translate so the record is a westward arrival on x=0 and the earlier opposite extreme lies on x=d. No later step can reach x<0. Moreover the boundary line x=0 has never appeared before this arrival in the window. The first read at each of its sites must be zero, since the older x=d position is farther away than five.

All completed visits to x=0 are now pairs of equal turns, from a westward arrival to an eastward exit. Their vertical edges have alternating L and R labels by checkerboard parity. In one connected component of these edges, let nᵢ be the count on edge i and hᵢ=nᵢ for L or hᵢ=2nᵢ for R. Set outside heights to zero. Each vertex starts at zero, so the L count minus twice the R count is in {−1,0,1} there. Thus consecutive heights differ by at most one. The two end edges must be L, because their respective endpoints read L first. A component therefore has 2m vertices and

    hᵢ ≤ min(i,2m−i),      Σᵢ nᵢ ≤ ceil(3m²/4).

For the sum, the odd edges have label L, the even edges R. Summing the two parity classes gives the formula. For several components add these bounds, using that ceil(3m²/4) is superadditive on positive integers. A component with only a partial terminal pair is handled by ignoring the partial pair altogether, which leaves all earlier stack prefixes unchanged. There are at most d+1 vertices available in total.

Each pair costs two moves followed by at most 536 moves in x≥1 by the entry tree. Allow two more moves for any terminal fragment of a pair. Thus a valid bound is

    m = floor((d+1)/2)
    Q(d) = Q(d−1) + 1 + 538 ceil(3m²/4) + 2.

| d | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Q(d) | 3,605 | 10,064 | 16,523 | 26,748 | 36,973 | 51,502 | 66,031 | 85,940 | 105,849 |

Since every quiet window has diameter at most 14, the bound Q(14) proves the assertion. Run `python3 -B quiet.py` to check the square charges and arithmetic. This script takes 536 and 14 from the separate exhaustive entry computation.
