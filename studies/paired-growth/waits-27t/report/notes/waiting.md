# What controls the delay?

Liam Welsh (lcww1) · 25 December 2026 · RLLLLRRRRR

## Two ways a wait can end

At the first home after a switch opens up the original pair of circuits, the two digits are still equal. Start the wait there. In local coordinates A is the upper cell and B the one below. Track two fixed poses, P immediately above A facing north, Q at B facing north. Rotate these descriptions with the placement. A downward crossing through both cells increments them equally. Either both upward passages happen, or neither happens, or just one happens and the digits separate. A visit to the pair is therefore insufficient to diagnose a split.

A *link* means a circuit on the frozen board contains home, (0, 0, N). The actual walk can connect to home and disconnect again during a trip. The board at the start of the next trip determines which passages that trip takes. The wait ends as soon as one passage alone occurs. The gap is the difference in trip ranks, so an immediate split on the very next trip has gap one.

## What is proved

* [Budget27](../lean/Budget27.lean) applies while a target remains disconnected. A site occupied by both legal incoming directions of disconnected routes cannot be reached by the walker. An exposed site uses one such direction. Starting from digit 0 it needs one departure to change turn. From digits 1 through 4 it needs 5 minus the digit, from 5 through 9 it needs 11 minus the digit. On each route site the departures so far plus those still needed give the original requirement. The first link occurs exactly when a physical departure meets one of these thresholds. This includes a link lost moments later. Apply the statement to both routes while both remain disconnected.
* [Wait27](../lean/Wait27.lean) proves the two-passage rule for all four orientations, assuming a legal pair sufficiently far above the symmetry line, equal initial digits and the recorded phase relation. In particular the label of P must initially equal the label of home. We check that hypothesis on every measured board. Each trip missing both passages changes the relative phase. A trip using both preserves it. The first split requires an **even number of intervening trips missing both**. If there were m intervening trips through both, the gap has the parity of m + 1.
* [Shortcut27](../lean/Shortcut27.lean) addresses radius, separately from time. After a turn change, a local route can rejoin further ahead than the next pose. The proof allows a sequence of forward substitutions ending at the chosen old minimum. A change inside a skipped interval needs no check. The procedure can give no answer if the first return jumps backwards or past the witness.

The Lean statements operate on reachable trips and explicit hypotheses. They do not certify that any external checkpoint was generated from a blank board. They do not predict a rate, eventual return or growth.

## Worked example

The short [Python replay](../examples/check.py) starts at move **26,250,000,003,436** with both digits 5 at (0,11) and (0,10). It verifies the following from 304 digits.

1. The first post-opening change occurs on trip 108, move 26,250,000,004,982. Arrival (1,3,N) reads zero on the sixth visit. The lower passage is momentarily linked.
2. The link is gone by home. The first home with the lower passage connected comes at the end of trip 126.
3. Trip 127 uses Q alone. At move 26,250,000,005,368 the digits are 5 and 6. There were 126 intervening trips through neither passage, as required. The entire wait took 1,932 moves.

The traffic score ranked the actual first-changing site third. The fastest estimated site was (0,4). This is a useful counterexample to interpreting the forecast as an exact choice of site.

## Prior intervals, without refitting

The [forecast](prediction.md) was selected on 25–26 trillion. The following earlier intervals were tested retrospectively. Each uses traffic from the preceding trillion. The fitted scale comes from the later development interval, so these are backtests. There were 400 eligible placements, 278 initial switches and 252 completed waits. The side was called in 240 completed waits and was correct in 228. Tied scores and merged circuits give no side call.

| Trillions | Placements | Switched | Split | Rank agreement | Correct side | Median factor error |
|---|---:|---:|---:|---:|---:|---:|
| 21–22 | 119 | 83 | 76 | 96.21% | 70/75 | 1.41 |
| 22–23 | 89 | 60 | 55 | 93.02% | 49/51 | 1.58 |
| 23–24 | 90 | 65 | 57 | 94.18% | 53/55 | 1.39 |
| 24–25 | 102 | 70 | 64 | 92.72% | 56/59 | 1.66 |

Of the 252 completed waits, nine already had a link at the reference home. Among the other 243, a highest-scoring site took the first contact 57 times and made the first change 135 times. The actual first change ranked in the top three in 205 cases, allowing tied ranks. This check was exploratory. Summed traffic adjusted for required visits narrowly beat the maximum in one of the four intervals. The data support using prior activity to rank waits. They give weaker evidence about which aggregation is best.

For these same 243 waits, the median fraction elapsed up to the first new change was 68–75% across intervals. The median fraction elapsed up to the first touch ranged from 3% to 12%. These use trip numbers, not elapsed moves. Among all 252 completed waits, 219 had no intervening visit to either digit. The variation mostly takes place on the surrounding circuits.

## Sampling and validation

At each 10-billion checkpoint except the endpoint we rewind to the most recent home. The search uses the [two original directed circuits](../lean/PairGate26.lean) and equal digits, all four rotations, no reflection. The placement centre ranges over x = −51 through 72 and y = 5 through 71 subject to parity. Each position and orientation contributes its first eligible sampled home per interval. Several placements can share a home. Each observation window runs for a billion moves from that home, including time spent getting to the first switch. Only complete trips count. Consequently exposure after the switch varies. A placement still equal at its last home gives a lower bound.

[The first scan](../code/translated.cpp) observes physical visits. [The second scan](../code/wait.cpp) starts after the switching trip and updates the two frozen circuits whenever a turn changes at a watched site. It checks passage counts, all split ranks and all completing digit boards. [A third pass](../code/ports.cpp) stops at the first changed site on the initial union. Scores use only the initial post-switch field and earlier traffic. The [registered specification](../reference/registration.txt) and [source hashes](../reference/registered.sha256) record the development cutoff. The local record is not an external timestamp.

For every comparison, order is credited only where the shorter wait ended and the other was observed beyond that gap. Equal predictions earn half credit. Median factor error is the larger of forecast/observed and observed/forecast, aggregated over completed waits with finite estimates. Performance on one deterministic walk does not establish independent event probabilities.
