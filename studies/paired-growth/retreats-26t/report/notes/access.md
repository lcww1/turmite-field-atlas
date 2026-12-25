# What has to change for the two marker digits to separate?

**Liam Welsh (lcww1) · RLLLLRRRRR · 24 December 2026**

This note follows the [blank-board restriction](marker.md). A frozen circuit is the route obtained by turning from the digits at a single instant, without writing. The physical walker still writes after every read. The frozen path from home agrees with that trip up to the next home. Freezing the board again after individual writes shows when a circuit temporarily connects to home.

## Two small circuits around the pair

At the last measured home the two digits at A = (47, 10) and B = (47, 9) are both 9. The westbound arrival at A turns north and belongs to a four-pose circuit. Northbound arrival at B belongs to a distinct twelve-pose circuit. Neither contains home.

[PairGate26.lean](../lean/PairGate26.lean) verifies the finite shape, the first possible switch and its trip phase. These conclusions are conditional on the two circuits, the initial equality and the alignment stated in the file. The [endpoint check](../code/pairgate.py) reconstructs these hypotheses from the last home board. It explicitly checks both edge-label identities on every legal pose in the field and a collar around it. Beyond that collar the checkerboard labels and zero digits satisfy the identities directly.

* The circuits occupy 14 cells. Two cells use both legal headings. On the remaining twelve cells the walker would have to arrive from the unoccupied heading and read 0 to change the turn.
* The entry at (47, 9, S) is too late to be first. In that trip it must immediately follow (47, 10, E) with the same read. A zero there would already have changed the first circuit.
* That leaves **eleven** approaches. The first switch must be in a trip whose **starting home clock** is divisible by eight. The switch clock itself can have a different phase.
* The whole first switching trip follows its initial frozen path. Neither upward passage is used, even after the switch. Thus the digits are still equal on return. At a later home the first split requires exactly one unmatched upward passage. A digit split, a turn split, the required pair of turns and an eight-pose circuit are four different events.

Of the eleven approaches, only (48, 7, W) is already on zero. This does not predict that it will be first.

### Lower bounds

[The port table](../data/pair-gates.csv) numbers subsequent trips from one. The row with eligible = 0 is excluded exactly. For the others the numerical lower bounds are a separate algorithmic calculation. They complement the Lean phase and exclusion proofs.

Use nodes for legal poses at y ≥ 0, join the ends of each initial frozen edge for free, and join the two headings at a site for the number of writes to its first change of turn. Allow switching freely at the two central cells. Give all boundary nodes and the entire exterior one common node at zero cost to one another. This permits arbitrarily long exterior paths. Ignore all steps after crossing south until the return home, since none can visit the upper half. Compute distances from home.

Here is the induction justifying those distances. If n completed trips started with an active central pair, no upper visit on the next trip can have level above n. Otherwise take the first ascent past n. It requires a changed turn at the departure site. For a rise from level j the opposite heading has level above n, and the rise costs at most the initial number w of writes to switch. The higher heading could never have been used on an earlier trip by induction. The lower one was unavailable before j active trips and could be used at most once on each later trip, by simplicity. Inactive trips never leave the central square. At most n − j writes were possible before this trip, fewer than w. The frozen-step theorem excludes a new mid-trip shortcut. This proves the claim, including the base case.

At each port the opposite heading is on a protected circuit. Until the first switch that heading cannot supply writes. If the port is at level j and needs v visits, at least j + v − 1 active trips must precede its switching trip. The two-cell graph maximises the possible number of active trips by elapsed trip count. Filter by phase zero to obtain the [bounds](../data/pair-gates.csv). The finite search for the first admissible rank stops only when a value is found. This is a lower bound without an arrival guarantee.

## Does the mechanism occur elsewhere?

The [retrospective scan](../code/translated.py) uses the 100 starting checkpoints, ten billion moves apart. It rewinds each to the most recent home. For each of four rotations it tests every legal placement of A in −51 ≤ x ≤ 72 and 5 ≤ y ≤ 71. It retains the earliest sample at each placement and orientation with the two equal digits and the exact frozen circuits. It follows each through the last complete return within the next billion moves. The observed walks all come from one blank start. Rotations relocate the measurement on the actual board, never the walk itself.

The proof in Lean concerns the original coordinates. The generalisation to the other placements here is an empirical check. The starting phase is recalculated separately from the edge labels. The [trial table](../data/translated.csv) records the first events in each window. Zero in a time column indicates no event in that window. The [saved trips](../data/analogues.csv) check the switch, first digit split and first exact eight-pose circuit. Overlapping windows, censoring at one billion moves and selection on a particular shape make these descriptive counts unsuitable for estimating a probability at the original marker.

The short replay first checks that the target was disconnected at the previous home. It checks the exact arrival heading throughout the trip and the frozen target circuit after every turn change. A retreat here requires a transient connection, disconnection on return, no physical hit of the target pose, and a larger minimum radius. Releasing a target physically visited on that trip is counted separately. Radius is max(|x|, y, −1−y), so the reference frame remains the original axis. Neither a rotation nor a translation preserves this distance in general.

## How a changed prefix can still retain the old minimum

The [earlier two criteria](../lean/Radius25.lean) cover a last cut already close enough or an unchanged route to the old minimum. For cases left open, [Detour26.recover](../lean/Detour26.lean) gives a third sufficient criterion. At each changed turn on the old prefix, follow the new frozen board until the first old pose. If this is the **next** old pose, the new route has inserted a detour. Returning to the switched site from the opposite direction supplies exactly that successor. Composing these replacements reaches the old nearest pose, with the extra lengths added. The proof permits several detours.

The [retrospective check](../data/detours.csv) found eight unresolved trips, seven historical and one new. In seven the old nearest pose survived by this argument. The extra lengths per switched edge were 4, 12, 16 or 20 moves. The remaining trip at 9,388,238,105,860 went from old index 6 straight to index 41 in three moves, missing the nearest point at index 9. Radius increased from 41 to 42. The new test is sufficient only. Failure by itself cannot predict a retreat. The next independent check starts after this run.
