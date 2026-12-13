# LRRRRLLR grows a square indefinitely

**Computer-assisted proof for review · 12 December 2026**

One ant starts at the origin, facing north on a blank square lattice. It reads colour c, turns according to letter c of LRRRRLLR (indexed from zero), increments the colour modulo eight, then moves one unit. Positive coordinates point east and north. Let A(t) count all distinct cells occupied through the arrival at time t. The visited flag is independent of colour, including colour zero.

## Claim

There is an exact expanding regime from the following entrance. This is a sufficient entrance, with no claim that it is the first one. For integers n ≥ 0 define

- T(n) = 14,997,281,622 + 6,223,630 n + 2,888 n(n − 1)
- A(T(n)) = 1,669,590,584 + 3,107,716 n + 1,444 n(n − 1).

At T(n) the head is at (13,857 + 19n, 20,425 + 19n), heading north. The visited box has width 40,878 + 38n and height 40,867 + 38n. Its four sides move out by 19 cells each over the next block of 19 circuits. The number of unvisited sites inside the box at T(n) is 970,642 + 38n.

Consequently **A(t)/t tends to 1/2** and **the fraction of the box visited tends to 1**. Every fixed cell is eventually left behind. The claim concerns the visited set. The entire colour field need not converge to a uniform square.

## Why the expansion works

The long straight parts of the path can be lengthened. Several small patterns on the sides must stay attached to particular corners. Inserting strips at the coordinate axes fails a colour comparison. The insertion sites below work for all 19 circuits taken together.

### 1. Expand the plane

Take s = 19 and w = 2s = 38. On the x axis set c = 4,000 and on the y axis set c = −8,000. Split each axis into the part before c, the w integers starting at c, and the part after them. Define Eₙ on each coordinate v by the following disjoint images.

| Source | Image |
|---|---|
| v < c | v − sn |
| c ≤ v < c + w | v − sn + wk for k = 0,…,n |
| v ≥ c + w | v + sn |

Use the Cartesian product on cells. Each image cell inherits its source value. Every target coordinate has exactly one source. E₀ is the identity. Crucially, **Eₙ(E₁(z)) = Eₙ₊₁(z)**. For a middle coordinate, E₁ gives two points w apart. Exactly one is in the original middle interval. Expanding that one produces n + 1 copies, and the other point supplies the last copy at the correct end. The two outer intervals translate directly. The same argument holds for every set of labelled cells, including the exterior of a box containing both cuts.

The two strips cut the plane into nine regions. The four outer corner regions translate rigidly. Each of the four side regions becomes n + 1 consecutive copies. No step in the reference trace touches the central region.

### 2. Check a single reference trace from blank

[entrance.cpp](entrance.cpp) turns and moves from blank for exactly T(0) steps. It checks the allocation limits on every move and verifies the endpoint, box and area by scanning the grid. Let C be the entrance box expanded by 19 on each side, namely [−20,448, 20,467] × [−20,460, 20,444], endpoints included. Outside C everything is virgin. Only the outer 96 layers inside C are exported. The unchecked interior will never be needed.

[check.py](check.py) reads the exported values, including the visit flags, and executes 6,223,630 moves. It rejects any read in the omitted interior or outside C. The final head is 19 cells east and north of the initial head, with the same heading. The box expands in the order west, south, east, north, repeated 19 times. All changes of box extent occur in the corner regions. There are 3,107,716 new cells.

On each entry to a side region, the head enters from a corner and points across the strip. Its first position outside the strip is the entry position translated by 38 along that heading, with the same heading. The checker verifies the crossings, including transverse position. There are 19 passages in each direction, 5,776 moves in strips, and 2,888 first visits attributable to those strips.

### 3. Close the set of cells on which the proof depends

Let U be the set of sites read in the reference block together with its terminal site. Form the smallest P containing U and closed under including every image in E₁(P) that lies in C. On this rim, moving to any E₁ image reduces depth from the nearest edge by 19. The checker verifies this decrease for each image as it scans from depth 95 down to zero. Hence no newly required point has been skipped. Images outside C are in known virgin territory.

Write B for the initial symbol and visit flag, and F for the state after the reference block. The finite test is

> For each z in P and every q in E₁(z), F(q) = B(z).

The trace and closure succeed on **4,242,044 sites**, with **4,245,122 image comparisons**, including **3,110,642 outside C**. The equality includes the visited flag. These counts come from the checker. Timing and area alone would give no such guarantee.

### 4. Induct

At block n require the expanded initial values on Eₙ(P), virgin cells outside Eₙ(C), the stated head and heading, and the entrance box enlarged by sn on all sides. The blank computation proves the base case.

Follow the reference trace in order. Translate each corner segment and traverse each encountered side segment in each of its n + 1 copies, in the direction of travel. At every crossing, the exit from one copy is the translated entrance of the next, or the translated continuation in the adjacent corner. Each copy sees its own earlier passages in exactly the original order. Its state therefore agrees when a cell is read, even on revisits. This establishes every move without needing a hypothesis on the omitted interior. Every box extension is in a corner, and the translated extrema give precisely the claimed next box.

At the end, the field on Eₙ(P) agrees with the expansion of F there. Anything outside Eₙ(C) is still virgin. Since E₁(P) lies in P or outside C, the comparison in step 3 gives the required values on Eₙ(E₁(P)) = Eₙ₊₁(P). The exterior of Eₙ₊₁(C) remains virgin. The head is in the northeast corner, so its final translation also gives the next entrance exactly. This closes the induction.

Count discoveries on the first departure from each virgin site and include the terminal arrival separately if needed. The initial head already counts as visited. The terminal head is in a corner and is counted just once. Every extra copy of the four side regions adds precisely the reference strip totals, giving

- T(n + 1) − T(n) = 6,223,630 + 5,776n
- A(T(n + 1)) − A(T(n)) = 3,107,716 + 2,888n.

Summation gives the formulas. Subtraction from the box area gives the unvisited count. The interval between consecutive entrances is O(n), whereas elapsed time, visited area and box area are all of order n². Monotonicity between successive entrances implies both limits at all integer times. Each expanded read set lies within 96 layers of a boundary moving out by 19 per block. Hence any fixed site is read only finitely often. This expanding path cannot be a fixed-period translating highway, which would stay in a strip of bounded transverse width.

## Reproduce and challenge

Use a 64-bit host with Python 3 and a C++17 compiler. The independent blank replay needs about 2 GB of memory. From a fresh writable copy of the square directory, run the following.

~~~sh
c++ -std=c++17 -O3 entrance.cpp -o entrance
./entrance > fresh.bin
python3 check.py fresh.bin
python3 check.py rim.bin.gz
python3 query.py 21664540532 100000000000 1000000000000
~~~

The decompressed rim SHA-256 must equal 456b63b27c508fa078c6127455dbacf4388370babc04700fd0bca3d353fb22e1 to confirm the supplied rim against the blank run. The quick check alone proves propagation conditional on that rim. The separate blank replay connects it to the specified initial condition. The two programs are independent of TurmiteCore and Golly. This is a computational proof with a written induction, pending independent review.

[query.py](query.py) locates a block by integer binary search and resolves a partial circuit by repeating the crossed strips. It returns the exact move count, area, box dimensions, head coordinates, heading (NESW = 0123), symbol about to be read and block index. [Checkpoints](queries.csv) beyond the direct trajectory are consequences of the recurrence. They should stay distinct from physical simulations.

As a separate test, a second implementation matched 139,044 distinct recorded times through 21,664,540,532 moves. It continued from an earlier saved state for 20,000 circuits. Beyond the reference block the expansion predicted all 67,929 subsequent changes of box extent tested, 149 additional pose and area records and 181 further archived area and box records. The exploratory run helped identify the pattern, so these are consistency checks. The proof rests on the blank entrance, finite checks and induction above.
