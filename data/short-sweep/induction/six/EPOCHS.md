# Independent radius checker

[epochs.cpp](epochs.cpp) explores the same symbolic tree as the potential checker. It uses a separate representation of spatial validity, potential equations and rollback. Its branch and leaf ownership convention is identical so that every job can be compared.

A crossing enters x≥0 at (0,0) facing east. On first contact, sites in 0≤x<r and |y|≤r can carry any of the three LRL colours only when the excursion has stayed within distance r of them. All other first contacts read zero. Every observed initial colour fixes a potential difference between the two diagonal left faces at the site. The search assumes this condition on queried sites only. Its applicability to a physical crossing requires the separate face argument.

## Offset line clocks

A counter for each column u counts moves crossing out of its horizontal distance-r band. For an eastward step from x increment the counter for x−r. For a westward step increment the one for x+r. Rows have matching counters for vertical moves. For each site store the sum of its column and row counters at the last write. The sum is nondecreasing along the current path and increases precisely when the head leaves the site's distance-r square along an axis. Even if the other axis is already outside, an additional increment cannot affect the stale test. The first departure of the excursion starts every counter at zero, and each initially unknown site is inside its band in both directions.

The guard allows fewer than 4,096 previous moves and each move increments exactly one counter. Thus the sum cannot wrap a 16-bit integer. The separate row and column ranges have room for a radius through 10 within the spatial guard. Exceeding either guard fails the job.

## Symbolic reads

A first R means initial colour 1 and writes 2. A first L can mean initial 0 or 2 and writes 1 or 0, respectively. In this case keep a single ambiguous marker. On its next read an R resolves the initial colour to 0 and an L resolves it to 2. If stale, only the latter can occur. A known stale nonzero colour closes the branch. No potential difference is required for an ambiguity that is never resolved.

Potential components are explicit circular lists. A label contains a component identifier and the XOR offset to that component. For a new equation between different components, XOR every label on the smaller list by a common value chosen so the equation holds, then join the circular lists. An equation within one component is checked immediately. Reversing the joins in order restores both original lists and all offsets. Deterministic steps run in a loop and save their overwritten colours and line-counter indices for rollback. Only unresolved binary choices require recursion.

## Build

```sh
c++ -std=c++17 -O3 -pthread epochs.cpp -o epochs
./epochs 4 2 12 0 4096
```

Arguments are radius, workers, number of binary choices in the split, first job and exclusive end job. The radius-six partition is 0 through 32,767 at split depth 15. Compare by job number since worker completion order varies. All job rows are required for a full verification.
