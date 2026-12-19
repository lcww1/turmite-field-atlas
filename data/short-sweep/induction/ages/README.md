# Bounding the age of a read by the size of its excursion

Take any mixed word w of length n, containing a copies of L and b copies of R. For two **consecutive departures from the same site**, let T be their time difference and r the largest distance from that site in the maximum norm during the interval. The initial colouring may be arbitrary. The return heading may differ from the first heading.

For each fixed mixed word the bound below gives

    T = O_w(β^r / √(r+1)),      β = 1 + 2n²/(ab).

For LRL, β=10. Exact upper bounds from [bounds.csv](bounds.csv) follow. They include intervals ending at a zero read. The last column assumes all colours are zero at the start of the interval.

| Radius at most | Arbitrary colours | Initially blank |
|---:|---:|---:|
| 1 | 4 | 4 |
| 2 | 124 | 64 |
| 3 | 1,444 | 724 |
| 4 | 14,044 | 7,024 |
| 5 | 132,628 | 66,316 |
| 6 | 1,252,156 | 626,080 |
| 7 | 11,872,804 | 5,936,404 |
| 8 | 113,079,724 | 56,539,864 |
| 9 | 1,081,275,988 | 540,637,996 |
| 10 | 10,374,919,420 | 5,187,459,712 |

For comparison, the [earlier box calculation](https://github.com/lcww1/turmite-field-atlas/blob/17bd01e48275c685e12b9b602ab2f6009aae4ca9/data/short-sweep/excursions/local/boxes.csv) gives 1,002,467 for a general LRL prefix confined at radius 5. The consecutive-return hypothesis allows a single correction at the centre. A longer age than 132,628 therefore forces radius at least six. Conversely an excursion of radius m takes at least 4m moves by alternation of axes. The estimates give no assertion that large ages occur.

## A local identity

Translate the return site to the origin and rotate so the first move is horizontal. Use only the T steps from the first departure through the final arrival. Time parity is checkerboard parity. At each noncentral vertex the two incident steps of a visit are vertical then horizontal on even sites, horizontal then vertical on odd sites. At the origin pair the final arrival with the initial departure. These are perpendicular by parity, even when this pair does not describe the actual initial turn. There is exactly one such pair at the origin.

For a visit to (x,y), let h and v be the signs of the horizontal and vertical neighbours used, so h and v are each ±1. On noncentral sites the turn is L precisely when (−1)^(x+y) h v = 1. Give L weight b and R weight −a. Write D for this weight.

We assign a signed charge to each end of every lattice edge. Opposite ends of the same edge have opposite charges. We also assign a coefficient λ to each vertex. The aim is to make

    charge at the horizontal end + charge at the vertical end + λD

at least 1 for every noncentral visit and exactly −3 at the single central pair. The construction is as follows.

* At the origin give both horizontal ends charge −2 and both vertical ends charge −1. Use λ=0 everywhere on the axes.
* At (x,0) with x≠0 give both horizontal ends charge −2(−1)^|x| and both vertical ends its complement to 1. At (0,y) with y≠0 give both vertical ends charge −(−1)^|y| and both horizontal ends its complement to 1. Thus all noncentral axial pairs contribute exactly 1.
* In each open quadrant process sites by increasing i+j, where i=|x| and j=|y|. Let A and B be the outward horizontal and vertical charges already assigned at the respective neighbours closer to the axes. At the current site the inward ends carry −A and −B. Define

      s = sign(xy) (−1)^(i+j)
      c = b if s=1, and a if s=−1
      d = (1+A+B)/c
      λ = s d
      outward horizontal charge = n d − A
      outward vertical charge   = n d − B.

The initial inputs satisfy A≥0 and B≥−1. These inequalities persist, since n/c>1, so d≥0. When both ends are inward the weighted term λD is cd and the sum is 1. Replacing one inward end by the outward one adds nd to the charges and subtracts nd from λD. Replacing both increases the total by 2nd, leaving λD unchanged. This proves the local inequality for all four choices of incident corners.

Sum over the T pairs. All edge charges cancel exactly, giving the identity

    T = 4 + Σ_p λ(p) Δ(p) − 2n Σ_p d(p) N(p).

Here Δ(p) is the sum of turn weights at p, N(p) counts visits using two outward ends off the axes, and d=0 on the axes. The last term is nonpositive. No assumption about the phase or turn at the origin enters the identity.

## Evaluating the bound

Let F consist of the partial sums of turn weights over one copy of w, including the empty prefix. A full period has weight zero. At each vertex Δ is a difference of two elements of F, because the local turns form a contiguous piece of the periodic stack. If the interval starts on blank, Δ itself belongs to F. Consequently

    T ≤ 4 + (max F − min F) Σ_p |λ(p)|

for arbitrary colours. In the blank case replace the last term by Σ_p max(λ(p) min F, λ(p) max F). Sum over the square of radius r. A return to the same site takes a multiple of four steps, so round down to that multiple. These are upper bounds without a claim of optimality.

[certify.py](certify.py) constructs the charges with exact rational arithmetic. It checks cancellation on every edge and evaluates all four local corners by the determinant of the incident directions. The first command verifies the archived LRL table through r=24. The second prints a new table for any specified mixed word.

```sh
python3 -B certify.py
python3 -B certify.py --word LRR --through 10
```

## Growth estimate

We give a direct estimate of the recurrence. It also sharpens the layer estimate for general prefixes in the [earlier box proof](https://github.com/lcww1/turmite-field-atlas/blob/17bd01e48275c685e12b9b602ab2f6009aae4ca9/data/short-sweep/excursions/local/PROOFS.md).

On layer t=i+j of a quadrant put α=n/c. Each output is a linear combination of the two predecessor charges plus α. The coefficient matrix and its common row sum are

    M = [ α−1   α   ]       q = 2α−1.
        [  α   α−1  ]

The first predecessor reduces i by one and the second reduces j by one. The two possible α alternate with t. Hence the product of two consecutive row sums is β. The absolute charges are bounded by the same recurrence with absolute inputs and bounded source terms. Axis inputs are bounded independently of r.

Normalise each row by q. Following the recurrence backwards now gives a two-state Markov chain whose transition probabilities are bounded away from zero and one by constants depending only on w. The next state chooses which coordinate decreases. For estimating paths that have not yet stopped we may extend the chain past the axes using the same alternating matrices.

**Displacement estimate.** In m steps the probability of any given count of first-coordinate decreases is at most C_w/√(m+1). To see this, condition on the states at all even times, including the starting state. The odd states are independent under this conditioning, by factorisation of the successive transition probabilities. Each has conditional probabilities in [ε,1−ε] for some ε>0 depending only on w, since each weight involves at most two strictly positive transition factors. The possible final unpaired odd state satisfies the same condition. The count is now a constant plus a sum of independent Bernoulli variables. For an individual success probability p,

    |1−p+p exp(iθ)|² = 1−4p(1−p) sin²(θ/2).

Multiplying the factors gives an absolute characteristic function at most exp(−c_w m θ²) for |θ|≤π, using sin(|θ|/2)≥|θ|/π. Integrating over [−π,π] and dividing by 2π bounds every point mass by C_w/√(m+1), by orthogonality of integer exponentials. The bound is independent of the conditioned states and hence holds unconditionally.

For a contribution m predecessor steps back from layer t, the count of first-coordinate decreases must lie between m−j and i. There are at most t−m+1 possibilities. The row sums contribute at most a constant times β^(m/2). Thus each charge, and also d, is bounded by a constant depending only on w times

    Σ_{m=0}^t β^(m/2) (t−m+1)/√(m+1) = O_w(β^(t/2)/√(t+1)).

For the equality in order, use (t+1)/(m+1)≤t−m+1 and sum a polynomial times a decaying geometric sequence. In the square, layer 2r−k has at most k+1 sites per quadrant. The same geometric summation gives the claimed O_w(β^r/√(r+1)) bound.

The earlier box recurrence propagates from the outer corner inwards. Its two edge capacities are bounded by the same matrix M applied to the predecessor capacities plus a word-dependent constant, since the allowed count K is at most α times the sum of those capacities plus a bounded term. The same argument uses t=2r−i−j there. The individual visit bounds also obey this growth estimate by the formula for K. This yields the same improvement by a square-root factor for that general prefix estimate, without the consecutive-return hypothesis.
