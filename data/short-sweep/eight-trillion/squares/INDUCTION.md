# Growing rectangles and finite seeds

The [earlier strip proof](https://github.com/lcww1/turmite-field-atlas/blob/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion/crosscheck/PROOF.md) expands both coordinates equally. Here a horizontal and a vertical stretch can be chosen **independently** at the start. Each subsequent physical block still adds one stretch in both directions. This permits an arbitrary fixed change of aspect while the head travels around successive expanding rectangles.

## Finite information required

Coordinates increase east and north. A tick indexes the rule by the colour under the head before the write, turns a quarter turn, increases the colour modulo word length and advances a unit. The raw count records prior departures, without reduction. Visits include the initial site and every arrival, including the current head. A site can be visited at a checkpoint with no departures. A nonzero initial colour does not by itself count as a visit.

Fix an entrance, a reference block and an omitted rectangle J. All rectangles are closed on the integer lattice. Write M[a,b] for the rectangle obtained by adding 2a on the left and right of M and 2b at the top and bottom. All instances here have expansion step 2. The exterior shift in the formal code is stated for any positive step. At the reference entrance the known bounding box of the blank walk is K, the ending box is C = K[1,1], and the band is C outside J. We require the following checks.

1. The reference starts at a corner and ends with the same heading, two units farther out in both axes. All its departures and the terminal head lie in the band. Each coordinate extent increases twice in the recorded order. Each increase occurs in a rigid corner, including the step into the new extremum.
2. Use four strips of width four. Their horizontal cut intervals above and below J lie wholly inside the x interval of J. The vertical cut intervals to the west and east lie wholly inside the y interval of J. The remainder of the band consists of corner regions, which can include long pieces of a side. Each crossing enters a strip facing across, and exits four units away in that direction, with the same heading. It may turn and visit cells repeatedly in between.
3. Form P from all departures and the terminal arrival. Add every image under the first expansion that is inside C and repeat to closure. For every z in P and every one-step image q of z check F(q) = B(z), where B and F are the labels before and after the reference block. The test includes q outside C with the virgin label. A larger closed P also suffices.

The main numerical checks compare raw counts and visit flags. The Lean witnesses use raw counts and assign the current head its own pose. The six-letter comparison separately uses a label for departure status and colour. The finite-seed argument requires only the colours prescribed at future reads.

## The two-parameter map

A horizontal stretch a maps a coordinate x with cut starting at c to one or more integers.

| Condition | Images |
|---|---|
| x < c | x − 2a |
| c ≤ x < c + 4 | x − 2a + 4i for 0 ≤ i ≤ a |
| x ≥ c + 4 | x + 2a |

Use the same rule on the vertical axis with b. Let E(a,b) take the product of the two sets, only at points exterior to J. A point cannot lie in two strips. The opposite side cuts can be different. Above J use the upper x cut and below J use the lower. Beyond the right and left edges use the corresponding y cuts. Elsewhere the choice is immaterial because the coordinate being expanded is already beyond both relevant cuts on the same side.

**Disjoint images.** On any upper or lower row, consecutive copies of the middle interval exactly bridge the translated rays. Those rows translate out by 2b. On the remaining rows each exterior column translates out by 2a and expands the y interval exactly to the new height. Distinct exterior sources have disjoint images. For any rectangle M containing J, a source is beyond M exactly when its images are beyond M[a,b]. In particular the band maps into C[a,b] outside J[a,b].

**Composition.** Expanding first by (1,1) and then by (a,b) gives exactly E(a+1,b+1). On the x axis a source inside a strip first gives points separated by four. One remains inside the cut and supplies a+1 copies. The other falls outside and supplies the missing end copy. Outside the strip both maps just translate. The same applies on the y axis. If a new x coordinate selects the other y cut, the site is above or below J and therefore outside both full vertical cut intervals, where either shifts y the same way. The analogous fact holds with the axes exchanged.

## Why all later reads agree

For horizontal stretch a and vertical stretch b the entrance requirement is that each image of z in P have B(z), the head be at the shifted corner with its starting heading, and the exterior of C[a,b] be virgin. On the original blank orbit the requirement holds at (0,0). For a new finite seed, put the required initial colours on E(a,b)(P), reduced modulo the target word length, leave everything else zero and use the shifted head. Unread cells need no prescribed colour inside the live box.

Translate each corner segment rigidly. Repeat each horizontal passage a+1 times in successive copies, and each vertical passage b+1 times. The verified entrance and exit offsets join adjacent copies and the following corner. During a translated segment every departure sees its own earlier updates in exactly the same order as in the reference. A different image cannot corrupt those updates by disjointness. A later passage through the same strip sees the earlier writes for its own copy. Induction over the segments gives the head path and reproduces F(z) throughout the images of P. The untouched members of P retain their labels.

For any q in E(1,1)(P), either q belongs to P or it is beyond C. In the first case its images now have the checked final value. In the second case its images are beyond C[a,b] and were never read or written. The comparison with virgin covers them too. Composition therefore gives the next entrance labels on E(a+1,b+1)(P). The larger exterior stays virgin. Nothing has been assumed about J. Iteration gives the entire future walk. Every fixed site is eventually inside the expanding omitted rectangle and left behind.

## The exact block clock and visits

Let f = 4 in a clockwise template and f = 6 in an east template. Each of the eight crossings takes 4f moves and reads each index 0 through f−1 four times. No strip reads index f. All other reads have index at most f. Thus any target word whose cyclic repetition agrees on indices 0 through f reproduces the complete physical path from the projected seed. For example `LRLL` repeats to give `LRLLL` and `LLRLLL` repeats to give `LLRLLLL`. A raw count above the last physical colour is reduced modulo the new target length. The two words can follow the same path without having identical physical colours.

For reference duration D and discovery count G, block i from initial stretches (a,b) takes D + 16f(a+b+2i) moves and adds G + 16(a+b+2i) discoveries **when the original visit labels are carried forward**. The first visit counted in a strip belongs to its own copy. The terminal head is counted and the initial head was already counted. For the blank start at the reference, a = b = 0. The elapsed time after j complete blocks is

**j[D + 16f(a+b)] + 16f j(j−1).**

At successive two-lap boundaries the measured templates all have D = 4f(W + H) − 8f − 4 and G = 4(W + H) + 4, with W and H the current width and height. Adding four to each dimension preserves these identities by the strip increments. Thus fA − t rises by 12f + 4 at each such boundary of the original run, while the number of unvisited cells in the box rises by 12. Monotonicity between successive quadratic boundaries gives A(t)/t → 1/f, with box fill tending to one.

A genuine seeded walk starts a fresh visited history, containing one site at local time zero. A fixed seed can change visit totals by only a bounded number relative to an inherited finite history. More directly, the raw count-zero departures each mark a distinct site and there are only finitely many exceptional sites with a positive initial count. The terminal head accounts for at most one additional site. This proves the limiting coefficient for the seeded walk without treating colours as visits.

## Infinitely many distinguishable seeds

Use the [sixteen-letter witness](Sixteen.lean) at the first y = 32. Shift only the horizontal strips by a ≥ 0 initially. Place the head at (−28−2a,32) facing north, translating the head and all marked cells together if an origin start is preferred. For either `LRLL` or `LRLLL` the family has 369 + 12a nonzero marks. In fact the reference has 369 marked sites, of which 12 lie in the upper or lower strip. Every mark is encountered during the first block, including all copies. At the end of j ≥ 1 blocks the actual number of sites visited since starting this seed is

**1 + 369 + 12a + j(516 + 16a) + 16j(j−1).**

The count includes the current virgin northern arrival. The first complete block reaches both new extremes on each axis and runs inside the enlarged rectangle. It therefore establishes the whole new box even with a fresh history. The corresponding width and height are 64 + 4a + 4j and 64 + 4j.

**Every intermediate time is covered.** At the beginning of each subsequent block W − H is 4a. The reference changes its extents in order east, south, west, north, twice. A corner change translates exactly to the new extremum. A copied strip cannot introduce an extra extent change. Its tangential copies all lie within the existing enlarged interval and its normal coordinate has only translated, with the same preceding corner changes. A crossing has no new normal extreme even in its first copy. Thus a new extremum changes W − H successively by +1, −1, +1, −1, repeated twice, and between changes the difference stays fixed. For all integer times after the first block the possible values are 4a and 4a+1.

If two paths agreed up to a fixed lattice isometry and independent finite time shifts, any finite discarded prefixes would eventually have no effect on either bounding box. This follows because later visits extend unboundedly on all four sides. At equal elapsed times of the common tail the two boxes would then have identical unordered dimensions. Consequently the absolute width-height differences would agree. The sets {4a,4a+1} are pairwise disjoint. The same argument with the n = 16 east witness at y = 128 gives {4a+1,4a+2} for every target with repeated prefix `LLRLLLL`.

This establishes infinitely many possible forward paths for each compatible target rule. It does not describe the distribution reached from blank, nor does it classify all possible finite seeds. Corvid had already demonstrated [finite transplants including the mirror of LRLL](https://github.com/timClicks/turmite-autoresearch/blob/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/experiments/archive/2026-10-square-ring-fillers/README.md#L213-L234). For wider context, [Lutfalla's work on finite configurations](https://arxiv.org/abs/2505.05426) addresses a related selection problem. No priority claim is intended.

## What the kernel proves

[Main.lean](Main.lean) proves the infinite lower bound for initial poses fixed at the origin facing north and finite boards of actual colours. Its proof in [Bounds.lean](Bounds.lean) and [Infinite.lean](Infinite.lean) uses a sufficiently spaced subsequence of horizontal stretches. The upper bounds come from the full current band and the lower bounds from two opposite joins of the preceding complete block. These bounds hold for an arbitrary late time after any finite prefix. Their separation suffices for infinitely many inequivalent paths even without the sharper two-value assertion above.

The [verification guide](README.md) distinguishes the kernel results, numerical blank replays and written visit arguments. The sharper equalities for counts and extents are computer-assisted results based on the explicit reference traces.
