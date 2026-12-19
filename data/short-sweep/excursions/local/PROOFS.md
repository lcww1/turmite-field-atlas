# Returns, detours and the size of a confining square

A north return means the head is at the origin facing north at a positive time. The tape need not reset. A finite completion agrees on a specified square and has only finitely many nonzero colours outside. Its time zero is the north state under study. We impose no condition that a modified state be reachable from blank.

## When can a square bound the wait?

Take any mixed word, containing both L and R. Fix all colours in the square of radius R in the maximum norm, with the head at the centre facing north. Run to the first north return or first exit. One of these events occurs by the box bound below.

If the return comes first, all completions give exactly this first return. Otherwise the first exterior cell has incoming direction equal to an outward normal n. Colour that cell to turn left, the next to turn right, and repeat. In pairs the moves alternate a fixed tangent with n. All cells are distinct and exterior. Stopping after any prescribed number of steps and leaving every other exterior cell blank gives a finite completion with no north return through that horizon.

Thus a **uniform** finite wait over all finite completions exists exactly when the return precedes the exit. The same criterion holds for forcing eventual return over completely arbitrary tapes, since an infinite staircase escapes. The finite staircase alone does not show that some finite completion never returns.

If a mixed walk returns north infinitely often, each fixed square must be exited in arbitrarily late return gaps, by applying the box estimate from later north starts. Excursion lengths are then unbounded. Since there are only finitely many square patterns, one of them occurs with unbounded subsequent gaps. In particular no fixed-radius table of finite waiting bounds can certify every future return. This statement also applies to a finite collection of smaller observation sets by enclosing their union in a square.

## Lengthening a returning excursion

Suppose the first north return at time T follows an excursion outside the known square. Choose a cardinal direction n in which the path reaches height H > R, measured by the dot product with n. Use the maximum such height along that direction. On the top row choose a site p and a perpendicular unit vector r such that p+r is unused. An endpoint of the occupied row works.

At p the path can only use the neighbours p−n and p−r. The incoming axis at a site is fixed because the axis alternates on every move and time parity equals checkerboard parity. All k visits therefore make the same turn u from the same incoming direction. Let v be the opposite turn. Assume the cyclic word admits the consecutive block

    v v u^(k−1).

This always holds for a rotation of L^a R^b with a,b ≥ 2. Indeed k cannot exceed the length of the u run, and the preceding run has at least two v letters. For other words check the block at the chosen site directly.

Give p the phase starting that block. Insert at its first visit the following sequence of moves, each pair repeated m times, with m ≥ 2.

    (r,n)^m  (−r,n)^m  (−r,−n)^m  (r,−n)^m

Use the displayed circuit if the old predecessor is p−n. Otherwise traverse the same circuit in reverse. In the first case the head enters p along n and leaves along r. On returning along −n it leaves along −r, resuming the old path. Both turns at p are v. Reversal gives the other case. Later visits to p read the k−1 copies of u.

To check simplicity, use coordinates (x,y) in the basis (r,n) about p. In coordinates (x+y,y−x) the even vertices trace the perimeter of the square [0,2m]² in steps of two. The odd vertices have the forms

    (j,−1),  (2m−1,j),  (j,2m+1),  (1,j)

for odd j from 1 to 2m−1. These four sets are disjoint when m ≥ 2. Every intermediate vertex has y > 0 except p+r. Thus all intermediate vertices are unused by the old path and outside the known square. The moves alternate axes, so prescribing the required one turn at each of these fresh cells is possible. Other cells retain their initial colours.

The modified path has first north return exactly **T + 8m**. A consecutive pair of visits at an interior cell straddling the insertion remains consecutive, with its later colour unchanged and age increased by 8m. [Examples](splices.csv) give nonzero later colours, including at the origin. The unbounded ages arise across finite completions, with support allowed to grow with m.

## A sharp local clock

Within a 3 × 3 square a four-step lap from the centre facing north or south must either exit or end at the centre facing north or south. Its first move is horizontal, its second vertical, and its last two must reverse those displacements. The three turns away from the centre must all be equal to complete the lap.

Every completed lap avoiding a north return traverses an upper quadrant and reads the top middle site once. On the first such lap its turn there is opposite the centre turn, taking the heading from north to south over four steps. On later such laps it equals the centre turn, taking south to south. Completing n avoiding laps would read two cyclic lists of length n differing in exactly one letter. Both must have the same letter counts. This proves the 4n bound. It is attained for LRL at 12 and LRLL at 16.

[The symbolic check](check.py) fixes the centre phase. For each lap the side turn chooses the upper or lower quadrant, the corner must match it to avoid exiting at move three, and the middle must match it to avoid exiting at move four. The lower quadrant ends in a north return. Only the upper branch continues. At each site the number of possible phases equals the number of cyclic occurrences of its required sequence. Multiplying over sites counts all compatible assignments.

A cyclic shift of a rule can be undone by shifting the starting colour at every site in the square in the opposite direction. Exchanging L and R is undone by reflecting the square across the vertical axis. Both bijections preserve north and the first exit and return clocks at every radius. A phase shift generally changes the all-zero start.

## Quantitative finite confinement

This estimate develops the parity and extremal-site argument in [NoTrap.lean](https://github.com/lcww1/turmite-lean/blob/2f9e597075ba7234190c3e9b0aa0c8505f4b1632/studies/short-powers/Memory/NoTrap.lean). The existing Lean result rules out permanent confinement. The finite edge counts below give a bound on the length of any confined prefix.

Take T moves starting north at the origin. Every departure site is in the radius R square. For a closed prefix also require the final pose to be the original pose. At each departure count two incidences, one on the incoming edge and one on the outgoing edge. These axes are perpendicular. At time zero use a virtual incoming edge from the south. In a closed prefix this is precisely the final physical arrival.

Choose a quadrant with outward signs σ,τ and write p = (σi,τj), 0 ≤ i,j ≤ R. At p let k count departures and h,v the numbers of incidences on the outward horizontal and vertical edges. The inward incidences are k−h and k−v. Call a turn bad when it uses exactly one outward edge. This is a single letter at p, since the incoming axis is vertical exactly when i+j is even. The bad letter is R when the truth values of “i+j is even” and “σ = τ” agree, otherwise L. Directly, the two other possibilities, using zero or two outward edges, both prescribe the opposite letter.

Work inwards from the corner. Let I,J bound the corresponding inward incidences at the outward horizontal and vertical neighbours, using zero beyond the boundary. In a closed prefix every physical edge use is counted at both ends. In an open prefix the final step may lack a matching incidence at its arrival site. It contributes at most one missing match in total. For open prefixes use only τ = +1 at the origin so that its virtual edge is inward. No other site has a virtual incidence. Thus, with δ = 0 for closed and 1 for open,

    h + v ≤ I + J + δ,     h ≤ I + δ,     v ≤ J + δ.

Let B(q) be the longest initial segment of the repeated rule at p with at most q bad letters. Start at phase zero for a blank tape, or maximize over all phases for an arbitrary tape. Set K = B(I+J+δ). Since each bad letter contributes one outward incidence, k ≤ K. For each phase, the number of good letters in its first k turns is at most K−(I+J+δ). Indeed extending from k to the longest allowed length at that phase cannot decrease the good count, and at that length the bad allowance is exhausted. Every inward horizontal incidence either uses a good turn or accompanies an outward vertical incidence. The vertical statement is symmetric. Consequently

    k − h ≤ K − I,          k − v ≤ K − J.

These are the two edge bounds passed inward. [boxes.py](boxes.py) evaluates B by removing complete periods, then testing the remaining cyclic prefixes of length below n. It takes the smallest applicable K at each site and sums over the square. For closed prefixes positive north returns correspond exactly to south-edge incidences at the origin, since the final arrival replaces the initial virtual one. This yields the north columns.

### Growth in the radius

Let a,b > 0 count L and R and n = a+b. With c copies of the bad letter in a period, B(q) ≤ nq/c + n−1. At depth d = 2R−i−j from the corner let E be a common upper bound for both preceding edge capacities. Each new capacity is at most

    (2n/c − 1) E + n−1 + n/c.

Within a quadrant c alternates between a and b on successive depths. Two layers multiply the linear coefficient by

    β = (2n/a − 1)(2n/b − 1) = 1 + 2n²/(ab).

The additive terms are bounded solely by the word. Since β > 1, summing this geometric recurrence from the empty exterior gives both edge and site bounds O_w(β^(d/2)). Summing over sites costs only a word-dependent factor times β^R, since the residual weights β^(-(i+j)/2) have a convergent double sum. Hence **T = O_w(β^R)**. For LLLRR this gives β = 28/3. In particular the maximum radius grows at least logarithmically in elapsed time. The estimate alone cannot decide whether any fixed site is revisited infinitely often.
