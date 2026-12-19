# No unit diagonal translation

**Theorem.** Suppose the infinite repetition of a finite L/R word starts with LRLL and has no two consecutive Rs, including across its cyclic boundary. From any tape with finite nonzero support, a positional translating tail cannot have displacement (±1,±1) in any positive period. There is no restriction on width or onset. LRL, LRLL and their literal powers satisfy the hypotheses.

Use the old colour at each departure, increment the colour cyclically, turn and move one unit. Write p(t) for the site after t moves. Suppose p(t+P) = p(t) + v eventually. By a rotation take v = (1,1). Each incoming and outgoing directed edge, and hence each turn, repeats shifted by v once the positional relation holds also at the preceding move. The period is greater than two. Indeed P = 1 cannot give that displacement, and a two-move repeat with this drift would follow a north-east staircase on fresh sites, requiring both turn letters.

Use the transverse level q = x−y. The repeated block has a highest level H. Sufficiently far along the tail all visited sites and their immediate neighbours were blank and untouched before the repeat. Each site there has a finite list of visits. Translating by v adds P to **every** time in this list. To see this, all far sites have no prefix visits and the shifted events have predecessors in the periodic region. Each fixed level is one orbit of the translation on lattice sites. Thus every sufficiently far site on level H is visited.

Every time a particular site is visited, its incoming axis is the same. Time parity at a site is fixed by checkerboard parity, and the axes alternate. At the top, both adjacent positions have level H−1. Coming from the west and going north takes L, coming from the north and going west takes R. The first visit at a far top site turns L. The fixed axis therefore forces all its visits to go east then north. Its second visit would turn R, so it is visited exactly once.

Take a far site z on level H−1. It has a northbound arrival at time a from the top site just south of it and an eastbound departure at time c toward the top site immediately east of it. Each event is unique. The two top sites differ by v. The visit to the southern one has time a−1 and to the eastern one time c+1, so

    c+1 = a−1+P,      a < c.

At z a left turn uses exactly one of those two upper incidences. The first visit turns left. The two incidences occur at distinct times, so both associated turns are L and no other L is possible. The initial LRLL therefore forces exactly three visits, at times a < b < c. The directed pairs are respectively north to west, south to west and south to east.

Now put s = z−(1,0). All westbound arrivals at s occur at a+1 and b+1. The two southbound arrivals at z came from s+v. By translation all southbound departures at s occur at b−1−P and c−1−P. In particular the **last** southbound departure is at

    c−1−P = a−3,

four moves before the **first** westbound arrival. The former must have come eastward and turned R. The latter must turn northward, also R. A site cannot be revisited in fewer than four moves, since the two axes alternate and both displacement components must cancel. The two visits are therefore consecutive at s. This contradicts the cyclic prohibition of RR.

The statement concerns the actual displacement of a period, without normalising its coordinates by their gcd. A period with displacement (2,2) need not admit any smaller period with unit displacement.
