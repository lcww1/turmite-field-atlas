# What starts the second wait?

Liam Welsh · RLLLLRRRRR · 25 December 2026

## The walk and the two events

A time counts physical moves since the blank start. At the current site read a digit 0–9, turn left on 1–4 or right otherwise, increment modulo ten and move one square. A turn changes for the next visit when the current read is 0 or 4. Home is (0,0,N). A trip ends at the next return to that pose. Freezing the board means following its current turns without incrementing any digits. An arrival includes the heading.

Use any of the four rotations of a pair of adjacent sites A and B. B is one step below A in local coordinates. Track P, the upward arrival one step beyond A, and Q, the upward arrival at B. A passage downward from A into B contributes equally to both sites. The remaining difference in writes on a complete trip is the indicator for P minus that for Q. This is the content of [Wait27](../lean/Wait27.lean).

* **Opening** is the first trip with a turn switch on the relevant circuits. Save its ending board. The digits are still equal in these trials.
* **Separation** is the first subsequent home at which P and Q lie on distinct frozen circuits, provided they began on one circuit. A shared circuit that comes apart and reforms during a trip does not qualify.
* **Split** is the first home with unequal digits. The last trip has used exactly one passage. A separation can be temporary and can be followed by several reunions.

## Results proved in Lean

The statements are about a reachable home board and complete trips under the stated rule, with the legal pair geometry from Wait27. No probability distribution or bound on the next home time is assumed.

1. On a shared circuit the trip uses both P and Q or neither. Equality therefore survives the separating trip itself. Each of the two old directed arcs P→Q and Q→P must lose at least one successor. Otherwise that arc would remain a path. This is a necessary condition. Following changed edges until they hit the old circuit again gives an exact check of which pieces reconnect. The reconstruction is computational.
2. On a **silent** separating trip neither passage is used. The two broken arcs then require different physical sites. At each such site the walker takes the other legal heading, departing exactly once. The digit at the beginning of the trip must be 0 or 4. If both arcs depended on a single shared site, the two old headings there would leave no third legal heading for a silent change.
3. The edge labels from [Paint](../lean/Paint.lean) agree all along a frozen circuit at home. On a trip using both passages, each passage and home change label together. On a silent separation, the other heading at a changed site had the opposite label because the site's starting digit was even. Thus the shared circuit started opposite home. Home changes label, P and Q do not. Either way, **at the separation home both passages have the home label**. This restarts the parity test. Before the first solo passage, the number of subsequent complete trips missing both must be even. Count matched trips separately. A clock restart does not imply a fresh independent draw or a specified wait.
4. An even cheaper local test applies when the digits agree. From Q follow the first two intermediate arrivals on the frozen board. A four-move path Q→P exists exactly when both intermediate turns oppose the turn at Q. Whenever that path exists equality survives the next full trip, regardless of writes elsewhere. The path has to be absent at separation. A longer route can replace it, as the [first reproduction](../examples/README.md) shows.

The relevant statements are [Separation28](../lean/Separation28.lean) and [Four28](../lean/Four28.lean). The proof log includes the axioms and Lean kernel check. The finite clock times, placement search, and prediction errors come from simulation. The kernel does not certify the empirical tables.

## Forecast test

The [protocol](../input/protocol.md) fixes the primary comparison. Choose the latest home at or before each ten-billion checkpoint from 27T through 27.99T. Use the existing translated and rotated placement test, retaining only the first occurrence per (x,y,rotation). A window lasts one billion moves from that home, counting completed trips. The strict primary set excludes placements in any of the six earlier studies. The inclusive line contains the primary set. The [supplement](additional.md) uses intervening billion checkpoints from 27.20T and excludes both historical and main placements. Overlapping windows and repeated homes all come from the same walk. Do not add the inclusive and primary counts.

On a frozen board take the union of the passage circuits. Consider sites used on only one heading of that union. For each, divide its total departures during 26–27T by the number of further departures needed for its turn to change. Use the maximum S. A positive S gives 150036688885.75 / S estimated trips. The scale and all historical counts are unchanged. Assess the two circuits separately to call a side, abstaining for a tie. The fixed comparison reuses the original estimate without subtracting elapsed trips. The revised one computes it afresh at separation. Both compete against the **same remaining wait**, including the split trip. The total wait from opening and time spent waiting for separation are recorded separately.

The native replay pauses at each forecast home until Python has written and flushed both the prediction and the board. This is prospective in **replay order**. Physical blocks may already have run on the Ryzen. The initial protocol preceded the physical launch. The code locks and sampling extension are dated locally in [reference](../reference/). No scoring used future information to refit an estimate. A forecast with no finite value or without an observed split does not enter the paired error summary. Error is the larger of estimate/actual and actual/estimate. A factor of one is exact.

The four-move test and the study of the first change to each circuit after separation were developed during this interval. Their numerical results are exploratory. The signed calls in the tables are +1 for A, −1 for B and 0 for no call or no observed split. Circuit changes refer to the sequence of frozen poses at successive homes. An intermediate change undone before the next home is excluded.

## Reproduction and boundaries

* The native interval starts from the 27T ledger and ends at 28T. The count and last-departure fields are little-endian unsigned 64-bit words per site. Rows go from south to north, within each row from west to east. Heading codes 0,1,2,3 mean N,E,S,W. Coordinates are absolute.
* The ordinal replay checks block continuity, home clocks and outer departures. The separate vector implementation checks selected full ten-billion blocks including endpoint counts, last departures, position, heading and the saved before/after boards. Supplementary snapshots are obtained by replaying their enclosing block with endpoint checks.
* [The reproduction archive](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-separation-28t-20261225) contains `data/frozen.bin`, which alternates single-line JSON metadata and 20,064 digit bytes. `data/arcs.bin` holds one pre-trip board per row of [arcs.csv](../data/arcs.csv). For each changed departure on the old circuit, the bridges field lists the old index, the first old index reached on the new board and the number of moves to reach it. P has index zero. Site lists can overlap for trips using both passages.
* The earlier sample is provided separately. It is a retrospective check of the mechanism. Prior observations are excluded from the new forecast scores. The small standalone examples use no native binaries.
* Side 153 is the first expansion from side 152. The 570-move prediction concerns **the next expansion**, from the natural landing on 153 to 154. A forced approach on a copy and an unchanged reverse route are conditional checks only.

The slow-grower question and comparison census come from [Tim McNamara's turmite-autoresearch](https://github.com/timClicks/turmite-autoresearch). For the earlier edge-colouring argument see Gale, Propp, Sutherland and Troubetzkoy, *Further Travels with My Ant*. This continuation, analysis and Lean developments are by Liam Welsh (lcww1).
