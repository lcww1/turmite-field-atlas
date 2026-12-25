# When can a four-move trip reconnect to a distant target?

Liam Welsh (lcww1) · 25 December 2026 · RLLLLRRRRR

The 33–34 trillion episode included a brief centre connection followed by a lasting one. This note asks which parts of that sequence follow from the geometry. The result predicts the next opportunity **given the board before the failed square**. Predicting when that board will arise is a different question.

## Conventions

Read, turn, increment the digit modulo 10, advance. Zero and 5 through 9 turn right, 1 through 4 left. A read of 0 or 4 switches the turn for the next visitor. A clock is the number of physical moves already made. We name a join by the clock **before** the write that causes it. The changed field first exists at clock plus one.

At home H = (0,0,N), freeze all colours and follow the successor map. An attachment means that a specified incoming heading is on this frozen home circuit. A transient attachment need never produce a visit. On the blank-start trajectory the home circuit agrees with the next physical trip by the contour property. We use the edge labels of Gale, Propp, Sutherland and Troubetzkoy, *Further Travels with My Ant*, as developed in [Paint](../lean/Paint.lean) and [Excursion](../lean/Excursion.lean). The earlier [Axis](../lean/Axis.lean) results give reflection about y = −½ at home. We use these special properties only where stated.

## Four corners, five possible places for the target

Suppose a home trip has length four. List its corners in order as A, B, C, D. A is at (0,0), B at (s,0), C at (s,−1), D at (0,−1), where s = +1 for a right turn and −1 for a left turn. The four digits are u,v,v,u and all four give the same turn. Lowercase letters denote the opposite incoming heading at each corner, numbered 0 through 3. A target T is outside the square. The centre is the particular pose (44,0,S).

Follow each lowercase pose until it next meets a lowercase pose. The four destinations give a permutation p. Append the index of the outgoing arc containing T, or 4 if it is on a separate circuit. For example, 32101 denotes p = 3210 with T on the arc from b to c. This gives 24 × 5 = 120 abstract choices. It is equivalent to retaining T as a fifth node and deleting it again, remembering the predecessor. Here and below an isolated target stays isolated under the four writes.

### Planarity and reflection

Legal headings obey x + y − h even, with N,E,S,W numbered from zero. In a tile the two legal entries both lie on one axis and the two exits on the other. Connect edge midpoints by disjoint quarter arcs. Opposite uses of a shared edge are excluded by parity. Bijectivity makes the connections unique. With finite support, an orbit escaping the support by more than a tile would be in a blank four-cycle. The circuits used here are finite.

Cut out the four tiles. The exterior stubs occur in cyclic order Oa, Ia, Ob, Ib, Oc, Ic, Od, Id, up to reversal. Each O is an outlet and I an inlet. Compactify the outside to a disk. Two paths with interleaved endpoints would intersect by separation in the disk. Testing the 24 permutations for interleaving leaves 14.

Reflection followed by reversal of time sends outlet i to inlet 3−i. It therefore requires p[3−p[i]] = 3−i. Exactly six of the 14 pass. An exterior arc crossing the axis is its own reversed reflection because the crossing edge is fixed and predecessors and successors are unique. A finite path reversed in this way has at most one fixed edge. An arc whose ends are both below the axis therefore stays below it. Excluding these slots for an upper target leaves 23 possibilities.

For the centre one more slot is excluded. In 1032 the upper arc Oa to Ib encloses Ob to Ia. Both stay upstairs. In the upper half-plane with the square removed, the first arc and the short boundary segment through Ia and Ob enclose a bounded region containing the second arc. That region cannot reach the axis away from the square. A southward arrival at (44,0) exits through a horizontal edge. Its midpoint connects straight down to the axis along a tile seam without crossing another arc. That would put a point of the inner arc outside the bounded region. This rules out 10321. Reversing the orientation of the square gives the same separation.

| Pairing | Centre slots | Required true labels or equalities | Blank-start signatures |
|---|---|---|---:|
| 0123 | 0, 1, 4 | none | 104 |
| 0213 | 0, 1, 2, 4 | b | 52 |
| 1032 | 0, 4 | a = b | 52 |
| 3012 | 0, 1, 2, 4 | a and b | 26 |
| 3120 | 0, 1, 3, 4 | a | 52 |
| 3210 | 0, 1, 2, 3, 4 | a and b | 26 |

These 22 slots per orientation are sharp for **finite reflected fields**. [The examples](../examples/README.md) exhibit all 44 fields. Each can realize each of the four switch masks without changing its initial routing. Existence here leaves open reachability at a specific distant heading from a blank start.

## The 312 signatures from blank

The signature deliberately omits the target. It records s, p, u, v and the parity e of the number of completed trips. By [TripClock.period](../lean/TripClock.lean), every trip uses 4 mod 8 moves, so e = floor(clock / 4) mod 2.

At home the incoming labels are constant along each frozen circuit. At a given cell the labels on opposite legal headings agree exactly for an odd digit. Initially every legal northward arrival at y = 0 has label true. The label flips only on departure in that heading. By Axis.northAt the only such departure on the physical trajectory is H, once per trip. Thus H is true for e = 0. Its four square headings have that same label. It follows that a,d are true exactly when u + e is odd, and b,c exactly when v + e is odd.

Labels must agree along every connection p. In addition, any exterior path from the lower half to the upper half must use a northward crossing distinct from H. Its label is therefore true. Applying both restrictions gives the table. For example, in 3012 the arc from c to b forces b true, and b to a forces equality. At the centre, the southward label is true exactly when the centre digit is odd, since the northward label there is fixed.

There are 4² left and 6² right digit pairs. Each turn class is balanced between odd and even. Six permutations and two phases give 624 nominal signatures. The table retains 312. [A literal walk](../examples/blank35.py) from the blank field finds **every one** by move 3,088,076. The last new one has s = −1, p = 1032, u = 4, v = 2, e = 1. [First witnesses](../examples/first35.csv) establish attainability independently of the large checkpoint run.

## A connection cannot disappear and reappear within the square

Keep A through D, their opposites and T. Contract the intervening arcs, retaining lengths. A turn switch exchanges the two original outgoing arcs of that corner. The successive masks are the final mask AND 1, 3, 7, 15. The physical final masks are 0, 6 (B,C), 9 (A,D), 15. Count attachment after each write, including writes which keep the same turn.

* For all 14 planar pairings, five slots and even all 16 masks, nonempty routes occupy one uninterrupted interval. Their lists of original arcs are identical throughout the interval. Thus all lengths and the entire path to first contact agree. The entering pose at an exchange is determined by the preceding arc or by H.
* With reflection, an upper target and a physical mask, any surviving connection is already present after the second write. A positive result at the second write alone does **not** guarantee survival.
* For the 22 centre configurations the 88 combinations give 52 cases of 0000, 5 of 0100, 2 of 0110, 9 of 0111, 1 of 1000, 1 of 1100, 6 of 1110 and 12 of 1111. These are counts of configurations, not probabilities.

[Routes35](../lean/Routes35.lean) checks the finite implications in the Lean kernel. [North35](../lean/North35.lean) checks the axis labels, propagation, parity and centre consequence for a history of completed home trips. The planar separation arguments, port identifications, signature counting and constructive witnesses are supplied separately.

## A second chance after 0110

This pattern requires 31201 or 32101 and all four switches. Write w for the untouched digit at (−s,0). If it turns the same way as the old square, the next trip is outside this test. Otherwise the square flips to that side. The two new upper digits are u + 1 and w. The following calculation uses only the original field.

Include the extra column in the rectangle. To number its exterior ports, put the old B on the right by using x′ = s·x. Walk clockwise along the top, right, bottom and left edges. The five outlets lie on the top left, top right, right lower, bottom middle and left lower edges. The five inlets alternate with these, starting at top middle. Reflection sends outlet i to inlet (3−i) mod 5. Ten noncrossing reflected permutations remain.

Before the flip, the four old arcs start with a short a to d path through the extra column and outlets 1, 2, 3. Inlets 0, 1, 2 finish at a, b, c. Inlets 3, 4 continue to outlets 4, 0. After the flip the four starts use outlets 1, 0, 4, 3. Inlet 1 continues through outlet 2 and inlets 0, 2, 3, 4 finish at a, d, c, b. Substitution gives six cases.

| Five outlets | Before | Next square |
|---|---|---|
| 01234, 02134 | 31201, 32101 respectively | 30120 |
| 31204, 32104 | 31201, 32101 respectively | 32100 |
| 41203, 42103 | 31201, 32101 respectively | 31200 |

In every case the target lies on outlet 1, now reached from a. Let L be the distance from the old b to T. Its distance from the new a is L + 1. Let U be the exterior length from the extra upper corner along outlet 0 to its inlet. Include the move leaving the rectangle in both lengths.

The number r of reads to the next switch at w is 1 for 0, 5−w for 1 through 4, and 11−w otherwise. The corresponding home deadline is 4 if u was 0 and 6 if u was 4. Thus r is no larger than the home deadline. The deciding square begins **4r moves after the start of the failed square**. All intervening squares leave the routing unchanged.

* On a tie (w = u + 1) the first write of the deciding square joins permanently for that trip. The first visit in the next trip is at offset 4r + 4 + 1 + L from the original start.
* If the flank switches first, the second write joins and survives exactly for 30120. The visit is at offset 4r + 4 + 2 + L + U.
* In the other two layouts an earlier flank switch leaves the target detached. The result does not predict the following reconnection time.

[Repair35](../lean/Repair35.lean) checks the failure classification, ten possible contractions, deadline arithmetic and terminal routes. The conversion of an edge sequence to a distance uses the actual exterior lengths. Physical read times require the contour property. For arbitrary synthetic fields the check stops at the frozen route after the deciding square.

## Observed repairs

| Failed square begins | Target | w | Ports | Deciding square begins at offset | Join write offset | Physical read offset |
|---:|---|---:|---|---:|---:|---:|
| 19,169,271,985,036 | Centre | 3 | 02134 | 8 | 9 | 184 |
| 23,613,960,091,876 | Marker | 3 | 02134 | 8 | 9 | 296 |
| 23,613,960,091,876 | Western | 3 | 02134 | 8 | 9 | 565 |
| 33,351,939,859,876 | Centre | 5 | 42103 | 24 | 24 | 288 |

The two middle rows share one physical trip. These are retrospective checks on three saved fields. For the two centre cases the delay **between joining writes** was 8 and 23 moves respectively. The distinction from the delays between square starts matters for reproduction.

[Replay code](../examples/repair35.py) · [Historical records](../data/near35.csv) · [Recovery details](../data/repairs35.csv) · [Study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/memory-35t/)
