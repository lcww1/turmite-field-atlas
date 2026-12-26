# Why a route to column 48 lasted two moves

Liam Welsh (lcww1) · RLLLLRRRRR · 43 to 44 trillion physical moves · 26 December 2026

At 43,168,028,516,851 the eastbound ant read 0 at (46,3) and turned south. It left a 1 behind. A fresh arrival would turn north, onto a route to (48,7,E). Two moves later, the ant read 4 at (45,2,W) and cut the connection. The original 28 poses detached together with four more. The ant never reached the destination during this trillion moves.

[Study page](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/loop-growth-44t/) · [Mechanism and proof](report/notes/lifetime.md) · [Short examples](report/examples/README44.md) · [Previous study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/reconnection-43t/)

## What changed

The first turn change on the original guard was (40,1,E) after 9,526,668,005 complete trips. The original eastern list was conditional on no earlier change elsewhere in that family. The route instead opened through (43,0,E), which brought a twelve-pose circuit into the next trip. That trip reached (46,3,E). The two-write forecast for column 48 was recorded with the physical checkpoint still at 43,100,000,000,000. The local receipt of the opening followed 208.479 seconds after the call.

The [sixteen interventions](report/data/fourSwitches44.csv) separate the two possible approaches. The upper turn at column 43 and at least one of the two turns at column 40 suffice on this board. Using just the lower turn at 40 adds 20 moves. These are frozen-board tests.

## How many poses survive to home?

We checked 50,050 trips reaching the outer band and 1,113,216 physical departures there. In the upper half, 1,524 writes at radius 35 or greater changed a turn. Of these, 782 joined a detached circuit. Every first-loss prediction across 8,764 pose occurrences matched a direct replay. 478 stayed connected throughout and 186 more regained contact by home.

| Outcome | First half | Second half | Total |
|---|---:|---:|---:|
| Inserted loops | 359 | 423 | 782 |
| All poses stayed connected | 22 | 21 | 43 |
| Only a prefix stayed connected | 9 | 3 | 12 |
| No pose stayed connected throughout | 328 | 399 | 727 |
| Openings with at least one regained pose | 7 | 10 | 17 |
| Two-move losses | 49 | 55 | 104 |
| Two-move losses adding four poses | 29 | 36 | 65 |

A loop can regain poses in any of the first three survival categories. The unit is a single insertion. Trips can contribute multiple insertions. The outer band consists of departures with max(|x|, y, −1−y) ≥ 27. The upper sample requires y ≥ 0 and max(|x|, y) ≥ 35. The trip after every selected insertion was replayed and its outer departures checked against the separate physical log.

The original [protocol](report/input/protocol.md) covered five poses. The [four-cell test](report/forecasts/second-half.md) was developed during the first half and fixed while all forecasts and the physical ledger were still below 43.50 trillion. In the second half the test flagged 36 openings correctly. There were 0 false positives and 0 missed instances of this exact outcome. 19 other two-move losses had a different outcome. The local conditions are evaluated on reconstructed boards just before each opening. The second half tests the rule on later events in one deterministic walk. This does not establish statistical independence or necessity on all possible boards.

[Scope](report/data/scope44.csv) · [First losses](report/data/span44.csv) · [Local test](report/data/corners44.csv) · [Half-by-half scores](report/data/halves44.csv) · [Five target poses](report/data/passage44.csv) · [Bridge switches](report/data/bridge44.csv)

The four-cell test accounts for 65 of the 104 complete two-move losses. A [follow-up calculation](report/notes/lifetime.md) also explains the other 39. The detached loop gains the distance from the opposite cutting pose to the opening, plus two, plus the length of any circuit joined by the intervening write. It matched the [ordered loops and sizes](report/data/lengths44.csv) in all 104 cases. This last comparison was retrospective.

## The next opening

At 44 trillion the loop through (48,7,E) still has 32 poses. (46,6,S) still needs 9 then 0. It has the lowest bound among the eight [remaining candidates](report/data/eastNext44.csv) to open that loop first, 31 completed trips. This is a lower bound under the guard assumptions. Recompute after any earlier switch elsewhere in that family. The apparent diagonal continuation at (47,2,E) cannot open this loop directly because its opposite heading lies on a different circuit.

## Side growth

The Ryzen reached 44 trillion physical moves at (0,0,N) on side 152. The walk has yet to reach side 153. All six monitored gate departures came on the same trip and none went outward. No reverse-path site was used. All 101 checkpoint copies passed the 570-move test from an imposed side-153 arrival to side 154. The natural interval remains untested. The last checkpoint had 73,252,362,094 complete trips since 43 trillion. [Checkpoints](report/data/checks.csv) · [Conditional tests](report/data/conditional.csv) · [Guard openings](report/data/guard-openings.csv)

## Downloads

[Two examples and Lean proofs](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-loop-growth-44t-20261226/two-move-openings-44T.zip) · [All examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-loop-growth-44t-20261226/history-examples.zip) · [Full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-loop-growth-44t-20261226/ryzen-forty-four-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

The short pack contains both standalone Python replays and all 40 Lean modules needed to check the five new proofs. Use the full archive for the complete ledger, restart and verification inputs.

## Timing and verification of the full archive

The three streams share reduction code and assumptions. Before dispatch we saved one primary record, eight site records and one five-pose record. Subsequent samples of the physical checkpoint and latest link still lagged 91 of 102 [primary calls](report/data/timing44.csv), 339 of 358 [site calls](report/data/readtiming44.csv) and 89 of 101 [five-pose calls](report/data/connectionTiming44.csv). The latter score also requires a later receipt. Only the calls ahead of the sampled physical stream count as predictions here. The rest are retrospective comparisons. They do not time individual Ryzen instructions.

The frozen site verifier retained an old expected cardinality of 871. The input mask and the generator both specify 867 distinct sites at this cut. [The corrected verifier](report/code/reconcile44.py) checks that exact set. The original [verifier](report/code/memory44.py), [pre-run hashes](report/reference/advance44.sha256), forecasts and physical walk are unchanged.

From the directory containing report, use Python 3.10 or later, a C++20 compiler and shasum. The optional Lean check uses Lean 4.35.0. The reverse option independently recovers the two new example boards from later physical checkpoints.

```sh
sh report/verify.sh
sh report/verify.sh --reverse
sh report/verify.sh --lean
```

The forecast, ledger and vector options run longer computations. See [verification commands](report/verify.sh). The formal proofs concern the stated hypotheses and finite graph. The physical simulation, conversion of digits to graphs and enumeration of observed cases are checked separately.

Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch) that motivated this work.

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/loop-growth-44t/) · [Attribution and reuse](../../../REUSE.md)
