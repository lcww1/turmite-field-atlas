# Same walk, different frozen connections

Liam Welsh (lcww1) · RLLLLRRRRR · 25 December 2026

This note concerns two different experiments on a square lattice. A *physical* departure reads the old digit, turns, increments the source digit modulo ten and advances one cell. A *frozen* circuit follows the same turns without incrementing anything. An incoming pose has a position and a heading. Use N, E, S, W numbered 0 to 3 and north as increasing y. A clock labels a pose before its departure.

At 35 trillion moves the two poses of interest are C = (44, 0, S) and W = (−45, 46, W). Neither is the home pose H = (0, 0, N). A shared circuit for C and W does not imply that H can reach either. A shared frozen circuit with H can also disappear before the physical ant gets there.

## 1. What can a record of every pose tell us?

**Itinerary theorem.** Fix the rule, the initial pose and every departure pose through a finite interval, including the pose just after its last move. At each cell let n count its departures. A new initial board gives exactly that itinerary if and only if its digit at every cell generates the same first n local turns as the recorded digit. The possible initial boards form a Cartesian product over the editable cells.

On the jth departure at a site the read is its initial digit plus j−1 modulo ten. Matching the next turn at the current site forces the next pose and leaves the same local comparison with one fewer departure. Conversely the next pose specifies the turn. Induction proves both directions. The final digit is the initial digit plus n modulo ten.

For this rule the two cyclic runs are L on 1–4 and R on 5–9 followed by 0. With n positive, a word containing both turns locates its first boundary and hence its initial digit uniquely. A constant word of length n fits in exactly m−n+1 positions of its run of length m. If n < m, just one choice changes turn on the next read. A cell with no departures permits all ten digits if edits there are allowed. Six reads always determine the digit. This is a statement about positions and headings. A trace including the actual colours distinguishes many of these boards immediately.

## 2. What does a single changed turn do?

An incoming heading h is legal when x+y−h is even. At each cell there are exactly two legal incoming poses. On a fixed board the successor on legal poses is a permutation, since the chosen turn pairs the two inputs with the two outputs. Reversing a turn exchanges the two outgoing arcs. On any finite alteration of the blank board all frozen orbits are finite. From any starting pose take the union of its blank four-cycle with those of all the new arc destinations. This finite set is closed and the successor is injective on it. The same covering argument works for any finite edit of a field with finite orbits.

One exchange between two different circuits merges them. An exchange between two different poses of a single circuit splits it. This also gives a distance test. Contract the frozen circuits to vertices and give each editable contact between distinct circuits one edge. The minimum number of switches needed to join two marked circuits is the graph distance. Edits stay in the connected components of the chosen edges. Conversely any simple shortest path merges successive distinct circuits. A missing path certifies impossibility. This test allows intermediates.

## 3. Several contacts between the same two circuits

**Splicing theorem.** Hold all other turns fixed. Choose k > 0 contacts of two different circuits. If the chosen contacts occur in reverse cyclic order on the two circuits, switching all k produces exactly k circuits on their combined poses.

Write Aᵢ, Bᵢ for the two incoming poses at contact i. In the original circuits let s(i) and t(i) be the next chosen contacts along A and B. After the switch at Aᵢ the path takes the old Bᵢ exit and reaches B at t(i). Its next segment uses the old A exit at t(i) and reaches A at s(t(i)). The new return map on A ports is therefore s ∘ t. With reversed orders this is the identity. The two intervening segment lengths add, including their departing ports once each. The old segments partition the poses, so no further circuit is left over. The zero-switch case leaves the two original circuits intact.

**Why the order reverses here.** Draw legal frozen traffic through each square using two disjoint rounded quarter turns between side midpoints. Each side carries one directed crossing. This resolves repeated visits to a cell into disjoint strands and embeds the two finite circuits as disjoint simple closed curves. On the sphere the common region between them is an annulus, including when neither curve encloses the other in the plane. At each shared cell a short connector through its middle joins the two strands inside that region. These connectors are disjoint. Both strands have the middle on their left for R and on their right for L. The common region lies on a fixed side of each oriented boundary. Consequently every contact has the same turn, and both boundary orientations have the region on the same side. Cut the annulus at one connector. In the resulting disk the other nonintersecting connectors have opposite orders along the two oriented boundary intervals, since alternating endpoints would force a crossing. Restricting to a subset preserves this order. This topological argument is separate from the Lean implication.

**Two marked poses.** Use n available contacts and a mark on each loop away from those contacts. List the contacts on A from just after its mark and align the reversed B list. The two marks divide this circular list into stretches of sizes d and n−d. Equivalently d is the one-based index in that A list of the first contact after the B mark in its own forward direction. The marks are on the same new circuit exactly when they occupy the same gap of the selected contacts. Thus all selected contacts must lie in just one stretch and at least one must be selected. The number of joining subsets is

    (2^d − 1) + (2^(n−d) − 1).

For n = 0 the answer is zero. The count weights subsets equally. For independent digit choices replace each selected or unselected factor by its own multiplicity. This formula does not cover arbitrary changes elsewhere on the board.

## 4. The 34–35 trillion experiment

Edit only initial digits at sites used during this interval. Of 5,662 such sites, 5,016 are determined and 646 are flexible. The count of assignments is

    2^40 × 3^120 × 4^106 × 5^134 × 6^246.

There are six shared cells on the C and W circuits at the end. Four are forced. The upper gate (45, 1) and lower gate (45, −2) each gave two R turns. The observed starting digit was 9, and the reads were 9 then 0. Every initial digit from 5 through 9 also gives RR. Only 9 leaves a left turn at the end. In the controls using 7, the reads are 7 and 8 and the final digit is 9.

**Universal two-gate result.** Even varying the other 644 flexible sites simultaneously, C and W end on one circuit if and only if exactly one gate ends L. Counting assignments gives (1×4 + 4×1)/25 = 8/25. No probability model for naturally reached boards is assumed.

A short verification fixes both gates to L and takes the closure from C allowing either turn at the other flexible sites. This gives 16 poses excluding W. With both gates R a closure of 828 poses from W excludes C. In the LL case fixed routes from the upper and lower C ports to C take 2 and 7 moves. From the upper W port to W takes 311 moves. From W to the lower W port takes 512 moves. Each route keeps its departures under every permitted background. For either single flip the two ports therefore lie on opposite circuits and the flip merges them. This proves the truth table without enumerating a set whose size has 419 digits.

The same argument uses only the turns guarding the two closures and four routes. Take the sites where an alternative exit could leave either closure, add the route departures, and remove the gates. The resulting 804 turns suffice even with arbitrary other finite edits. The verification constructs both closures again with those pins alone. The four representative circuit lengths need not persist under arbitrary edits.

**Limit.** If untouched sites are free, changing (46, −1) and (46, −2) to 0 joins the marks in an 868-pose loop with both gates still L. Neither site was used. A single untouched change cannot join the marks because all six direct contacts were used. Thus even a complete physical position record can leave frozen connectivity unresolved.

## 5. How many turns must one actually keep?

This is a separate, exploratory minimisation on the 35 trillion board. A *pin* fixes a turn to the recorded value. The gates are always free. The objective is to guarantee all four entries of the two-gate truth table. Pins are chosen once and must work against every allowed combination of other changes. This objective differs from the minimum changes needed for one bypass.

### Reduction to separating six arcs

Set both gates to L. Mark C, the lower C port and the upper C port, in that cyclic order. Call them 0, 1, 2. Likewise mark W, the lower W port and the upper W port as 3, 4, 5. Each marked arc starts with its marked departure and ends just before the next mark. Contract each such arc to its own terminal, and each unmarked circuit to one vertex. For each free non-gate site join the vertices containing its two departing poses. Loops at one vertex can be dropped.

**Criterion.** All six terminals must be in different connected components, and this suffices.

* Sufficiency follows by labelling each component containing an arc by that arc's next mark. A switched non-gate departure still goes toward the same next mark, even at C or W. A finite circuit leaving a mark must hit another marked position or return. The labels therefore force the same six-port return map. Before any switches it is (0 1 2)(3 4 5). A right turn at the lower gate exchanges the departures of 1 and 4. At the upper it exchanges those of 2 and 5. Tracing the four cases gives exactly the required test.
* For necessity take a shortest connection between distinct terminals. Its interior vertices are distinct unmarked circuits. Switching along the path first splices each intermediate loop into the first arc, then exchanges its remaining suffix with that of the last arc. This transposes the two arc destinations. If the terminals lie on different marked circuits, LL already fails. If they lie on the same one, the split separates its target from at least one of its two ports. Switching just that gate cannot join the targets. The finite six-port check covers all 15 transpositions.

### Matching upper and lower bounds

First allow arbitrary finite edits. Then repeat with the 34–35 trillion path prescribed, allowing untouched cells to change too. In the latter problem 5,016 determined sites are already fixed at no cost. All 644 flexible non-gate sites must remain free. Only untouched sites can be pinned. The local product theorem makes every combination of their free turn choices realisable on an edited start board.

For the lower bounds allow edits only inside the measured rectangle. Direct terminal edges must all be cut. Remove the terminals and analyse the remaining components independently, retaining each component's incident terminal edges. For each terminal in a component find its minimum cut from the others. Any separating labelling pays at least half the sum of these minima, since every crossing edge is counted twice. The verifier checks capacity, conservation and a matching cut for each flow. For a single internal vertex one can use the sharper total incident weight less the largest weight. Unpinnable edges have weight 20,065, more than the number of cells.

| Contribution | Arbitrary edits | Path prescribed |
|---|---:|---:|
| Direct terminal contacts | 5 | 1 |
| Two-terminal component | 146 | 146 |
| Three-terminal component | (90+12+90)/2 = 96 | (58+78+58)/2 = 97 |
| Three-arm star | 5 | 5 |
| Two-arm star | 2 | 2 |
| **Minimum additional pins** | **254** | **251** |

For the upper bounds allow the entire exterior to vary, conservatively connecting all excursions outside the rectangle to one vertex. The explicit sets in the pin table separate all six terminals even in this larger graph. Removing each pin in turn also yields a literal counterexample inside the rectangle. The lower bounds already applied to these interior-only attacks. Therefore even allowing pins outside the rectangle cannot lower either count. These are two different optimisation problems. The sets need not be nested or unique. They certify a snapshot, with no automatic guarantee of stability at later times.

## What was checked

* Itinerary36 proves the path equivalence, final digits, six-read bound and local flexibility criterion. Finite36 covers finite changes and the two-port exchange. Cycles32 retains its original blank-start corollary.
* Contacts36 proves compression, the return map, stitching and mark membership given the order hypothesis. Gates36 proves the two cuts and approach-path implication. Six36 proves the labelled return-map reduction and checks the four settings and failures under each transposition.
* The embedding argument, counting, graph construction, shortest-path reduction and cut lower bounds above are mathematical arguments with executable numerical checks. The kernel does not check the raw 36 trillion steps, graph optimisation or planar topology.
* The portable code is in examples. The full verification links its boards to the saved home records, counts and timestamps. The pair scans exercise every pair with a shared cell in the measured rectangle. All nonempty subsets up to eight contacts and deterministic samples above eight are replayed turn by turn. Marks are compared only when both can be chosen away from the tested contacts. Full circuits and lengths are checked either way.

