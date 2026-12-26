# What changes when a detached loop grows?

A pose specifies a cell and a heading. Hold the cell colours fixed and follow their turns. Home, (0,0,N), then lies on a circuit. A write can make another circuit part of that home circuit while the walking ant is already heading elsewhere. Connectivity on this frozen picture can disappear long before the ant reaches any of the newly connected poses.

## The test fixed at 44 trillion moves

Read the [protocol](../input/protocol.md), [hashes](../reference/growth45.sha256) and [generator](../code/growth45.py). Clocks count completed moves. A departure at time t reads the current colour, turns and writes the next colour modulo ten. Its effect is present at t+1. The sample is all insertions of a separate circuit at a turn-changing departure in the upper region, defined by y ≥ 0 and max(|x|, y) ≥ 35. Digits 1 through 4 turn left, the rest right. A read of 0 or 4 changes the turn for the next visitor.

* On the frozen home circuit immediately before the opening, take three successive poses P, Y, Z. The opposite heading at P belongs to a detached circuit Q. Look for the opposite heading at Z strictly before P on the same lap from home.
* Predict complete loss two moves after opening if that earlier pose exists, the write at Z switches turn, and the write at Y preserves turn or joins a third disjoint circuit J. Take J empty for a preserving write.
* Let d be the number of frozen moves from the earlier opposite heading to P. The new circuit should contain all of Q plus d + 2 + |J| poses. Starting at the opposite of P, the order is that pose, Y, the inserted lap of J, Z, the segment after the earlier opposite through P, and the remainder of Q. The rotated lap of J starts just after the opposite of Y.
* On the writing replay the entire old circuit must be connected after P and still after Y, then absent after Z. The closing write is at t+2 and the detached board exists at t+3. The [test](../code/test45.py) also checks order and length. A positive four-cell prediction means a gain of four poses.

The [growth theorem](../lean/Growth44.lean) gives sufficient conditions. The score on negative calls tests the converse on this sample. Success on this trajectory alone cannot establish a general converse.

Each 10-billion-move block owns trips by their starting home clock. The M5 ran a reduced walker seeded only by the 44-trillion checkpoint. It wrote a JSON file of calls before sending it to the Ryzen. The [recorder](../input/record.sh) recorded the file digest or marked a miss before the physical block. The comparison checks those digests against both the saved files and the sender log. This establishes ordering using the receiving machine. It does not require the clocks to agree. Forecast generation can delay physical dispatch without affecting any simulated move. The other three forecast streams use weaker timing evidence and are scored separately.

The physical side uses independent captures. For each selected trip undo the lead-in from its first logged outer departure, then replay every write. Compare the outer reads with the physical ledger, the home rank against the trip index, and the next outer trip against the predicted positions. The outer ledger includes max(|x|, y, −1−y) ≥ 27. The complete 10-billion checkpoints check ranks, home clocks and board digests even in blocks with no selected openings.

## A paired comparison at the closing home

At the next home after a two-move detachment, compare the natural board with a copy whose two sites P and Z have the digits they had immediately before P. Keep every other digit, including the write at Y. The ordered enlarged circuit must still exist on the natural board and the ordered original circuit must be back on the copy. [Eligibility](../data/eligibility45.csv) records every exclusion. These edited boards serve as controls. Their occurrence on the natural walk is unknown.

For both boards the target is any pose of the **original** circuit. There are two choices on each departure. Following the current turn costs zero. Price the other turn either at one or at the number of visits needed for its current digit to change turn. For digits 0 through 9 the latter prices are 1, 4, 3, 2, 1, 6, 5, 4, 3, 2. Each choice is independent, even on a revisit. These optimisations do not model how a sequence of visits would be delivered, so the prices cannot be read as waiting times.

The [solver](../code/barrier45.py) searches a 132 by 152 rectangle from home with four headings per cell. The first step outside goes to a sink. It checks an attaining path and distance inequalities on all outgoing edges from reachable states. The separate exit cost concerns any edge of the rectangle. A natural landing on side 153 requires a specific trajectory and cannot be inferred from the exit cost.

Only one heading outside the enlarged circuit can have a changed exit. The two headings at P and the cutting heading at Z are inside. On reachable parity the other heading at Z is the only one left. Its alternative on the actual board leads straight into the enlarged circuit. Once there, it is free to reach any original pose. A route on the restored copy that has yet to enter the original circuit still owes at least one paid move because every free predecessor of an original pose belongs to the circuit.

[Barrier45](../lean/Barrier45.lean) transports each restored route to the actual board under those conditions. At unit price the minimum cannot increase. With visit prices the increase is at most the new price at the cutting site minus one. The numerical checks confirm the graph hypotheses for each retained case. The proof is conditional on them.

## Why an increase can occur

Call the opposite heading at Z the entrance. Let a be the minimum price of reaching it, c the cost of using its alternative, and b the minimum cost to the original poses with just that alternative prohibited. The normal exit there is still available. On the actual board the price is exactly **min(a + c, b)**. A route either uses that paid edge or avoids it. Using the edge places the route on the enlarged circuit, with no further cost. [Price45](../lean/Price45.lean) proves this formula when both minima exist. The [second solver](../examples/price45.py) computes the two terms with integer queues, independently of the heap search.

This gives a diagnostic for higher costs. Both the price through the entrance and the best avoiding price must exceed the restored cost. Reducing just c to one removes any increase under the transport hypotheses. The cheaper route can still avoid that paid edge. This decomposition was developed during the run and is exploratory.

## Repeated growth and later visits

[Follow-up](../code/repeat45.py) starts at the closing home. When every pose is covered by the outer ledger, record the first later turn-changing departure at any site of the enlarged circuit. It must arrive on the opposite heading. Separately record the first actual departure from an original pose. Empty clocks are censored at the endpoint for tracked cases. A missing follow-up cannot be assigned zero wait.

A repeat here requires the very next connection to give another retained two-move enlargement of the entire same ordered circuit, up to cyclic rotation. Any intervening switch at a circuit site breaks this test. This is a restricted count. Other types of later growth are possible. The [combined analysis](../code/chains45.py) also uses four earlier trillion-move intervals, with [source hashes](../data/sources45.csv), compressed home boards and outer departures. That historical sample is excluded from the prospective score.

For linked openings, write p and q for restored and actual costs at the first closing home, s and t for the corresponding costs at the second. Both second boards contain the first targets on one free circuit, checked by repricing those original targets. The paired sum is (q − p) + (t − s). The remaining difference s − q includes other writes and the choice of restored baseline. Adding both gives t − p. This arithmetic decomposition makes no assertion about a trajectory with growth physically suppressed. Adjacent links of a longer chain can share an opening. Multiple openings can occur on one trip. Counts describe a single deterministic walk.

