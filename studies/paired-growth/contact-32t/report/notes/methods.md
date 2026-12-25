# Can the connection still change?

Liam Welsh (lcww1) · RLLLLRRRRR · 25 December 2026

A clock is the number of physical moves completed before a read. Coordinates increase east and north. Headings 0, 1, 2 and 3 mean N, E, S and W. At a read the old digit selects the turn, then the digit advances modulo ten and the ant moves one cell. Digits 1–4 turn left. Only writes from 0 and 4 change what turn a later reader would take. Home means the pose H = (0,0,N). A trip ends at the first return to H.

Pause writing at one instant. Each pose points to its successor under the current turns. A link means the query pose belongs to the resulting **frozen** circuit through H. A real arrival requires the physical walker to reach the pose. The connection can disappear before that happens.

## Two forecasts with different inputs

1. **Which cell will open the way?** Use an earlier home board. O is the first home after a placement opens. S is an observed separation of the tracked headings. C is the first ordered change of circuits at home while the two digits still agree before a solo trip. Score visits and switches only where those outcomes were observed. Restrict eligible boards to distinct detached circuits. Compare the exact cell selected by the existing whole-path score with the choice after additional route exclusions. The historical traffic weights, eligibility and ordering were fixed before the run.
2. **What happens during the opening trip?** Supply the board at the home starting that trip and the tracked headings. The method does not know how long to wait for that trip. The opening cell, its clock, the remainder of the physical walk, the closing board and the answer are withheld from [the calculation](../code/links32.py). The segment is selected for containing the event. A successful reconstruction does not establish the ability to select the trip in advance.

The placement search uses one billion moves from selected homes and four rotations. Main checkpoints are ten billion moves apart. Primary excludes keys (x,y,rotation) used from 21 to 31 trillion. Inclusive main includes primary. Additional keys from the denser search omit historical and current main keys. Keep the primary C group following a separation distinct from controls already apart at O. The pooled counts below and in the reader combine inclusive main and additional cases once, with overlapping windows and stages. This is one trajectory. Longer follow-up of unfinished waits is separate. See the [protocol](../input/protocol.md).

The [original comparison](../reference/locked.sha256) and protocol were fixed at the start. The [conditional implementation](../reference/survival.sha256) was recorded with 31.10 trillion visible. The [supplementary test](decision.md) was recorded with 31.14 trillion visible and starts at placement clocks of 31.20 trillion. The last-change and single-board arguments were developed during the run. They are mathematical results and retrospective checks. The 30–31 trillion example set was used for development.

## From one starting board to every switch

A frozen return from H gives the itinerary. For each cell, count departures in order. Compare with its initial number of reads to the next turn change, including the switching read. If any ordinal is too high, abstain. Equality selects an exchange. Only two incoming headings at each cell are legal under the parity invariant. A turn change swaps their outgoing arcs. Retain the two sources of each exchange together with H and the queries. Store the length of each omitted run with its outgoing arc. This preserves both membership and circuit size. Compare the complete event sequence, including the first join and each subsequent exchange, against a [separate writing implementation](../code/survival32.py).

Call the heading opposite the physical arrival at the opening cell the **partner**. The **target** is the tracked heading on the circuit that just joined. They can separate at different times. The offset of the opening read is zero. Each later offset labels a read, with membership evaluated immediately after its write. Remaining moves are counted after that write. A blank loss or reconnection means none occurred by the closing home.

The [outer-circuit check](../code/outer32.py) uses the recorded first switches after each refresh of the outer watch. Its query is the first starting seed in the selected pre-opening circuit, or the smallest pose on that circuit if no original seed remains. This is a conditional test on physically encountered circuits. It is kept outside the placement scores. The selection uses the opening record and does not forecast which guard opens first.

## Why the next change is local

Fix a query t different from home that will be absent from the rest of the physical trip. After a write, mark one of two sets of departure poses.

* While connected, mark the simple frozen route from H up to but excluding t.
* While disconnected, mark the whole frozen circuit containing t.

The remaining physical route leads to H without passing t. Its departing poses cannot lie on the marked route. Otherwise following the same frozen arrows from their first shared pose would have to reach each of H and t first. The two routes may share a **cell** at opposite headings.

Until a turn change touches a marked cell, the marked arrows remain fixed. On the first touch the other heading is redirected along the physical return to H, which avoids t. In the connected case this closes the home circuit before t. In the disconnected case it takes the circuit through t to H. In either case membership flips. Repeat with a fresh marked route. [Last32.lastChange](../lean/Last32.lean) proves that no further flip, no remaining switch on the marked route, and immunity to every cyclic reassignment supported on the remaining affected poses are equivalent under its hypotheses. A temporary loss and subsequent reconnection count as two flips even if the final answer agrees with the initial answer.

**One photograph suffices for the next flip.** The return has no duplicate poses. A shared cell has only one legal heading available to the physical return, since the other lies on the marked route. So it can be read at most once on that return. Its digit at that read is already visible. Trace the frozen remainder to home and take the first shared cell showing 0 or 4. If there is none, the present status is final for this trip. [Read32.firstChange](../lean/Read32.lean) formalises the prefix test with explicit simplicity, disjointness and first-passage assumptions. [The executable check](../code/snapshot32.py) verifies those conditions on each supplied snapshot. It is run at openings and subsequent membership changes. Ring size alone does not certify a lasting loss.

## When the frozen connection gives a physical arrival

At an opening or reconnection with no further flip, the home-to-target arc survives unchanged. The physical return needs R more departures after the opening write. Suppose the protected arc has length L. Starting from the pre-read clock of the switch, the target will be read at offset **1 + R + L**. Its digit is the current digit plus prior departures at that same cell on both legs, modulo ten. The [arrival proof](../lean/Arrival32.lean) uses a physical return and a route with no internal home visit. Each cell on the arc must be untouched by the return or keep its turn. Following the preserved frozen path is justified by the earlier physical-trip invariant.

The [calculation](../code/arrival32.py) checks the turn conditions from one snapshot, then compares against a fresh writing replay of the next trip. [All arrival calls](../data/arrivals32.csv) include the opening clock, the offset of the decisive connection and the predicted read. Arrivals are conditional on a known connection and the specified hypotheses. The examples include the consecutive trips that opened the way to (44,2,S) and then twice to (44,0,S).

## Independent checks and limits

* [Cycles32](../lean/Cycles32.lean) proves cyclicity at reachable boards via a finite invariant cover and injectivity. Illegal headings are fixed for bookkeeping. No periodic boundary is imposed. [Physical32](../lean/Physical32.lean) connects writes on a completing trip to the graph argument in [Stable32](../lean/Stable32.lean).
* [Colour32](../lean/Colour32.lean) proves a separate sufficient test. Remove the incoming arcs to H and t, forget directions and join the sources of each possible future exchange. Distinct components certify that the result is fixed. [The implementation](../code/decision32.py) checks an explicit counterexample subset one read earlier for each non-immediate decision. It also tries allowing an exchange at every remaining read. Suppressing or adding exchanges is a mathematical robustness test, not a second physical experiment.
* [The jump calculation](../code/last32.py) processes intervening exchanges in batches and tests membership only at predicted flips. Skipped inspections count membership tests, not skipped physical moves or a timing benchmark. The [tables](../data/last-change.csv) compare every change with full replay.
* [The separate vector stepper](../code/independent.cpp) starts at each saved ten-billion-move boundary and checks the next pose, the exact cell ledgers and the selected boards within each block. The chain of comparisons starts from the verified 31-trillion checkpoint. This work does not re-run the first 31 trillion moves.
* The Lean results are conditional mathematical statements. The kernel does not execute the C++ run or certify the CSV files. No theorem asserts a future return time, a bound on reaching side 153, or indefinite growth.

Tim McNamara’s [census](https://github.com/timClicks/turmite-autoresearch) motivated this study. See also [the preceding interval](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/links-31t/).
