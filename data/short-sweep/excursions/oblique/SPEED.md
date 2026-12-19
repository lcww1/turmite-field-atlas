# A speed limit for the five phases of LLLRR

For a blank walk with head position `p(t)` after t physical moves, the following bound holds for every t.

    t ≥ s · max(0, ‖p(t)‖∞ − 4)

Consequently a translating tail with onset A, period P > 0 and displacement v must satisfy **P ≥ s ‖v‖∞**. This necessary condition has no period cap or onset cap. It leaves open whether a tail or recurrence occurs.

| Word | Phase | First-layer cost m | Cost forced in predecessor if minimum attained | s |
|---|---:|---:|---:|---:|
| LLLRR | 0 | 36 | ≥ 40 | 38 |
| LLRRL | 1 | 22 | ≥ 24 | 23 |
| LRRLL | 2 | 10 | | 10 |
| LLRRR | 3 | 6 | | 6 |
| LRRRL | 4 | 4 | | 4 |

This is a mathematical reduction with finite exhaustive checks in [frontier.py](frontier.py). Run `python3 -B frontier.py` and compare [bounds.csv](bounds.csv). It does not use Lean or assume the observed orbits continue to behave similarly. The constants are lower bounds. No claim of sharpness for real walks is intended.

## The face description

Use LLLRR beginning at zero-based phase i. Phases 3 and 4 give RRLLL and RLLLR. Reflect horizontally to obtain the table spellings for those phases. Rotating the whole walk then allows any signed coordinate to serve as east, with no change to the turn sequence. The initial heading can therefore be arbitrary below.

At each step attach the head to the unit square on the left of its incoming directed edge. Initially extend an imaginary incoming edge into the origin. Because vertical and horizontal movement alternate, the attached squares always have a fixed checkerboard parity. Each lattice vertex is the shared corner of two such squares. Call that vertex a gate. A left turn keeps the attached square. A right turn transfers the head to the diagonally opposite square across the gate. In both cases the next gate tested on the resulting square is the next corner counterclockwise after the gate just used.

A gate is active when it awaits the **second** R of the cyclic word. Exactly the R moves toggle activity. At each face the parity of the number of active gates thus toggles on arrival or departure by transfer. Initially it is even, including phase 4 where all four gates are active. Whenever the head is on a face other than the initial one, that face has odd active degree. In one uninterrupted stay there, each corner is therefore tested at most once. Indeed some active gate must transfer, and it cannot have changed before the head reaches it. Other gates may transfer sooner.

## One frontier column

Take integer x ≥ 2. Stop immediately before the first transfer from the line of face centres at x + ½ to x + 1½. Suppose this transfer eventually occurs. Focus on all faces with centres at x + ½. Each has corners A, B, C, D in counterclockwise order starting at the northwest corner. Thus A and B are its two gates on column x and C and D lie on column x + 1. The right neighbours have never been occupied. C and D can only have been tested from this face. In any finished stay on it, C and D were tested either once each or neither. Consequently they agree in colour, and the first outward transfer must be at C.

At the stopping time write `(u,v,b,h)` for each face's four counts.

* u and v count all tests at A and B from either incident face.
* b counts tests at B made by this face alone.
* h counts completed C,D pairs here. This also counts all tests of A by this face, because the only way to test A here is immediately after a D miss, and every such miss is followed by A.

For an ordinary face, no stay is in progress at the stopping time. For exactly one terminal face, a stay is in progress just before testing C successfully.

The routine `local` starts with four zeros. It admits any sequence of outside tests at A or B by the corresponding left neighbour. A miss increments the count and leaves the face idle. A transfer into this face forces successive corner tests up to the next transfer. An exit through A or B restores an ordinary state. On an exit through C, the routine records the state immediately before this transfer, omitting the pending C test. This exhaustive closure includes all possible histories at a face. It deliberately relaxes the order of arrivals imposed by the remaining grid.

## Connecting the faces

For each face define

    X = v − b        Y = u − b.

X counts tests of B by its left neighbour. To interpret Y, write e for transfers into the face at A and f for transfers out at A. Every test of B by this face follows either a missed test of A from this face or an incoming transfer at A. Thus b = h − f + e. The corresponding number of times the left neighbour finishes at A while retaining or gaining the head is (u − h) − e + f = u − b. On that neighbour the next test is B of the frontier face immediately above. The initial and terminal poses are outside the left-neighbour layer. Therefore Y of each face equals X of the next face above, with zero values beyond the finite support.

Each state gives a directed edge X → Y weighted by u + v. The sum of these weights counts every physical test on column x exactly once. The true column gives a path from zero back to zero with exactly one terminal edge. Optimising this relaxed problem gives a lower bound on the true cost.

## Charging neighbouring columns

For a face g in the frontier, its left neighbour at A performs u − h tests at A, and Y tests at the B gate immediately above. Each stay on that left neighbour handles at most one test of each of these gates. It therefore has at least max(u − h, Y) stays. The neighbours so counted are distinct and constitute the whole layer x − ½.

Let Q(x) count the transfers across column x up to this stopping time, and let q(j) count the R letters in j tests of the cyclic word in the chosen phase. Each stay on the layer x − ½ is finished and accounts for two transfers on the two bounding columns. Hence

    Q(x−1) + Q(x) ≥ 2 Σ max(u − h, Y)
    Q(x) = Σ (q(u) + q(v)).

The script uses the difference as an additive second weight on each edge. Among paths with smallest first weight it minimises this second weight, which lower-bounds Q(x−1).

To check the minima, it suffices to retain u + v ≤ 40 per face, since larger values alone exceed every reported first minimum and the counts never decrease. All retained X,Y lie in [0,40]. Unused faces form a zero-weight loop at 0. Every other edge has positive first weight. Therefore ordinary minimum paths from 0 to a given value and from that value to 0 can each be taken simple. The two relaxations in `distances` compute their lexicographic weights. The script tries every terminal edge between those paths. The [exact output](bounds.csv) gives the table's first minima and predecessor transfer bounds.

For phases 0 and 1 a minimum column requires at least 15 and 9 predecessor transfers respectively. The predecessor count is odd since the head started west of the corresponding cut and is now east. A gate making 2j transfers requires at least 5j tests for both phases. For 2j+1 it requires at least 5j+4 in phase 0 and 5j+3 in phase 1. Summing gives at least 39 and 23 predecessor tests respectively, even if only one gate has an odd transfer count. Every column strictly behind the current physical position has been tested an even number of times once it lies east of the origin. Every horizontal arrival there is followed by one vertical move and then a horizontal exit. This rounds the predecessor counts to 40 and 24.

## From a finite frontier to all times

If the east coordinate at t is r ≥ 4, the attached centre is at least r − ½. Every column x from 2 through r − 2 has therefore experienced the stopping event described above. At t its physical test count is even and at least m. If the count at t is exactly m it was also m at the stopping event, so the predecessor bound applies. In phase 0 pair every 36 with the preceding ≥ 40, and in phase 1 every 22 with the preceding ≥ 24. These pairs are disjoint, with at most one unpaired minimum at x = 2. All other unpaired columns cost at least m + 2. In the last three phases simply sum the lower bounds. The resulting cost is at least s(r − 4). Rotation gives the asserted norm bound. Substituting t = A + jP, p(t) = p(A) + jv and letting j tend to infinity proves the period inequality.

## Independent diagnostic

[check.cpp](check.cpp) simulates the original vertex rule and independently checks the matching counts, charge inequalities and minima at the first eastward crossings. The five billion total moves on the M5 Pro are a diagnostic. The unbounded result depends instead on the reduction and finite state enumeration.

```sh
c++ -O3 -std=c++17 check.cpp -o check
for i in 0 1 2 3 4
do
  ./check "$i" 1000000000
done
```

Compare with [observed.csv](observed.csv). The temporary grid is guarded. For phases 3 and 4 the tested positive coordinate is before horizontal reflection. Home counts use an incoming north heading and omit time zero.
