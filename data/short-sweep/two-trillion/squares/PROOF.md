# Expanding rectangles from a single finite trace

**Computer-assisted arguments for review, 13 December 2026.** The dynamics and checks below are separate from the [formal eleven-letter example](https://github.com/lcww1/turmite-lean/blob/3f87fc8d87abc4e61f92ad000ad06677f0f7da45/TurmiteLean/Highways/LRLLLRRLRLL.lean). A finite trace establishes the induction hypotheses. The argument extending the motion and accounting for visits is given here.

## The physical state

One ant starts at the origin facing north on an infinite blank square lattice. East and north are positive. Headings 0, 1, 2 and 3 mean north, east, south and west. Each move turns according to the letter indexed by the old colour, increments that colour modulo word length and moves the head one unit. The visited set includes the origin and the new head on every arrival. Store virgin as 0 and visited colour c as 1+c. Thus a visited site of colour zero remains distinct from a virgin. A(t) counts visited sites, and the box records their coordinate extrema, inclusive.

## Conditions for the induction

Take an entrance at time T with visited box K. Choose an integer s > 0 and let C be K enlarged by s in all four directions. Store the entrance labels B only on C outside a smaller central rectangle J. Outside C the labels are known to be virgin. The stored region is called the band. For a rectangle M write M[k] for its enlargement by k on each side. Use D for all sites outside J, including those beyond C.

Choose four cuts of width 2s. The top and bottom strips each span 2s consecutive x coordinates within J's x interval. The east and west strips each span 2s consecutive y coordinates within J's y interval. The two cuts of an axis may be different. Extend the top strip outward only above J, and likewise on the other sides. All sites of D outside the strips lie in four corner regions. A corner region may include much of a side.

1. Start the head in a corner. Run one reference block to the proposed endpoint. Every read and the terminal arrival must be in the band. Require the endpoint to have the initial heading and the initial head position shifted out by s on both axes, with signs given by its starting corner. The visited box must now be C, and every increase of an extent must have both ends of its step outside the strips.
2. Every maximal passage in a strip must start through the entry edge, pointing across that strip. The first site outside must be the entry site plus 2s times that heading, with unchanged heading. It is permitted to turn and revisit sites within the strip. The endpoints of the block lie outside all strips.
3. Let F be the labels at the end of this block. In the band let P be the smallest set containing all reads and the final arrival and closed under including each one-step expansion image that is in C. Require F(q) = B(z) for every z in P and every such image q, including images outside C where F is virgin. This is a check of colour **and** the visited flag.

### The expansion

A one-dimensional expansion with lower cut coordinate c sends an integer v to the following set.

| Condition | Images at index n |
|---|---|
| v < c | v − sn |
| c ≤ v < c + 2s | v − sn + 2sk for k = 0,…,n |
| v ≥ c + 2s | v + sn |

The images partition the line. The middle interval is copied n+1 times into adjacent intervals. The two outside rays are translated to meet them exactly. For the two-dimensional map Eₙ take Cartesian products of the coordinate images at each source in D. The x cut is the top cut above J and the bottom cut below it. The y cut is the east cut to the right of J and the west cut to the left. Whenever the orthogonal coordinate is within J's range the cut choice on that axis is immaterial, since a source in D is then already beyond both possible cuts on the expanded axis.

A direct partition argument works for unequal cuts. First consider all rows above J. Their y coordinates shift up by sn, their x images partition each new row with the top cut. The same holds for the bottom rows. In the remaining rows, each column beyond J shifts outward by sn in x. Its y interval expands using that side's cut and fills exactly the height of J[sn]. These parts are disjoint. Every target outside J[sn] has exactly one source in D. This reasoning applies to any larger rectangle containing J as well. In particular Eₙ sends the exterior of C onto the exterior of C[sn] and the band onto the region between J[sn] and C[sn].

On one axis, applying the first expansion and then the nth yields exactly the images of the (n+1)st. A middle v first produces v−s and v+s. If v is in the lower half of the cut, v−s is below the cut and supplies index zero. The other image supplies indices 1 through n+1. In the upper half, v−s supplies indices 0 through n and the upper image supplies the last one. Outside the cut both applications are translations.

The choice of cuts after that first expansion needs checking. A point in a top strip stays above J under both images, so the x cut stays the top cut. Its two new x coordinates may select different y cuts. Its y coordinate already exceeds **both** y cuts, hence both choices translate y up by exactly the same amount. A bottom point stays below both. The east and west argument interchanges x and y. For example the six-letter x strip has x = 0 through 3. After the first expansion x may be 4 or 5, changing the y cut from −2,400 to 3,500. The point necessarily has y ≥ 8,357 or y ≤ −8,356 before expansion. Both y cuts and their full widths lie strictly between those values. This also explains why a horizontal cut change on a vertical passage is harmless. Thus **Eₙ(E₁(z)) = Eₙ₊₁(z)** at every source in D.

[StripGeometry.lean](StripGeometry.lean) formalises the expansion, including these three concrete plans. The lemmas `Plan.compose`, `Plan.outward` and `Plan.unique_preimage` respectively establish the composition law, exact transport of exteriors of uniformly enlarged rectangles and existence and uniqueness of the source site. With this definition of J, C is a uniform enlargement of J in every example. The proof file compiles with Lean 4.34.1 and the standard library. Its scope ends at the geometry.

### Why the motion lifts

At block index n assume the entrance pose translated by sn, the visited box K[sn], the initial labels B on all images Eₙ(P), and virgin labels beyond C[sn]. This holds at n = 0. The head is in a corner so its image is unique.

Translate each corner portion rigidly. In each strip, repeat its whole reference passage in n+1 successive copies, starting at the near edge and proceeding in the direction of its entry heading. The exit condition joins adjacent copies, then the next corner. Consecutive corner cells have the same translation because the only way to change the sign along an axis in D is to cross the intervening strip. A switch between top or bottom cut choices in an outer side column leaves that column on the same side of both cuts, and likewise for rows. A one-cell step entering or leaving a strip therefore joins exactly the indicated pieces.

At any read, distinct source sites have disjoint images. Each copy of a given source has received the same earlier writes in the same order as in the reference. The statement follows by induction over the translated moves, including repeated passages of the same strip. The labels seen are just those of the reference, which proves the path. At the end F is reproduced on Eₙ(P), including dependencies untouched in the block. Each extent increase lies in a corner and translates to the same outward increase on the enlarged box. A strip site cannot create a new extremum because its tangential copies lie inside the enlarged pre-existing extent and its normal coordinate only translates. The final pose and box are consequently those required at index n+1.

There is no hidden assumption about cells outside C. Every possible read and the terminal arrival of block n is inside C[sn]. At the end, everything beyond C[sn] is still virgin. Every element of E₁(P) belongs either to P or to the exterior of C by construction. In the first case its Eₙ images have the checked final value. In the second they all lie outside C[sn] and the same comparison was made against virgin. Taking the union and using the composition law gives precisely B on Eₙ₊₁(P). All cells beyond the still larger C[s(n+1)] are virgin as well. This proves the next induction hypothesis without any condition on the omitted interior.

### Clocks and area

Let d be the reference length, e the number of strip departures, g the number of first visits including the terminal arrival, and f the number of those first visits lying in strips. The starting head has already been counted. Each added copy supplies exactly e moves and f discoveries, even if a strip is traversed repeatedly. Counting discoveries by the location of the newly reached cell makes a crossing's first arrival part of its own copy. The terminal head is in a corner. Thus at index n ≥ 0 the next block takes d+en moves and adds g+fn cells. Summation gives

- T(n) = T + dn + e n(n−1)/2
- A(T(n)) = A(T) + gn + f n(n−1)/2.

With positive e and f the time and area are quadratic while their increments are linear. Between boundaries, monotonicity gives A(t)/t → f/e. Width and height increase by 2s per block. Whenever f = 8s², the box area and A have the same leading coefficient, so the fill fraction tends to one. The whole read set stays outside J[sn]. Every fixed cell is eventually left behind. A translating periodic tail would have bounded width transverse to its drift, which is incompatible with four expanding sides traversed each block.

## Three cases

| Quantity | LRRRLR | LRRRRLLR | LRLLLRRLRLL |
|---|---:|---:|---:|
| Reference entrance T | 120,843,081,688 | 14,997,281,622 | 2,678 |
| A(T) | 289,784,779 | 1,669,590,584 | 729 |
| s | 2 | 19 | 2 |
| Top and bottom x cuts | 0, 0 | 4,000, 4,000 | −2, −3 |
| East and west y cuts | 3,500, −2,400 | −8,000, −8,000 | −1, 0 |
| d | 273,628 | 6,223,630 | 876 |
| e | 64 | 5,776 | 128 |
| g | 136,704 | 3,107,716 | 232 |
| f | 32 | 2,888 | 32 |
| Cells in P | 2,365,561 | 4,242,044 | 482 |
| Image comparisons | 2,365,613 | 4,245,122 | 550 |
| Outside C | 136,740 | 3,110,642 | 276 |
| Limit A(t)/t | ½ | ½ | ¼ |

For LRRRLR the entrance head is (4,696, 8,516), facing north. K is [−8,560, 8,580] × [−8,515, 8,516]. J is [−8,400, 8,420] × [−8,355, 8,356]. The box grows west, south, east, north twice. The unvisited total in the box at block boundaries is 2,160,733 + 4n. The difference T(n) − 2A(T(n)) is 120,263,512,130 + 220n. Thus a literal claim of exactly one new site per two moves throughout the expanding regime would fail.

For LRRRRLLR the entrance and cuts are those of the [original proof](https://github.com/lcww1/turmite-field-atlas/blob/601b674e8d8c0b4d5d5c088b4eb677d3370e87f5/data/short-sweep/trillion/square/PROOF.md). The new checker constructs P with a work queue independent of the original depth ordering. The [blank replay](eight-checkpoints.csv) counts 142 positive-time returns to the origin, the last at 5,765,663,044. The same expanding omitted rectangle excludes any later return.

For LRLLLRRLRLL we start the induction at the fourth northern clock of the formal indexing, where the first clock has index zero. At index k the north pose is (−3−2k, 5+2k) facing north. The first five northern clocks are checked directly. With the two-lap recurrence applied from k = 4, the values for all k ≥ 0 are

- Tₖ = 454 + 300k + 64k²
- A(Tₖ) = 121 + 88k + 16k²
- Box dimensions (13+4k) by (12+4k), leaving 35 + 12k unvisited cells.

The clock and position agree with the [formal boundary theorem](https://github.com/lcww1/turmite-lean/blob/3f87fc8d87abc4e61f92ad000ad06677f0f7da45/TurmiteLean/Highways/SquareCircuit/Boundary.lean). The area law here follows from the strip check, with its separate computational trust assumptions. The existing Lean theorem that every compatible word has the same physical head path transfers this area result to those words as well. No equation for all three rules beyond these checked examples is claimed.
