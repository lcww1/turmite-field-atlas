# Counting long reads from returns alone

One can force many large nonzero reads using only distances from a centre. For the mixed word LRL this works at every scale. Use the same argument for any mixed word with at least one letter occurring an even number of times. This includes LRR, LLLRR, LLRRL, LRRLL, LLRRR and LRRRL, and the conclusions pass to all their literal powers. The parity argument below does not cover the roots LRLL or LRRR.

Write z(t) for the head immediately before departure t and use the maximum norm throughout. At a nonzero read the radius is the greatest distance from the site since the previous departure there. Only reads with a previous departure count.

**Ring inequality.** Fix a lattice site p and integer h ≥ 1. Start blank. Suppose the walk completes K trips from p to distance at least 2h and back. The trips are time-ordered with disjoint interiors. They need not be consecutive. Then on the ring of sites exactly h from p there have been at least

    K − 4h + 1

nonzero reads with radius **at least h**. The bound counts reads, which can occur at the same site. The previous departure may predate the trips. The same bound holds on any finitely painted tape if the trips start after the last first visit to an initially nonzero site. In that case the charged reads all occur at or after the first selected trip starts. Without this timing assumption subtract at most the number of initially nonzero sites on the ring.

For example, 101 completed trips from the origin to distance 50 and back suffice to force at least two nonzero reads on the radius-25 ring with radii at least 25. The [blank LRL count](ring.csv) reaches 101 such trips in the first 100 million moves. The same run has 126 trips to distance 20 and back, forcing at least 87 qualifying reads on the radius-10 ring. These are finite examples. No continuing rate of return is assumed.

## Proof

Select a letter T with even positive count. If T is L, attach to the head the unit face to the right of its incoming edge. If T is R, attach the face to the left. Use an imaginary incoming edge at time zero. A turn other than T keeps this face. A T turn transfers to the diagonally opposite face sharing the departure site. The attached faces all lie on one checkerboard class.

Give a gate (a physical lattice site) a bit equal to the parity of the number of T letters in the word prefix of length equal to its current colour. The bit changes precisely when T is used, including on wrap since the full T count is even. A set bit implies a nonzero colour. For LRL with T = L the bits for colours 0,1,2 are 0,1,1.

Split each selected trip at a time with distance at least 2h. In either leg the attached face crosses the boundary of the square of face centres at distance ≤ h−½ from p an odd number of times. Indeed the face distances at the ends are at most ½ and at least 2h−½, in some order. A transfer crossing this boundary uses a gate exactly h from p.

For counting it is important to use **only crossing gates**. A gate belongs to the cut when its pair of diagonally opposite faces in the fixed checkerboard class straddles the face-centre boundary. The physical ring has 8h sites. The cut uses exactly S = 8h−2 of them. On each of the four sides of the 2h by 2h square of face centres there are h centres of the chosen checkerboard, each contributing two outward diagonals through that side. Exactly two of the corners belong to this checkerboard, and at each such corner the diagonal leaving through both sides is counted twice. Every T departure at a cut gate crosses, whichever of its two possible directions occurs. The number of set cut bits therefore changes by an odd integer on every leg.

For consecutive legs, let A_i be the count at their endpoints. The sum of absolute changes is at least 2K. Total downward variation is at least (2K−S)/2. Each unit can be assigned to a distinct cut site whose bit is set at the start of its leg and clear at the end. Its first read in that leg is nonzero. If there was a previous departure at that site then the intervening path includes the start of the leg, at least h away from every cut site. This is a qualifying read. A first read of an initially painted site can be charged at most once.

If there are gaps between trips, insert those gaps as additional intervals when computing variation. Their change need not be odd, but they cannot reduce the total variation. Their endpoints are at p, so the same argument charges any downward change in a gap. This proves the stated bound.

## Quantitative obstruction to bounded radii

If all sufficiently late nonzero radii are ≤ r, choose h = r+1. Beyond the common threshold and all first reads of initial paint, **no site can support more than 4r+3 completed trips to distance 2r+2**. A witness involving arbitrarily late thresholds would suffice to refute bounded radii, without identifying any fixed recurrent site.

There is also a uniform bound on the total number of late visits per site. Between successive visits to p separate those gaps that reach distance 2r+2. There are at most 4r+3 such gaps. Each of the at most 4r+4 remaining clusters of visits lies from its first through its last visit in the radius-(2r+1) square about p. If U(q) is any uniform upper bound on moves in a confined interval begun at its centre, each cluster contributes at most U(2r+1)+1 visits. This reasoning applies first to every finite prefix and hence also to the full future.

One elementary choice is U(q)=4(2q+1)² n^((2q+1)²) for a word of length n, by counting local configurations and excluding a finite trap. The [incidence bound](https://github.com/lcww1/turmite-field-atlas/blob/main/data/short-sweep/excursions/local/PROOFS.md) improves this to U(q)=O_word(β^q), where β=1+2n²/(ab) for a letters L and b letters R. Rotating the initial heading is allowed. For LRL, β=10.

For a literal power, project colours modulo the root length. This preserves every head position, and every nonzero projected read is nonzero for the power.

## Reproduction

[ring.cpp](ring.cpp) simulates the physical walk on a guarded tiled array. For each pair of consecutive origin visits it records the greatest distance reached. A suffix sum counts the completed trips to at least 2h. The file has columns word, moves, h, trips, lower bound. Only positive bounds are included.

    c++ -O3 -std=c++17 ring.cpp -o ring
    ./ring 100000000 | diff -u ring.csv -

This simulation supplies examples. The ring inequality uses no trajectory calculation or finite horizon.
