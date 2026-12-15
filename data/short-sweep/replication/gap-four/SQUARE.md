# Three blank squares with backtracking at the seams

From a blank start, `LRRRLRRRRRRRRRR` makes an expanding square indefinitely. This is the reflected representative of length 15, gap four, K = 10. The visited area divided by elapsed moves tends to 1/8 and the fraction of its bounding rectangle ever visited tends to 1. The finite calculations below support an induction. This is a mathematical argument with executable checks, pending formalisation in a proof assistant.

Two more finite-only starts have the same limiting ratios. They are [K = 10 at length 14](#the-second-blank-square-at-length-14) and [K = 11 at length 15](#a-third-square-with-the-same-block-costs-but-different-clocks). Their block costs agree exactly, yet their paths remain distinct.

## What to check

Use east and north positive. The initial heading is north at the origin. At each departure read the number of previous departures modulo 15, turn left on 0 or 4 and right otherwise, increment that cell and move one. Headings 0–3 mean north, east, south, west. Keep actual departure counts and a separate visited flag. A visited position with zero departures can only be the head. Count the initial position.

The [checker](src/square.py) replays 12,434,411 moves individually. Its complete nonzero field is [start.csv](tables/square/start.csv), sorted by x then y. The head is at (128,−119) heading east on a fresh site. The inclusive box is K = [−128,128] × [−126,127], containing 64,954 visited sites. Call this time T. This entrance suffices without assuming it is the earliest. Replay 16,196 more moves. The head ends on another fresh site at (130,−121) heading east. The box has grown by two on each face and 2,056 more sites have been visited. The [trace](tables/square/trace.csv) includes the terminal pose. Its fresh flag counts arrivals since T and starts at zero.

The smallest max(|x|,|y|) anywhere in this trace is 117. Its greatest raw read is 10. These facts make it possible to ignore most of the interior, while still proving every subsequent transition on the infinite lattice.

## The four cuts

At a nonnegative horizontal stretch a replace coordinate v by the following set.

| v | Images |
|---|---|
| v < 0 | v − 2a |
| 0 ≤ v ≤ 3 | v − 2a + 4q for 0 ≤ q ≤ a |
| v ≥ 4 | v + 2a |

Apply the same rule vertically with stretch b. Write E(a,b) for the Cartesian product. Different source points have disjoint images and together they cover the lattice. The regions used by the block lie in four rigid corners or one of four strips. The north and south strips have x from 0 through 3. The east and west strips have y from 0 through 3. No relevant site lies in both cuts. Horizontal stretching inserts a copies of each north and south strip and translates its surrounding corners. Vertical stretching does the same for east and west.

We need a replacement argument because the trace can double back. For example, the second north visit enters on the right moving west, then exits to the right after two moves. Copying every visit in series would give an incorrect path.

## Two copies preserve the entire interaction

Take a maximal run of departures in one strip. Its entry records its offset along the strip, normal coordinate and incoming heading. Its exit records those same quantities at the first position beyond it, before reading that next cell. Offsets are 0 or 3 on entry and −1 or 4 on exit. Every visit is bracketed by rigid corners, including at both ends of the block. The eight visits to each strip total 64 departures and eight first arrivals there.

Put two identical, separately writable copies side by side. Make the eight requests in their original order from the exterior. Each copy carries a cursor pointing to its next reference visit. Entry from offset 0 starts in the first copy and entry from 3 starts in the second. Whenever a visit reaches an internal seam, exit 4 becomes offset 0 of the next copy, or exit −1 becomes offset 3 of the preceding one. The normal coordinate and heading are inherited. Each time require that exact entry triple at the active cursor, then advance that cursor. End each exterior request by requiring the original side, normal coordinate and heading on exit. Both cursors must finish at eight.

[ports.csv](tables/square/ports.csv) gives the full finite check. In its double_visits column `1.2` means visit 2 in copy 1, both numbered from zero. In particular request 2 on the north strip runs through `1.2 0.1 1.3 0.2`. Since each copy receives precisely its original ordered list, every internal read sees the same initial label and earlier local writes as in the trace. Crossing an edge only moves the head and never reads the arrival cell until its next departure.

Now replace any one copy by two. Its complete interaction with its neighbours is again that original list, so the same argument preserves all neighbouring requests in order. Induction gives any positive number of copies. Opposing strips are lengthened equally. Rigid corners translate as units. Each copied strip is disjoint from every other and its normal displacement agrees with both adjacent corners. Thus horizontal and vertical replacements work together. Each extra strip copy contributes exactly 64 moves and eight new sites.

## The field closes

Let P initially contain all 4,735 distinct positions in the trace, terminal included. For z in P add every image under E(1,1) lying inside [−130,130]², repeating to closure. This yields a [support](tables/square/support.csv) of 6,597 positions, all with max norm at least 117. For each z in P and every q in E(1,1)(z), compare the initial label at z to the final label at q. All 6,697 comparisons agree in **both** unreduced count and visited flag. This includes images outside the cutoff, which are virgin. The initial counts in P are at most eight.

At the beginning of a stretched block require the translated start pose, K extended by 2a on each horizontal face and 2b on each vertical face, and the initial label of each z in P on all of E(a,b)(z). Outside that box all cells are virgin. The preceding interaction argument replays the block using only those labels. On each such image its ending label is the reference final label, since every copy gets the reference local history and other support cells stay unchanged.

The final box is the stretched version of [−130,130] × [−128,129]. All eight changes of extent come from rigid corners. A strip copy lies inside the original stretched box in its tangential coordinate. Its normal values are the reference values displaced along that axis. No copy can pre-empt a corner extent because the complete trace up to each extent contains exactly the same list of visits in each copy, as checked below.

For each q in E(1,1)(z) either q belongs to P, or q lies beyond the cutoff, so all its stretched images are outside this new box. In either case their final labels are exactly the initial label at z. Finally E(a,b) applied to E(1,1)(z) is E(a+1,b+1)(z). On one axis a coordinate in 0 through 3 has two images v±2, one of which stays in the strip and gives a+1 copies. The other supplies the missing end. The identity is immediate off the cut. The pose and box also match the next start. This proves closure without a hypothesis on the deep interior.

## Clocks and area

Every extent change is bracketed by rigid events. At each such marker, for each strip, if j requests have completed, the two cursors have each consumed j visits. The checker verifies this directly. The replacement argument therefore preserves the prefix ending at that marker. At equal stretch k the [extent table](tables/square/extents.csv) gives elapsed moves as `time + k × extra` and new sites as `gain + k × bonus`. The side changes in the order north, west, south, east twice. The longest dimension is always the width, exceeding height by two or three.

Set a = b = k. Block k takes 16,196 + 256k moves and adds 2,056 + 32k sites. Starting at k = 0, summation gives

- t(k) = T + 16,196k + 128k(k−1)
- A(k) = 64,954 + 2,056k + 16k(k−1)
- width W(k) = 257 + 4k and height H(k) = 254 + 4k.

This proves both limits at the starts. Monotonicity bounds all intermediate areas, clocks and dimensions between adjacent starts, giving the same limits. Each bounded region sees only finitely many visits, as every part of the trace moves outward in at least one coordinate. Both extrema of each coordinate diverge in opposite directions, ruling out eventual repetition up to translation.

The checker answers arbitrary intermediate clocks by locating k with integer arithmetic, then replaying only the needed part of the compressed block with one visit cursor per copy. For direct comparison with the census use [square-queries.csv](tables/square-queries.csv). Values beyond 100 billion are consequences of the induction.

## A finite-seed consequence

Only reads 0 through 10 are used in the block. Any rule whose **repeated** word begins `LRRRLRRRRRR` follows the same construction from a prepared seed. Put the nonzero support labels on the E(a,0) images, reduced modulo the chosen word length. Start at the translated pose and take blank elsewhere. This requires no prescribed history of visited sites to establish the head motion. Coordinates may be rigidly moved and rotated to start at the origin facing north.

For each a ≥ 0 this gives a path whose eventual width minus height alternates between 2 + 4a and 3 + 4a. The finite initial box becomes irrelevant as every face advances indefinitely. Even discarding arbitrary finite initial pieces, the absolute difference of dimensions distinguishes these paths under translations and square isometries. This consequence concerns prepared finite seeds. The blank-start assertion above uses the literal 15-letter word and its verified entrance.

[stress.py](src/stress.py) separately simulates rectangular cases using ordinary single moves from the support alone. It checks every projected read in each strip copy and rigid part for five blocks under each of two words and seven stretch pairs. The [results](tables/stretch.csv) exercise the construction independently of the induction checker.

## The same crossing time can come from a different mechanism

A further consequence is exact and applies to infinitely many first passages. Let T(s) be the first time either inclusive dimension reaches s. The two odd starts in block k are s = 257 + 4k and 259 + 4k. By the extent table their respective delays to s+1 are

- 1,006 + 16k
- (8,572 + 144k) − (7,558 + 128k) = 1,014 + 16k.

Both are **4s − 22**. This is the two-write timing 4s − 4d − 2 with d = 5. However the eight reads beginning at the two odd starts are 00210013 and 00230031. They occur in rigid corners at reference offsets 0 and 7,558. Hence the same prefixes occur for all k. The required two-write prefixes are 00210011 or 00210002, depending on the horizontal run length. Neither is possible. Exact timing therefore agrees for every odd s ≥ 257 while the proposed two-write mechanism fails each time. This is a consequence of the proof, independent of the prospective score. No inset qualified for this word at the ten-billion freeze.

A retrospective check pinpoints the start of the timing law. At s = 75 the measured gap is 310 moves, whereas the formula gives 278. **Every odd s from 77 onward** has the d = 5 timing and fails the read test. The first eight reads at 77 are 00210014, then the two rigid prefixes above alternate from 79. Independent first-passage logs cover this short bridge to 257. The entire set of four marker polynomials for clock, pose, box and area, extended algebraically to negative k, agrees at every side from 99 onward. At side 98 its clock would be 11,996,857, sixteen moves later than the actual arrival. This earlier marker agreement makes no assumption about identical local fields before the induction begins.

## The second blank square at length 14

The other new induction uses `LLLRLLLLLLLLLR`, K = 10 without reflection. From blank its right turns are at residues 3 and 13. The same verification program runs with `--length 14`. The argument above applies with the following independently checked substitutions.

| Quantity | Length 14 |
|---|---|
| [Entrance](tables/square14/start.csv) | T = 512,319, 64,772 visited, east at (128,125) |
| Start and final box | [−128,128] × [−127,127], then [−130,130] × [−129,129] |
| [Block](tables/square14/trace.csv) | 16,316 moves, 2,052 fresh arrivals, east at (130,127) |
| Trace limits | 3,573 positions, minimum max norm 126, maximum raw read 8 |
| [Closure](tables/square14/support.csv) | 4,870 positions, initial counts ≤ 7, 4,946 raw and visited comparisons |
| [Port requests](tables/square14/ports.csv) | 8 north, **14 south**, 8 east and 8 west, 64 moves and eight new sites per strip |
| [Extents](tables/square14/extents.csv) | south, west, north, east twice, with all prefix cursor tests passing |

The number of requests can differ by strip because the two-copy argument uses the full list of each specific strip. It only requires its own list to be reproduced in every copy in order. The translated entrance, disjoint image partition and comparison of raw fields close with exactly the same stretches. Equal stretch k gives

- t(k) = 512,319 + 16,316k + 128k(k−1)
- A(k) = 64,772 + 2,052k + 16k(k−1)
- W(k) = 257 + 4k and H(k) = 255 + 4k.

The same limits follow. Here width exceeds height by one or two. In the finite-seed construction the required repeated word prefix is `LLLRLLLLL`, and the eventual differences are 1 + 4a and 2 + 4a. See [direct checks on rectangular seeds](tables/stretch14.csv) and [exact clock queries](tables/square14-queries.csv). All six ordinary census clocks from one million through 100 billion agree with the induction. Since this literal starts LLL, it has no role in the LRR crossing test.

## A third square with the same block costs but different clocks

The length-15 K = 11 literal `LLLRLLLLLLLLLLR` is another finite-only start. It turns right on 3 and 14. Here the checker uses `--length 15 --phase 11`.

| Quantity | Length 15, K = 11 |
|---|---|
| [Entrance](tables/square15-K11/start.csv) | T = 519,304, 64,769 visited, north at (−124,128) |
| Start and final box | [−126,128] × [−128,128], then [−128,130] × [−130,130] |
| [Block](tables/square15-K11/trace.csv) | 16,316 moves, 2,052 fresh arrivals, north at (−126,130) |
| Trace limits | 3,574 positions, minimum max norm 125, maximum raw read 8 |
| [Closure](tables/square15-K11/support.csv) | 4,874 positions, initial counts ≤ 7, 4,950 raw and visited comparisons |
| [Port requests](tables/square15-K11/ports.csv) | 8 north, 8 south, 14 east and 8 west, 64 moves and eight new sites per strip |
| [Extents](tables/square15-K11/extents.csv) | east, south, west, north twice, with all prefix cursor tests passing |

Here height exceeds width by one or two. The same proof gives

- t(k) = 519,304 + 16,316k + 128k(k−1)
- A(k) = 64,769 + 2,052k + 16k(k−1)
- W(k) = 255 + 4k and H(k) = 257 + 4k.

The [rectangular checks](tables/stretch15-K11.csv) and [clock queries](tables/square15-K11-queries.csv) use this orientation. Both this block and the length-14 block read only residues zero through eight, with the same turning prefix `LLLRLLLLL`. They take precisely the same number of moves per block and add the same number of sites.

**They still give different paths, even after dropping arbitrary finite initial segments.** Use the change of the *longest* side to compare them, regardless of orientation. In the length-14 construction take horizontal stretch a and vertical stretch 0 initially. In this third one take horizontal stretch 0 and vertical stretch a. In block k of either walk the longer dimension starts at 257 + 4a + 4k. Each of its four increases takes a base gap in the following table plus 32a + 64k moves.

| Word | First gap | Second gap | Third gap | Fourth gap |
|---|---:|---:|---:|---:|
| Length 14, K = 10 | 4,062 | 4,072 | 4,090 | 4,092 |
| Length 15, K = 11 | 4,038 | 4,100 | 4,126 | 4,052 |

The [first](tables/square14/copies.csv) and [second](tables/square15-K11/copies.csv) strip-prefix tables record the extra moves by strip at each extent event. The checker verifies that each successive longest-side gap uses 32 extra moves per added horizontal copy pair and 32 per vertical pair. In particular the first gap differs by 24 moves at every block.

Any fixed finite initial path ceases to affect the box once all its faces have been passed. If two infinite tails agreed after a time shift and a square isometry, their later longest-side gaps would agree at the same side values. The 24-move difference rules this out for equal a. Different a already give distinct eventual absolute differences of the dimensions. Thus any rule whose repeated word starts `LLLRLLLLL` admits **two distinct families** of such finite-seed paths with the same block costs. At a = 0 the difference also distinguishes the original blank-start tails. This comparison is about the eventual trajectories and says nothing about equivalence of the two early fields.

