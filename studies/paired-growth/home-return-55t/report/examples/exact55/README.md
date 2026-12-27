# Exact delay to first loss

Liam Welsh (lcww1) · RLLLLRRRRR · 27 December 2026

Run `sh checkLean.sh` from this directory with Lean 4.34.1 and leanchecker on PATH. Survival55.lean imports the earlier natural-trip result. Its two final declarations print their axioms.

Take any reachable trip in progress. Freeze the current board without writing. Suppose home reaches the target by a strict prefix L, which excludes the target. The remaining suffix S from the present head up to the first return home is simple, is disjoint from L and excludes the target. A pose includes the incoming direction. The two lists may share cells.

Read S in order. Look only for cells also in L whose digit **on the starting board** is 0 or 4. The first such departure, counted from one, is exactly the first disconnection. If there is none the route survives without interruption until home. This calculation does not update the board.

The reason is that a shared site has only two legal incoming directions. One belongs to L. The other can occur only once in S. No earlier write on the suffix can change the digit tested there. The rule switches turn only on 0 and 4. The earlier result rules out replacing the route by a different one at this first change.

* Survival55.stepIff characterises the very next departure.
* Survival55.exactDelay identifies the static delay with first loss on the actual writing walk. Its horizon is the length of S.

The theorem concerns the first loss. A later join can bring the same target back. The two-restorations example has losses at delays five and one, then both targets are reachable at home. This proof does not predict the restoration time, the time of arrival at an opening board or the time to side 153. It is conditional on the stated geometric hypotheses and the reachable-trip invariant.

The Python and native simulation code are outside the Lean proof. The prior [50 trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/home-return-50t/) contains the precursor argument. Thanks to Tim McNamara for the slow-grower census.
