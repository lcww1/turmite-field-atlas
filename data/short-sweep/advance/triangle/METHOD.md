# How a finite block generates the triangle

[The results](README.md) · [Lean declarations](Results.lean) · [Reproduction](REPRODUCE.md)

## Raw counts and a physical blank start

[Motion.lean](Motion.lean) gives a deterministic one-head walk on pairs of integers. At a departure a site count increases by one. Its old value modulo nine selects the turn. [Volume.lean](Volume.lean) proves that reducing all counts modulo nine after any number of steps gives exactly the board and head obtained by applying the physical rule on colours. A cell contributes one to the distinct-site count on first departure. The count through clock $t$ uses departures up to and including the departure at $t$, to include the site of the head at that clock.

For the finite calculations, [Replay.lean](Replay.lean) stores one byte per count in a natural number. A move is valid only with an interior index, a permitted footprint and an old count below 255. The digit-update proof excludes any carry into neighbouring cells. The untrusted point proposals are compared by kernel reduction, including every stored byte. A failed step or unequal join invalidates the proof.

The first 500,195 moves are split into 559 intervals of at most 896 steps, collected in 28 modules. The [joined proof](generated/Entrance.lean) checks the first state against the literal blank grid. The entrance has 66,721 sites with a departure and one more occupied by the head.

## Three repeated passages

The one reference block has 19,344 moves. It comprises six column advances. Split each advance at clean horizontal cuts into seven pieces, with the following displacements from the reference when transported into block $n$. Copy numbers start at zero.

| Piece | Copies | Add to the reference position in copy $j$ |
|---|---:|---|
| Lower end | 1 | $(6n,-6n)$ |
| Vertical climb | $n+1$ | $(6n,-6n+12j)$ |
| Upper end | 1 | $(6n,6n)$ |
| Upper return | $n+1$ | $(6n-2j,6n-6j)$ |
| Inner turn | 1 | $(4n,0)$ |
| Lower return | $n+1$ | $(4n+2j,-6j)$ |
| Lower end | 1 | $(6n,-6n)$ |

The climb takes 48 moves and discovers 12 sites per copy. Each return takes 20 moves in columns 0, 2 and 4, and 12 in columns 1, 3 and 5. The returns do not discover fresh cells. Adding a copy of all three passages in each column therefore adds 480 moves and 72 discoveries to a block.

The [first column](generated/Lane0.lean) illustrates how replayed segments are assembled. The [joined result](generated/Columns.lean) transports an entire block. The [seam argument](Seams.lean) allows the cuts to move slightly between columns. It compares the raw counts in the affected short strips at each of the six joins. The local directions and positions of the exits must also match. All transport uses chronological moves, including revisits within a piece.

## Which cells must agree?

The comparison ignores most of the old history. Write $s=3x-|y+60|$. On the reference board keep the points

* $x\ge220$, or
* $142\le x<220$ with $414\le s\le515$.

These sets contain every departure of the reference block. On their translated copies the current raw counts must agree with the corresponding reference counts. The remaining condition in block $n$ is that

$$x<220+6n,\qquad s>515+12n$$

implies a raw count of four. This is the widening region between the return passages and the east column. The repeated passages never touch that region in the block being verified.

[Geometry.lean](Geometry.lean) proves that images of different reference cells never collide and that no such image lies in the count-four region. [Transport.lean](Transport.lean) uses this statement after each copy. The next copy starts with exactly the required counts and heading. All cells of unprocessed copies retain their initial values. All processed copies have the required final values. [Shape.lean](Shape.lean) carries the location bounds through the same induction.

A second issue arises because the different regions move at different speeds. In the passage from the end of block $n$ to the start of block $n+1$, a cell can come from the count-four region or cross column 220. [Closure.lean](Closure.lean) proves that every required image either factors through a one-block image followed by an $n$-block image or uses the unchanged count-four region. The newly included part of that region comes from the east sweep.

This leaves a finite comparison between the reference board and its one-block successor. [Finite.lean](Finite.lean) bounds the test by $142\le x<252$ and $-248\le y<232$, proves the outside cases separately and includes the two count-four conditions. [Comparison.lean](generated/Comparison.lean) closes this obligation. The finite comparison uses byte counts, so colours that have returned to zero are distinguished from virgin sites.

## Area, shape and absence of a highway

At each join the head stands on a fresh site. All six columns immediately west of it contain the complete interval from $-239-6n$ through $211+6n$. [Bounds.lean](Bounds.lean) projects those six columns back to the reference board. Applying this for successive $n$ gives the inner triangle. The outer triangle follows from the location bounds of the transported moves and the finite prefix.

For $t_n\le t<t_{n+1}$, [Growth.lean](Growth.lean) proves

$$|20A(t)-3t|\le230\,000+4\,000n.$$

Since $t_n$ grows quadratically, the normalized error tends to zero. The limit is encoded by two integer inequalities for every integer precision parameter. [Fill.lean](Fill.lean) gives the corresponding result for the ratio to bounding-box area.

For a hypothetical positive period $P$, compare joins $n$ and $n+2P$. Their horizontal separation is always $12P$ but their clock difference is $P$ times a strictly increasing integer. The alleged horizontal drift would have to be zero, which cannot give that separation. [BlockClock.lean](BlockClock.lean) verifies this argument even when the proposed periodic motion begins after an arbitrary transient.

## Exact events and certified queries

[The 18 intervals](events.csv) give start and end offsets of the form $f+jn$ from $t_n$. An interval contains its start and excludes its end. The base edges in the table acquire $+6n$ on the east and north sides and $-6n$ on the south side. [Sweep.lean](Sweep.lean) proves confinement up to a new side record. [Markers.lean](Markers.lean) computes the box after the final move of the passage. [RecordLaw.lean](generated/RecordLaw.lean) proves the intervals cover the full block, including every edge arrival.

For one query, the proof uses the certified clock of its piece, transports all complete copies and checks a shorter replay to the desired head. The partial count includes the new head if appropriate. A literal statement checks the pose, area and box. Changing the copy, the time or the proposed result requires a new proof. The [sample declarations](generated/Snapshots.lean) are the kernel-verified results. The integer locator in Python merely proposes how to reach them.

The [prepared family](family/README.md) uses a further bound on raw counts and a separate argument for the effect of deleting the prefix.
