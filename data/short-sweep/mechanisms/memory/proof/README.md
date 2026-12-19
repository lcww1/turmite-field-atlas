# Two square-root bounds for the literal walker

18 December 2026 · [Final Lean theorems](Results.lean) · [Axiom audit](checks/audit.log) · [Replay log](checks/replay.log)

The same cell supplies an increasing lookback gap in **every** block. It is the cell where the block starts. It reads 0 at offset 0 and 1 at offset 4. On its next visit it reads 2. The crucial property is geometric. Every intermediate point lies to the left of or above that cell in the schedule frame. This remains true after inserting arbitrarily many copies of the growing pieces.

## Result and proof status

Use the physical state, old-colour read, departure clock and `LongRead` from the [published memory study](https://github.com/lcww1/turmite-lean/tree/b540e60e23b4f4d7cb036508c5cb5b643829d8e8/studies/short-sweep/decisions/memory). Let $M(T)$ be the maximum time between consecutive departures at a common site with the later old colour nonzero, both before $T$. Include zero in the maximum. First encounters with initial paint have no predecessor and make no contribution to $M$.

The two results below hold under the schedule coverage and seed hypotheses specified afterwards. $T_n$ is the start of block $n$, with zero at the preparation cut. The listed anchor is in physical north-positive coordinates.

|  | 16-letter rule | 18-letter rule |
|---|---:|---:|
| Word | `LLRLRRLLLRLLLLRR` | `LLRLRRLLLRLRRRRRRR` |
| First block length $F$ | 34,944 | 841,248 |
| $T_n$ | $432n^2+34512n$ | $9216n^2+832032n$ |
| Anchor | $(6n,6n)$ | $(24n,24n)$ |
| Consecutive gap | $5772+144n$ | $34980+768n$ |
| Lower bound on $M(T)^2$ for $T\ge F$ | $45T$ | $61T$ |
| Upper bound on $M(T)^2$ | $(95\cdot35808)^2T$ | $(93\cdot859680)^2T$ |

The later read fails the window test exactly when the window is **strictly shorter** than the stated gap. Thus each path has $M(T)=\Theta(\sqrt T)$ and neither is a highway. These conservative bounds leave room for much larger gaps near other corners. No sharp maximum follows from the displayed constants.

### What the kernel checks

1. [Square](Square.lean) defines the start clock, the positional constraints for a translated base point and separation between visits to a common cell. If the base coordinate bound is $B$ and shift norm $qn$, two visits differ by at most $\lfloor2B/q\rfloor$ blocks. Every earlier base x coordinate is strictly below $X+q$ for the block-zero anchor $(X,Y)$. This proves freshness at the next anchor. The separation of all intervening visits follows from one-sided coordinate inequalities.
2. [Lookback](Lookback.lean) derives reads 0, 1 and 2 under the actual physical update. No read value is a premise. It defines the maximum over attained gaps, proves the window threshold and applies the existing finite-paint highway implication. [Bounds](Bounds.lean) uses the most recently completed block for the lower bound. An upper bound holds for every gap and every integer horizon, including unfinished blocks.
3. [Boxes](Boxes.lean) proves the passage from a finite set of rectangular bounds to the shape conditions for every block and copy number. [Envelopes](Envelopes.lean) gives 14 and 24 boxes. Their admissibility is verified with `decide +kernel`. [Results](Results.lean) proves `result16` and `result18` for the literal turn lists.

The hypotheses for each literal theorem are finite initial support, zero initial ink on the nonnegative diagonal, and `Covered`. This last condition places each block departure in an allowed translated box. A base departure has offset $f+dn+pk$ with $p$ the repeat length and $0\le k\le n$. Its translation is $(n-k)r+ks$ for the box's adjacent or identical square corners. The physical frame maps a translated schedule point $(x,y)$ to $(Y-y,x-X)$.

### What remains external

The input paths come from the [verified switched schedules](https://github.com/lcww1/turmite-field-atlas/tree/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions/forks) and the [prepared transfers](https://github.com/lcww1/turmite-field-atlas/tree/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions/expansion). [boxes.py](boxes.py) checks the prepared words and initial paint, tests the geometric inequalities on all 35,808 and 859,680 base departures, and emits the table by taking coordinate and offset ranges. The earlier certificates justify that these schedules describe the prepared walks indefinitely. The extraction, the original dynamics certificates and their connection to `Covered` are outside Lean. The results are conditional physical-walker theorems plus an integer verification of their geometric input.

## A separate theorem for all finite starts

At the cut immediately before step $u$, let $D_u$ count the nonzero sites that will be visited at or after $u$. This is a hindsight observable, following [the future-dependency experiment](https://timclicks.github.io/turmite-autoresearch/2026/10/21/a-highway-needs-almost-nothing/). A site is identified by its next departure. [Cuts](Cuts.lean) proves existence and uniqueness of that representative and finiteness of the count. Let $p_t$ denote the last departure time at the site of departure $t$, with zero as a placeholder when there is none.

For any finite paint, [full_identity](Cuts.lean) gives the exact sum over cuts $1,\ldots,T$. It equals the sum of three terms.

* Completed ages before $T$, using zero for colour zero and first reads.
* $t$ for each initially painted first read of nonzero colour before $T$.
* $(T-p_t)_+$ for each nonzero read at $t\ge T$. The sum may be cut off at any sufficiently large right endpoint. Only finitely many terms are positive.

[Pulse](Pulse.lean) proves the one-step change. Subtract one for a nonzero read at the current site. Add one when the new colour is nonzero and the site will be read again. In particular each cut changes $D$ by at most one.

For a fitted square, the initial term is eventually constant. [Boundary](Boundary.lean) proves that the last term is eventually at most $2CT$, with $C$ the upper coefficient for $M(T)^2$. Every relevant late interval ends before $2T$ and costs at most $M(2T)$ cuts. At most $M(2T)$ right-side times can contribute. This gives a rigorous bridge from a leading age sum of order $T^{3/2}$ to the same leading sum of live counts. The [pointwise phase analysis](../rectangle/PHASE.md) is a further mathematical calculation with separate finite checks.

## Reproduction

The [clean run](checks/summary.txt) used Lean 4.34.1, checked 16 axiom lists and replayed 59 modules, including the nine new proof modules and every imported TurmiteLean source in the pinned memory package. The two finite envelope checks use no axioms. Other audited results use at most the standard Lean axioms for propositional extensionality, classical choice and quotient soundness.

Use a fresh external working directory. Set `DECISIONS` to the [pinned Atlas decisions tree](https://github.com/lcww1/turmite-field-atlas/tree/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions). The research launcher payload is

~~~sh
bash "$PROOF/recheck.sh" "$DECISIONS" "$FRESH_SCRATCH"
~~~

The script regenerates and compares the envelopes, checks the pinned base hashes, builds in the new directory and runs the axiom audit and independent kernel replay. It does not write into the archived sources.
