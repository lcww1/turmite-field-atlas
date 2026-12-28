# Four moves at home

Liam Welsh (lcww1) · 27 December 2026 · RLLLLRRRRR

With Lean 4.34.1 and leanchecker on PATH, run `sh checkLean.sh` here. No external library is needed. The checker builds each dependency from source. The development uses Std. Thanks to Tim McNamara for drawing attention to this slow-growing rule.

## What is proved

The home pose is (0,0,N). A pose includes the incoming heading. A path lists its departures in order and excludes the final arrival. The original square consists of four poses at different cells. Reachability from the blank origin is a hypothesis. The direction lemmas cover both orientations.

Read the four old digits. A departure with digit 0 or 4 changes the turn available at that cell to the next visitor. There are two legal incoming headings at the cell. The change swaps their old exits. No other site changes exit. In Square60.lean, rewire proves this identity from the actual four writes. The first four moves themselves follow the original square.

If exactly two positions i and j change, take them in trip order. Follow the old exit of the heading opposite to i. Include the terminal opposite pose in the inserted segment.

* When that segment ends at the opposite of j, the next physical trip resumes immediately after j. Theorem oneCircuit gives its entire ordered trace. Theorem lostSegment shows that a marker on the other segment is reachable just before j, then unreachable immediately after the write at j and through the remaining square writes. It is absent on the following physical trip. This includes a proof that an outside legal path cannot enter the closed discarded circuit, even on the unbounded grid.
* When the two opposite headings are on separate circuits, each segment returns to its own starting port. Theorems twoCircuits and bothRead give the exact order and prove delivery of targets on both segments.
* Theorem delivery applies to any set of changes, including four. Its certificate is a nonempty simple return on the exit map computed from the original field. It proves both physical first returns, the full order of the next trip and the equivalence between membership, frozen reachability and a real read. The specialized two-change proofs construct this certificate by concatenating untouched old paths.

The old-board geometric conditions are explicit. In the two-switch theorems a Block is a path on the old board with no changing departure in its interior. Candidate poses must be distinct on the forecast home loop. For the loss theorem, the discarded loop must exclude home. The claims do not predict when the square is reached. The Python extraction, the archived trillion-move prefix and reachability of individual saved boards are outside the formal proof.

[Preceding study and examples](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/home-return-55t/)
