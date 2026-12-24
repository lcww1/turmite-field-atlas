# What was measured

The working rule is `RLLLLRRRRR`, one walker and an initially blank infinite square lattice. It reads a decimal digit, turns, increments modulo ten and moves forward. North is positive y. Headings 0, 1, 2 and 3 are north, east, south and west. Clock t describes the position **before** departure number t, after t completed moves. Home means (0, 0, N). A trip runs from one home to the next. Travel through a cell in the other heading is a different event.

The [questions fixed at the restart](../input/protocol.md) precede the prospective interval. The two sufficient tests for radius, the 18-visit bound, edited examples and finite neighbourhood searches were developed during analysis. They are exploratory. The older 23–24 trillion window supplies the original shifted landing. The same example appearing in multiple tables counts only once.

## Physical evidence and the growth test

The Ryzen CPU resumed from the full 24-trillion count and last-departure ledger. A ten-million-move pilot matched on the M5 before dispatch. The pilot was discarded from the main clock. The main job ran to a prescribed physical endpoint. Neither a synthetic start nor a shortcut advanced it. The M5 used independent C++ passes for the ordered outer trace and trip numbers, reflection, high-radius trips, contact counts, gaps and forward and backward counts of long trips. The 101 regular samples include both endpoints. Additional records on entry to a monitored region do not count as regular samples.

[checks.csv](../data/checks.csv) numbers layers from zero. The perimeter is called layer 1 in the text. A departure reading 4 turns left, then writes 5, so the next departure will turn right. A departure reading 0 similarly leaves the next turn left. A visit is not itself a switch.

The side-153 prediction is a first arrival at (−56, 76, N), with a 1 to 2 write at (−55, 75) two moves earlier. The predicted side-154 pose is (77, −77, S). The proposed 570-digit word is `0021`, 65 copies of `0011`, `0002`, 75 copies of `1001`, then `10`. [live.py](../code/live.py) distinguishes observed landings from the [conditional test](../code/conditional.py), which puts a head on a copy at (−56, 0, N) and takes 152 preparatory moves followed by 570 moves. Persistence of the reverse approach is a check on the background. It does not supply a time for natural contact.

## What a marker opening means

On a frozen board each pose turns according to the current colour and moves once without writing. The marker is (48, 10, N) and the centre is (44, 0, S). A projected link to home exists if the target's frozen circuit passes through home. The test is repeated after each turn-changing write. A failed opening starts detached, opens at least once during the trip, then ends detached. It is counted once even when there are several joins and cuts. Physical visits are recorded independently. Radius is the minimum over the circuit of max(|x|, y, −1−y), so reflection between rows 0 and −1 preserves it.

The earlier 2–24 trillion data were inherited from the verified study. To extend coverage back to the blank board, the original early variable-width physical ledgers were zero-padded into the final rectangle, checking overlaps and total counts. Inversion to the preceding home gave 271 distinct intervals through 2 trillion. At the two sites, the early replay included both headings. The two southbound visits to (48, 10) occurred at 7,989,404 and 2,485,238,016. They do not count as northbound visits.

For each interval, compare cumulative counts at every cell of the initial target circuit. A change of successor requires a write reading 0 or 4. Reject an interval from the fast test if a switch on either starting circuit is possible, either site is visited or either circuit is connected initially. On all other intervals the first change is impossible. Replay flagged intervals move by move and compare the final ledger. The early five active intervals total 5,850,936 moves. The [block table](../data/block-tests.csv) covers whole trips up to the last home. Any partial final trip is covered by the physical logs. The [saved starting boards](../witness/moments.csv) support a second, literal Python check of every relevant trip, all changes of connection, continuity of the detached circuits and the direction of each physical visit.

The two tests use only the last cut and the original route. Take the first pose at the old minimum. The cut site lies on the final circuit, so a cut within that minimum suffices. Otherwise compare the net turns before that first minimum along the old circuit. Unchanged turns keep that prefix. A failure of both tests leaves the result open. [Radius25.lean](../lean/Radius25.lean) proves the two implications. The [independent check](../witness/radius.py) traces the final circuit afterwards to score them.

## The 588-move control

A is the change at (47, 10) from 7 to 1, balanced by 6 to 0 at (28, 10). B changes (47, 8) from 8 to 0, balanced by 2 to 4 at (50, 8). Mirror all four sites across y = −½. The balancing sites are off the physical path. Both endpoints pass reflection, row and column residues modulo ten and the local parity check. The physical poses and turns in [all four trials](../data/outward.csv) agree. Only B changes the read sequence, at offsets 269 and 318. At offset 269 both 8 and 0 turn right. Only 0 changes the future turn. A changes the circuit presented to this write. Combined, they open the link after the read at 267 and cut it after 269. The [short trace](../data/outward-events.csv) distinguishes changes to the link from changes to the physical path.

The recorded path and these local conditions alone cannot imply monotonicity. The corresponding blank-start conjecture remains open. [detour.cpp](../code/detour.cpp) was an exploratory search. [outward.py](../witness/outward.py) verifies the result directly, including both single-change controls.

## Testing individual boards for occurrence

For each consecutive pair of physical count ledgers, let a and b be the departure counts of one cell at the two cuts. A proposed digit c cannot occur anywhere in that closed interval if (c−a) mod 10 > b−a. One such cell per interval excludes an entire candidate board at all intermediate physical clocks. The two [height-four](../data/exclusion.csv) and [marker](../data/outward-exclusion.csv) tables give witnesses for the three complete lifted starts and the combined edited marker board. The lifted examples share the cited digit in every row. A different completion of a local strip is a different board. This argument does not exclude it.

The tables include the count values used in each inequality. Recomputing them from scratch needs the historical ledgers, separate from the compact bundle. The package checks their arithmetic and continuity and supplies the latest trillion's full ledger. Earlier archived files stay on the research volume.
