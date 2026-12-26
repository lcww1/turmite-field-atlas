# Which switches keep home connected?

Liam Welsh (lcww1) · RLLLLRRRRR · 42 trillion physical moves · 26 December 2026

**On a closed pair of circuits, first count the upper switches outside the middle pair. The numbers reading 0 and 4 must agree. Then the order of their endpoints on the original home path decides whether an exchange can take place at home.** The protected arc from the [41-trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/arc-41t/) still decides whether the two lengths trade places. The new test answers the question that comes first.

[Study page](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/order-42t/) · [Order proof](report/notes/order.md) · [Two-colour test](report/notes/colours.md) · [Physical return](report/notes/opening.md) · [Short replays](report/examples/README42.md)

## The two-circuit result

A turn change exchanges two outgoing edges. Its endpoints are the two opposite incoming headings at a site. Take a home trip whose middle two switches have both opposite headings on a single other circuit. Require every other switch to stay within these two circuits. In the calculation, hold the middle pair back. We call the arrangement ready if there are exactly two circuits left and the original middle exit still belongs to home, with its opposite on the other circuit.

The [test](report/notes/colours.md) needs only the old upper home path and its switches once membership has been checked. Count the switches matching the turn at the upper middle pose and those making the other turn. In the balanced case, write one row per match and one column per opposite turn. Mark an entry if exactly one of the row's endpoints lies strictly between the column's two endpoints. The pair is ready exactly when this square matrix has full rank modulo two.

Two of the [five controls](report/data/controls42.csv) each have original lengths 20 and 108, a three-edge protected arc and six switches. Both pass the count test. The link at position 7 falls outside positions 2 and 6 in the first. Home loses its middle exit. In the second the link at 4 lies between 3 and 7. The pair is ready, but the final lengths are 124 and 4 because the arc is too short. A third case trades 12 and 28 exactly.

## How often did it work?

The [ten samples](report/data/totals42.csv) comprised 7,325,209,014 complete trips over 99,999,999,944 moves between home cuts. Blocks 0, 10, …, 90 each span ten billion physical checkpoint moves. The home cuts shift the ends slightly. These systematic samples cover about one tenth of the extension. They do not establish frequencies for the entire trillion.

| Selection or outcome | Trips |
|---|---:|
| Both middle switches and at least one more pair | 478,462,696 |
| Opposite middle headings on one other circuit | 243,890,650 |
| All switches within the two circuits | 124,412,062 |
| Equal upper counts of 0 and 4 outside the middle pair | 2,635,868 |
| Ready after the order test | 2,455,886 |
| Ready and both lengths preserved | 252,982 |

The count test ruled out 121,776,194 of the eligible trips (97.88%). A further 179,982 had balanced counts but failed the order test. Counting intermediate circuits alone would also fail. Of the 109,278,137 cases with exactly two left, 106,822,251 had lost the middle exit from home.

| Six switches, by upper pairs | Eligible | Exit lost | Exit kept with extra loops | Ready |
|---|---:|---:|---:|---:|
| Two internal | 742,534 | 0 | 715,743 | 26,791 |
| One internal, one link | 2,583,961 | 195,487 | 0 | 2,388,474 |
| Two links | 3,417,504 | 3,417,504 | 0 | 0 |

The [original full-board test](report/code/placement42.cpp) predicted every intermediate component count and the three pairwise connections, then checked them by explicit traversal. The [upper calculation](report/code/upper42.cpp) reproduced the grouped outcomes and first clocks. The [two-colour refinement](report/code/colour42.hpp) agreed with the upper test for every eligible trip. We found no exceptions. See [balance](report/data/balance42.csv), [rank](report/data/colour42.csv), [lengths](report/data/placement42.csv) and [component counts](report/data/classes42.csv). The largest sample case had 50 switches.

## One move of contact and a later return

The first switch on the [206 registered approaches](report/reference/next-bounds.csv) was at (41,0,E), the unique lowest bound. The expected reads 9 then 0 arrived. The bound of 38 trips was much smaller than the actual 10,942,193,618. Across [nine recorded openings](report/data/guard-openings.csv) after successive updates of the guard circuits, just one retained the connection at the next home cut, at (37,2,E).

- At 41,149,376,640,789 a circuit of 28 joined a home circuit of 400. The next move detached a four-pose circuit containing (41,0,W). This trip touched 26 circuits. It is outside the two-circuit theorem.
- Exactly 13 reflected pairs would have to be restored in the frozen final map for the east-facing pose to stay with home. They cannot free the west-facing pose. [Lean](report/lean/Rejoin42.lean) verifies the minimum on the compressed graph.
- At 41,443,403,397,416 the four-pose loop opened at (42,0,S). The connection came and went. A later 12-move trip near the origin brought a 332-pose circuit to home. Either of its column-2 switches sufficed in the [16 frozen combinations](report/data/return42.csv). The physical visit to (41,0,W) followed at 41,443,602,555,629, exactly 181 moves after the first of those two switches.

[The complete account](report/notes/opening.md) separates the physical clocks, the intervening connections and the fixed-board comparisons. Three digit boards were independently recovered by undoing physical moves from subsequent ledgers.

## Physical walk and next checks

The Ryzen went from 41 to 42 trillion physical moves, ending at (2, 0, 2) in N,E,S,W = 0,1,2,3 notation. It completed 73,252,453,975 trips from home at 40,999,999,999,988 to home at 41,999,999,999,992. The walk stayed at side 152, with 20,064 visited sites and unchanged bounds. The [vector replay](report/data/vector-blocks.txt) checked all 100 blocks including their cell ledgers and 540 selected fields.

No reverse-path or perimeter site was written. There were 16 departures at 8 of the [352 gates](report/data/gates42.csv). On two of those departures the incoming heading matched the registered heading and the turn was left. The [two exits](report/data/crossing42.csv) at (45,0,E) and (45,−1,S) occurred five moves apart, at 41,443,403,397,425 and 41,443,403,397,430. The first reached (46,1,E) after two moves. The second reached (46,−1,E) after one. Both led back inwards. The prescribed 152-move approach followed by the predicted 570 moves passed on all [101 checkpoint copies](report/data/conditional.csv). The natural transition from 153 to 154 remains untested.

The [eastward visits](report/data/strip42.csv) reached column 46 on rows 1 and 3. Neither the row-6 entry nor the proposed pair at (46,11,E) occurred. At the last board the shortest [conditional drives](report/forecasts/drive42.txt) from column 45, among all even entry rows 0 through 18, require three further arrivals. Three at row 4 reach (48,7,E). Three at row 10 reach (48,9,E). Four at row 6 still reach (48,9,E). These tests assume the strip is undisturbed between imposed entries. They supply no arrival date.

The final register has [7 circuits](report/data/next-loops.csv) and [198 approaches](report/data/next-bounds.csv). The lowest bound is 30 completed trips, tied between (43,1,S) and (44,1,W). Both require 8, 9, 0. The next candidate at (48,9,E) has bound 33 and requires 9, 0. These bounds give no estimate of the waiting time.

Both reduced runs matched the physical comparisons. All 973 monitored departures matched the site forecast. The [primary transcript](report/data/timing42.csv) had 131 of 131 records ahead of the later sample and the [site transcript](report/data/readtiming42.csv) had 357 of 357. The [pre-launch record](report/forecasts/prestart.txt) covers 7 primary and 24 site records. The read predictions and subsequent explanations have different timing.

## Downloads

[Short replays](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-order-42t-20261226/order-42T.zip) · [All examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-order-42t-20261226/history-examples.zip) · [Full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-order-42t-20261226/ryzen-forty-two-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

The repository includes the short replays, Lean proofs, code and selected evidence. The full archive also supplies the physical ledgers, restart files and complete verification inputs.

## Checking the full archive

From the directory containing report use Python 3.10 or later, a C++20 compiler and shasum. Use a separate work directory for fresh verification.

```sh
sh report/verify.sh
sh report/verify.sh --lean
```

The default checks manifests, short physical replays, the opening board from a reverse replay, the switch graph, study tables, approach tests and restart state. The second command also builds and kernel-checks 115 Lean modules with Lean 4.35.0. The notes distinguish formal results from geometric reasoning and empirical checks.

- --placement reproduces the ten full and upper samples. --colour repeats the upper calculation with the colour checks. Each takes substantial CPU time.
- --rewind independently reconstructs the two later boards by reversing 6,596,603,128 physical moves.
- --forecast regenerates the reduced forecasts. --ledger checks selected physical histories. --vector replays the full trillion by blocks.
- --wide repeats the previous wide conditional search. --waits and --search cover ancillary tests.

The [protocol](report/input/protocol.md) preceded the extension. The [parity refinement](report/forecasts/parity42.txt) followed a pilot. The smaller two-colour matrix, the 13-pair result and the analysis of the return are follow-ups. Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch) that motivated this work.

### Worker count during the run

The [live scheduler](report/code/dense_live42.py) used four workers to queue independent intermediate blocks. The [registered scheduler](report/code/dense.py) used three. This was the only source difference and caused a checksum mismatch during packaging. Both versions are included. The original locked manifest is unchanged. Running the registered scheduler against the existing content-addressed blocks selected the same 100 files. All 100 block hashes and all 100 index hashes matched and the repeated selection log was byte-identical. The separate vector replay ran on the physical ledgers.

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/order-42t/) · [Attribution and reuse](../../../REUSE.md)
