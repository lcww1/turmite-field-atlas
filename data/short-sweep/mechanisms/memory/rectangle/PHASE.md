# The live count can oscillate even when its time average agrees

18 December 2026 · [Rectangle proof](README.md) · [Comparison figure](comparison.png) · [Exact phase knots](phase.csv) · [Live-count identity](../proof/Cuts.lean)

Let $D_u$ be the number of nonzero sites at the cut immediately before departure $u$ that will be visited at or after $u$. This follows the measurement in [turmite-autoresearch](https://timclicks.github.io/turmite-autoresearch/2026/10/21/a-highway-needs-almost-nothing/). It is defined with hindsight.

The 18-letter Atlas preparation and [Lutfalla’s LLRRRL rectangle](https://arxiv.org/pdf/2505.05426) both give a mean live count through time $T$ asymptotic to $2\sqrt T$. At a particular cut their behaviour can differ by an amount of order $\sqrt u$. The 18-letter preparation approaches $3\sqrt u$ at **every** phase. The rectangle ranges between about $2\sqrt u$ and $4\sqrt u$ twice per revolution.

## Pointwise limits

In each example start the clock at its prepared state and let $T_N$ be the start of block $N$. Write $T_{N+1}-T_N=F+JN$. For $0\le\theta\le J$ put $u=T_N+\lfloor\theta N\rfloor$. The result is uniform on this whole range, with a bounded error whose size may depend on the schedule.

$$ D_u = N\,\Psi(\theta)+O(1). $$

| Rule | $J$ | $\Psi$ | Limit points of $D_u/\sqrt u$ |
|---|---:|---|---|
| `LLRLRRLLLRLLLLRR` | 864 | 36 | $\sqrt3$ |
| `LLRLRRLLLRLRRRRRRR` | 18,432 | 288 | 3 |
| `LLRRRL` | 128 | Piecewise linear through $(0,32),(32,16),(64,32),(96,16),(128,32)$ | $[2,4]$ |

Dividing $\Psi$ by $\sqrt{J/2}$ gives the normalised cut profile because $u=(J/2)N^2+O(N)$. The remaining $F$ steps at the end of a block contribute only bounded pointwise error. Each step changes the live count by at most one. Every fixed phase is approached by integer cuts. For the rectangle the count at $\theta=0$ and at $\theta=32$ differs by $16N+O(1)$.

## Derivation

A site is live immediately after a nonzero write whose value the walk will read again. It leaves the live set on the last departure, even if that departure leaves paint. The [one-step Lean theorem](../proof/Pulse.lean) accounts for both changes at each step.

For these three paths each remote open-side family is indexed by block layer $m$ and a tangential integer $h$ ranging over $0$ to $m$ up to bounded end strips. In the 16- and 18-letter preparations the sites come from lattice residues modulo two adjacent shift vectors $R,S$. Decompose each repeated-piece base point uniquely as $b=c+vR+wS$ in a half-open fundamental parallelogram. For a site $c+(m-h)R+hS$ the visiting block is $m-v-w$, with copy number $h-w$ or $m-h-v$ according to orientation. In the six-letter case use the [explicit ring partition](README.md). A finite initial region has only finitely many visits by the radial bound. The number of corner sites that can be live at any cut is bounded, since only a bounded number of nearby layers can straddle the cut.

In each open-side family the chronological visit ranks are 0 through 11 on the 16-letter walk and 0 through 3 on the other two. These fit the physical alphabets. Thus the first departure writes a nonzero colour, and the site stays live until its last read. Let a family's first and last times be

$$ T_m + A_0 m + C_0 h + I_0,\qquad T_m + A_1 m + C_1 h + I_1. $$

Write $m=N+k$. Only boundedly many $k$ can contribute, since both block offsets and $h/m$ are bounded. For $x=h/N$, subtracting $T_N$ and dividing by $N$ puts these endpoints at $kJ+A_i+C_i x+O(1/N)$. Each $C_i$ is nonzero. Accordingly the number of $h$ for which the cut lies inside the interval equals $N$ times the width of the following set, with uniformly bounded rounding and endpoint error.

$$\{x\in[0,1]\mid kJ+A_0+C_0x<\theta\le kJ+A_1+C_1x\}.$$

Summing widths over families and $k$ gives $\Psi$. The [phase checker](phase.py) computes this continuous piecewise-linear function using exact fractions. For each first endpoint it adds a derivative of $1/|C_0|$ on the interval between $A_0$ and $A_0+C_0$, modulo $J$. For each last endpoint it subtracts the analogous derivative. The mean over a period fixes the additive constant. It is

$$\frac1J\sum_{\mathrm{families}}\left(A_1-A_0+\frac{C_1-C_0}{2}\right).$$

This follows by integrating interval widths over $\theta$ and summing the period shifts. A second calculation clips the two affine inequalities directly, checking every knot and each intervening midpoint. For the rectangle the derivative is $-1/2,+1/2,-1/2,+1/2$ over four intervals of length 32. For the other walks it vanishes throughout.

The mean of $\Psi$ is respectively 36, 288 and 24. Summing over complete blocks and the final incomplete block yields

$$\frac{1}{T^{3/2}}\sum_{u=1}^{T}D_u\ \longrightarrow\
\frac{2\,\operatorname{mean}(\Psi)}{3\sqrt{J/2}}.$$

The limits are $2\sqrt3/3$, 2 and 2. This agrees with partial summation of the age laws using the [boundary theorem](../proof/Boundary.lean). No claim of pointwise equivalence follows from that average.

## Direct tests

For the rectangle the [literal replay](rectangle.py) records physical positions and old colours, then traverses the record backwards. At each cut a visited site's next old colour determines its live status. Future steps after the last recorded block cannot touch any site with previous paint at the selected cuts, because $2\cdot100+16<2\cdot121-16$. The [51 recovered counts](literal.csv) use 17 phases at each of revolutions 64, 80 and 100.

The [interval calculation](clip.py) needs no simulation at the queried cut. For a cut in block $N\ge72$, only layers $N-8$ through $N+8$ can be live. In a repeated side class all valid previous-to-next intervals have the form

$$s+8h<u\le t+8h,\qquad 16\le h\le m-16.$$

For corner classes the test uses their individual clocks. Counting the integer interval directly reproduces every one of the 34 literal counts at revolutions 80 and 100, the two eligible sampled blocks. The same calculation evaluates 17 phases at each of 1,024, 1,048,576 and $10^{12}$ revolutions. [Exact large-index counts](large.csv)

The piecewise limit and the ring arithmetic are mathematical arguments supported by integer and rational checks. The generic cut and update identities are kernel-checked in Lean. The three phase profiles have not been formalised in Lean.
