# Reproducing the LLRR extension

[Results](README.md) · [Primary plan](plan.md) · [Additional test](return-plan.md)

## Inputs

Use the [Atlas decisions tree](https://github.com/lcww1/turmite-field-atlas/tree/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions) as DECISIONS and [turmite-lean at 586cc16](https://github.com/lcww1/turmite-lean/tree/586cc168eaf5ebb3cb043267c010e3a5082232a6) as LEAN. Set SRC to this gaps folder. Use absolute paths. Run from a fresh scratch directory with assertions enabled. On the research Mac mini, use an external workspace and the research launcher. The physical replay needs approximately 5 GiB of fresh workspace and substantial CPU time.

The initial [state](data/open.bin.gz) is the discovery boundary immediately before the gap straddling 250 billion moves. It comes from [central_splits.cpp](https://github.com/lcww1/turmite-lean/blob/586cc168eaf5ebb3cb043267c010e3a5082232a6/scripts/central_splits.cpp). To reconstruct the anchor from earlier evidence, use the splitter commands in [central_replay.sh](https://github.com/lcww1/turmite-lean/blob/586cc168eaf5ebb3cb043267c010e3a5082232a6/scripts/central_replay.sh), through the creation of splits/open.bin. For the present review that file was read from the archived run. Its uncompressed SHA-256 is pinned by [score.py](source/score.py).

The state header contains the literal rule, physical clock, number of already departed sites, head x and y, heading index N/E/S/W from zero, cumulative north-facing returns to the origin and grid width 8192. Each following byte is a cell, x fastest, both axes from −4096 through 4095 with north increasing y. Border bytes are 128. Interior zero is virgin. Otherwise phase c is recorded as 4+c, including phase zero on a previously departed cell. Reaching the border aborts the walker. Both the opening and final state have a virgin head. To continue, open the [final state](data/final.bin.gz) with the same decoder. Its first new departure will increase the area by one.

## Immediate checks

These commands use Python 3.11 or later. They recompute the tables and the statistics from the published prior rows and the measured extension.

~~~sh
(cd "$SRC" && shasum -a 256 -c plan.sha256 && shasum -a 256 -c return-plan.sha256)
mkdir tables
python3 -B "$SRC/source/score.py" "$DECISIONS" "$SRC/data" tables > scores.log
cmp "$SRC/checks/score.log" scores.log
for f in bands.csv parts.csv exceptions.csv
do
    cmp "$SRC/data/$f" "tables/$f"
done
~~~

A row of [long.csv](data/long.csv) has the same fields as the previous Atlas raw table. For area m, clock a is immediately after the m-th discovery departure. Clock b is the next virgin arrival. The gap consists of departures at clocks a through b−1, so n=b−a. Record the row only if n>m. The field load is the historical quantity X+V+Y. The scored H uses X+(V+|row_net|)/2+Y. The scorer checks both the signed-distance identity and the duration upper bound on every long row. The columns ending in _ratio divide max w² by N, P by N^(3/2), fee by N² or R by N^(3/2). Partial-band rows use the same denominators anchored at the parent N, with no claim that these segments are themselves doubling bands. All pass flags use exact integers.

## Physical replay

Run the supplied [driver](source/replay.sh) in a new directory, allowing the finite computations to finish.

~~~sh
bash "$SRC/source/replay.sh" "$DECISIONS" "$LEAN"
~~~

[scan.cpp](source/scan.cpp) alternates horizontal and vertical departures using checkerboard parity. It reads and writes every physical departure, accumulates net east-minus-west counts on columns and net north-minus-south counts on rows, and maintains an independent return count. Each long gap pays only its final outward excesses. A validation clock inside a gap does not reset any counter.

The data were collected in five pieces. The driver checks them serially for convenience. Production runs overlapped after each required anchor had been saved.

| Segment | First gap | Last gap |
|---|---:|---:|
| A | 9,780,368 | 10,346,308 |
| B | 10,346,309 | 10,877,627 |
| C | 10,877,628 | 14,500,000 |
| D | 14,500,001 | 16,000,000 |
| E | 16,000,001 | 16,777,215 |

A used the opening state, B an archived checkpoint at the end of A, C a local checkpoint at the end of B. [The join check](checks/overlap.log) verifies exact states at both boundaries, plus clocks 250, 300 and 350 billion. The 300-billion state agrees with the [central-reuse census](https://github.com/lcww1/turmite-lean/blob/586cc168eaf5ebb3cb043267c010e3a5082232a6/docs/llrr_lap_range_evidence/central_summary.txt). The 350-billion comparison used a local state from the separate concurrent aggregate-heights study. For the interval from the previous cutoff to 300 billion, [overlap.py](source/overlap.py) checks all 1,097,260 consecutive opening and closing clocks, verifies long-row inclusion and matches 11,753 [positive rows](data/overlap.csv) on area, clocks and returns.

D and E could begin early using reflected-lap checkpoints. From the physical state at m=11,500,000, [fold.cpp](source/fold.cpp) first runs literally to the next north-facing origin return and checks equality of the two half-boards reflected about y=−1/2. It visits the upper half of each full lap through the first southbound departure crossing that line. The [mirror theorem](https://github.com/lcww1/turmite-lean/blob/586cc168eaf5ebb3cb043267c010e3a5082232a6/TurmiteLean/Parity/OriginMirror.lean) pairs each such departure with its reflected site in reverse order. Hence each half contributes equally to duration and new area, and mirrored sites receive the same increment counts. Near each requested area, the splitter reconstructs the lower half and advances literally to the requested virgin arrival. The full physical scanner then validates each checkpoint by matching the SHA-256 of the complete state reached from the preceding segment. See [all anchor hashes](data/anchors.csv). Only C rows through 14,500,000 enter the study, even when that worker continues further as a redundant check.

## Lean checks

Use Lean 4.34.1 and matching leanchecker with a compiled compatible turmite-lean checkout. The numerical replay and the formal argument have separate inputs.

~~~sh
bash "$SRC/proof/check.sh" "$DECISIONS" "$LEAN" "$PWD/proof"
bash "$SRC/returns/check.sh" "$PWD/proof" "$LEAN" "$PWD/returns"
bash "$SRC/returns/census.sh" "$PWD/census"
~~~

The first two build the conditional clock bounds and check their kernels. The third regenerates the arithmetic census from the extracted totals, byte-compares the generated source, and checks its theorem. All three leave the simulation-to-input extraction outside Lean.
