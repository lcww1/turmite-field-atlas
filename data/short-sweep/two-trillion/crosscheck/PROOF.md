# Certificate for LRLLLLLLLLRL

*Computer-assisted argument, 13 December 2026. The [report](report.md) gives context and credits. The [checker instructions](README.md) separate finite tests from the induction.*

## Starting data

Start at the origin facing north on a blank square lattice. Positive x is east and positive y is north. Headings 0 to 3 are north, east, south and west in that order. A site's raw count is the number of prior departures from it. A move reads the letter at that count modulo the rule length, turns a quarter turn, increments the departure count and advances one unit. A(t) counts distinct head positions at times 0 through t inclusive. The current head can have raw count zero and still be visited.

The [native replay](cert.cpp) records the colour and visited bit. An [independent replay](proof.py) uses unbounded raw counts and records visited status separately, so repeated cycles through colour zero cannot masquerade as untouched sites. The second check proves the stronger property about raw counts used below, conditional on the computations.

At the first arrival with y = 44 the clock is T = 17,582,860. The head faces north at (−40, 44), the visited box K is [−45, 44] × [−44, 44] and A(T) = 7,725. Write M[r] for a rectangle M enlarged by r lattice units on each side. All rectangle endpoints are inclusive. Omit J = [−41, 40] × [−40, 40], so K = J[4], and set C = K[2]. The finite band is C outside J.

A reference block of 2,828 moves terminates at (−42, 46) facing north with visited box C and area 8,445. The order of new extents is east, south, west, north, repeated twice. Every departure and the terminal arrival lie in the band. The raw counts at departure have frequencies (720, 710, 700, 690, 8) at indices 0 to 4, with no higher reads.

## Expanding the band

Use four cuts, each four sites wide. Above J the x cut starts at −1 and below J at −39. East of J the y cut starts at −2 and west of J at 0. Every x cut lies within J's horizontal interval, and every y cut within its vertical interval. A point outside J can therefore lie in at most one cut strip. Call the four regions outside the strips the corners, even where they include much of a straight edge.

With lower cut coordinate c, expand a coordinate v at block index n as follows.

| Position | Images |
|---|---|
| v < c | v − 2n |
| c ≤ v < c + 4 | v − 2n + 4k for 0 ≤ k ≤ n |
| c + 4 ≤ v | v + 2n |

Let Eₙ(z) be the product of the x and y image sets of z outside J. In code, y > 3 selects the upper x cut and x > 2 selects the eastern y cut. These tests select the intended cuts on every strip. Where the other coordinate lies within J's range, the coordinate being expanded is already beyond both possible cuts.

**Unique sources.** On one axis the middle interval has n+1 adjacent copies. The two exterior rays translate to meet those copies. On every row above J the y coordinate translates up by 2n and the x partition fills the corresponding row. The lower rows translate down. On all remaining rows each column outside J translates outward and its y partition fills the full height of J[2n]. Consequently the images partition the exterior of J[2n]. The same argument works for every J[r] with r ≥ 0. In particular the band expands precisely into C[2n] outside J[2n], and points beyond C remain beyond C[2n].

**Composition.** Eₙ(E₁(z)) = Eₙ₊₁(z), using union for a set of arguments. In a middle interval the first expansion gives v − 2 and v + 2. For v in the lower half the lower image is below the cut and supplies copy zero. The upper image stays inside the cut and supplies copies 1 through n+1. For v in the upper half the lower image supplies copies 0 through n and the upper image supplies the last copy. Outside the middle interval both operations translate.

The shifted cut selectors cause no ambiguity. For example, in the top x strip the right image of x = 1 crosses x = 2 and now selects the eastern y cut. This strip has y ≥ 41, so both possible y cuts lie strictly below y and also below y + 2. Either gives the same upward shift. At the bottom the shift is down for both choices. Similarly an east or west point can change its choice of x cut only when already beyond both on the same side. A normal coordinate that was exterior to J stays exterior on that side. These observations justify applying the one-axis composition law in both coordinates.

[StripGeometry.lean](StripGeometry.lean) proves these geometric statements for general such plans, with `twelve` instantiating this one. The three main lemmas are `Plan.unique_preimage`, `Plan.outward` and `Plan.compose`. The remaining dynamical argument is written out here.

## Finite requirements and induction

Every maximal stretch inside a strip starts on its near edge, facing across. Its first point beyond the strip is four units in the entry direction from the first strip point, with the same heading. There are two such crossings in each of the four directions. Each takes 16 moves, reading each of 0, 1, 2 and 3 exactly four times. Both endpoints of every move that enlarges the visited box lie in corners. The block itself starts and ends in the northwest corner.

For each site let B be its pair of raw count and visited flag at entrance, and F its pair at the end. Begin P with all departures and the terminal arrival, 1,239 distinct sites. Add all E₁ images that are in C, iterating to closure. The result has 1,536 sites. The checker verifies

**F(q) = B(z) whenever z ∈ P and q ∈ E₁(z).**

This is 1,604 comparisons, including 764 with q outside C. Those destinations are known virgin since C is the final visited box. This extra test matters even when the head never reads q in the reference block.

Assume that block n begins with the head at (−40 − 2n, 44 + 2n) facing north, box K[2n], labels B(z) on every image in Eₙ(z) for z ∈ P, and virgin cells outside C[2n]. This holds for n = 0.

1. Translate each corner rigidly. Consecutive corner positions have the same shift since changing side requires crossing a strip. A switch in cut choice beyond both cuts has no effect. Repeat each strip passage n+1 times, proceeding through the adjacent copies from the entry edge. The crossing conditions join each passage to the next copy and the last copy to the translated corner.
2. Each site image has a unique source. Every time the reference visits a strip site, each copy sees exactly its own earlier writes in reference order, including writes on previous passages. The same holds for a corner site with its unique image. Induction over moves gives precisely the proposed heading and action at every departure, and reproduces the visit flags on arrivals. At the end, each Eₙ(z) has F(z), including any z ∈ P left untouched in the reference.
3. Every increase of extent occurs in a corner and translates outward exactly. A strip cannot create an extra increase, since its copies lie within the enlarged tangential interval and the normal coordinate just translates. The new box is C[2n] = K[2(n+1)]. The final head is in the required pose for block n+1.
4. Each q ∈ E₁(z) for z ∈ P is either in P or beyond C. In the former case Eₙ(q) now has the checked value F(q) = B(z). In the latter case all its images are beyond C[2n], remain virgin, and the comparison against virgin gives the same equality. Composition supplies exactly the required labels on Eₙ₊₁(z). The exterior of C[2(n+1)] remains virgin. No condition on the omitted interior is needed.

This closes the induction. Every fixed cell eventually lies within the omitted rectangle. In particular, the origin lies in it from the entrance onwards, making the blank replay's last positive-time return at 17,565,564 definitive.

## Area and clock

Charge each new cell to its arrival position, including the terminal head and excluding the already counted start. The eight passages account for 128 departures and 32 first arrivals at strip sites. Each extra copy adds these same amounts over the block. The two-lap indices n ≥ 0 therefore have

- T(n) = 17,582,860 + 2,828n + 64n(n−1)
- A(T(n)) = 7,725 + 720n + 16n(n−1).

The first lap takes 1,394 + 64n moves and adds 356 + 16n visited sites. Its north arrival is (−43 − 2n, 45 + 2n). Putting h = 44 + 2n at each entrance and h = 45 + 2n at each intermediate arrival gives the [reported formula](report.md). Direct checks at h = 40, 41, 42 and 43 extend it to these four earlier points. At the two-lap boundaries both dimensions grow by four. A(t)/t → ¼ and the visited fraction of the box tends to one by monotonicity between consecutive boundaries, since consecutive ratios of the quadratic terms tend to one.

The [challenge runs](cert.log) include a later success at h = 84. At h = 40 a candidate two-lap block has the expected duration and area gain, but fails eight future comparisons. One lap, central cuts and a candidate starting at h = 39 fail the crossing test. Clearing only the terminal visit flag breaks one future comparison. These are tests of the specified cuts and entrance, without a claim of earliest possible certification.

## Transfer to prepared starts

Let a rule's cyclic repetition begin `LRLLL`. For each z ∈ P use B(z)'s raw count reduced modulo the target length as initial colour, leaving all other sites zero. Start at (−40, 44) facing north with the local clock reset to zero. This gives 518 marked sites, with 175 ones, 174 twos and 169 threes. In the certified path, every future read inside C lies in P by repeated closure and composition. A site that has expanded beyond C cannot return to C under further expansion. All other future reads were initially zero. Thus at each departure the target reads the same raw count modulo its length. Only raw indices 0 through 4 occur. The target therefore gives precisely the same turns forever. For `LRLL` the fifth turn is the first letter again.

**Minimum for this prescribed trajectory.** After two blocks, or 5,784 moves, the omitted rectangle J[4] contains K. Hence the first two blocks list every future read at every original mark. At a site required to start at raw index c, its jth local departure, numbered from zero, needs letter c+j of `LRLLL`. A zero start gives letter j instead. [The site audit](seeds/support.csv) lists the first wrong move for every site with a disagreement. There are 349, each requiring a nonzero mark since the prescribed path fixes the prior local departure count regardless of all other colours. The other 169 sites are each read once and both letters turn left. Erasing them simultaneously preserves all turns. The remaining marks are 175 ones, 173 twos and one three. This proves minimal support for this exact infinite head path and starting pose, among such compatible target rules. It gives no lower bound for reaching a square by another path. Changing the fifth letter to get `LRLLR` breaks both prepared starts on move 342.

**Visited history.** Neither prepared seed inherits any visited flags. They start with one visited site, the head. The 7,724 old departure sites of the blank run intersect the entire future path in exactly the 518 sites above. All are reached by local time 1,399. The initially counted head is outside this old departure set. Thus for all local times u ≥ 1,399,

**A_seed(u) = A_blank(T + u) − 7,206.**

For shorter times subtract 7,724 minus the number of these 518 sites already reached. The [history check](seeds/history.csv) at local time 5,784 gives 1,991 sites versus 9,197 in the blank run. The limiting area coefficient transfers because this difference is bounded. The proof never counts marked cells as visits.
