# Reproducing the LLRR study

Use a fresh working copy of this folder. The hardware launch instructions for the Turmite mini apply to the outer command. The individual commands below are portable. On the mini, keep the checkout, scratch and outputs on the external research volume, reserve space for the workspace and archive and close only the finished outputs after all writers exit. Keep the original evidence unchanged.

## Required prior inputs

The shell and phase runs use the two compressed states and earlier extracts from [data/short-sweep/advance/joint](https://github.com/lcww1/turmite-field-atlas/tree/4cd95bac23cceff39930fbfdaf13c739da95187b/data/short-sweep/advance/joint) in `lcww1/turmite-field-atlas` at `4cd95bac23cceff39930fbfdaf13c739da95187b`. Set `joint` to that absolute directory. Keep assertions enabled. Python 3.11+ with standard library, Clang C++17, Bash, shasum and gzip suffice for the numerical checks. Reproduction of all physical steps is a long computation.

## Count checks

~~~sh
set -euo pipefail
shasum -a 256 -c SHA256SUMS
shasum -a 256 -c plan.sha256
shasum -a 256 -c terminal.sha256
mkdir -p work
python3 -B source/summary.py "$joint" work >work/outcomes.txt
cmp work/outcomes.txt checks/outcomes.txt
for f in failures.csv radial.csv worst.csv exceptions.csv milestones.csv costs.csv bands.csv
do
  cmp "work/$f" "data/$f"
done
~~~

`source/summary.py` scans every row in the original two compressed tables `earlier.csv.gz` and `shells.csv.gz` and the new `fresh.csv.gz`. The [cumulative argument](Terminal.md#from-individual-gaps-to-a-quadratic-clock) is an exploratory consequence of the terminal proof, developed while the replay ran. The [original plan](protocol.md) covers the main tests and the subsequent [terminal comparison](terminal-plan.md) covers individual long gaps and the weighted test. A timestamp records local sequencing only.

The older table ends before the gap straddling 180 billion moves. Each successive area increases by one. The next opening clock is the previous closing clock plus one. In the detailed scan, the first nine fields for each long gap must equal that gap's independently recorded tuple. The script checks every retained integer distance and gate identity. The threshold counts in `profiles.csv.gz` cover the new radial-assignment exceptions and any square failures. Only occupied radii are listed. For each landing radius r compare 64 times the number of requests at radius at least r with the light sites at radius at least r−d, for allowed retreat d. Sorting supplies from farthest to nearest proves the threshold tests sufficient, as explained in the [prior argument](https://github.com/lcww1/turmite-field-atlas/blob/4cd95bac23cceff39930fbfdaf13c739da95187b/data/short-sweep/advance/joint/PARENTS.md).

## Physical replays

~~~sh
bash source/replay.sh "$joint"
~~~

The script reruns the programs sequentially. They can run concurrently with separate output names. The external acquisition ran `shells` and `audit` concurrently, then `raw` once `shells` finished. Core methods follow.

* [shells.cpp](source/shells.cpp) starts before the discovery departure at 179,162,615,624. It adapts the previous [shell scorer](source/original.cpp) to a later cutoff, final state export, additional joins and radial profiles. It recognises aligned pairs from successive turns and matching exits. Counters move a clipping interval around a cumulative signed score. Columns are contiguous in memory.
* [audit.cpp](source/audit.cpp) begins at 129,999,622,123. It reads actual phases to identify open and closing reads. It counts a pair only when its first read lies in the gap. Each line is clipped directly after its population is known. The site count is independent of the colour, rows increase northward, and x varies fastest. On odd laps it checks the reversed order of reflected contacts, their positions and paired offsets within each lap. It checks virgin flags, non-gate starts, the return parity and exact charge identities, and reports all gaps plus a separate detailed table for n > m.
* [raw.cpp](source/raw.cpp) begins at clock zero with all cells virgin and the head at (0,0) facing north. It counts east and west exits by column and north and south exits by row, without reference to paired scores or clipping. Rows increase southward in memory. All three programs distinguish an undiscovered site from a site returned to colour zero.

The former two start from archived states derived independently from blank. The raw calculation checks those ancestors again. [validate.py](source/validate.py) checks full-state snapshots and all overlapping gap tuples byte by byte, then creates the fresh tables from the checked rows. Point-in-time labels 180, 200, 220 and 240 refer to the next discovery boundary at or after that many billions of moves. Exact clocks are in [the receipts](checks/validate.txt). The final 250-billion state is taken at the literal cutoff. Its first line lists word, completed moves, number of previously departed sites, x, y, heading (north 0, clockwise), completed north-facing origin returns and field width. The byte payload is row-major from y = −4096 to 4095, x increasing. The outer border is 128. Other values are zero for virgin cells and four plus the old colour for previously departed sites. An attempted visit to the guarded edge fails the run. These are discovery records by **first departure**. If the head has just arrived on a virgin cell, the displayed departure count excludes that cell until the walker leaves it.

## Lean proofs

Use a clean `lcww1/turmite-lean` checkout at [23949e6](https://github.com/lcww1/turmite-lean/tree/23949e62679c38ddfd8125df6734f2d72def29d6) with the pinned Lean 4.34.1 toolchain. Set `project` to the absolute checkout and `proof` to the absolute `lean/` directory in this study. Keep the result separate from the other proof campaigns. One combined witness elaboration used about 6.7 GB peak resident memory on the mini. Do not infer a clean timing benchmark from shared-machine runs.

~~~sh
(
  cd "$project"
  lake build TurmiteLean.Parity.OverflowGrowth
)
mkdir -p work
cp "$proof"/*.lean work/
export LEAN_PATH="$PWD/work:$project/.lake/build/lib/lean"
export LEAN_NUM_THREADS=1
cd work
lean -j1 -o TerminalLoad.olean TerminalLoad.lean
lean -j1 -o GapClock.olean GapClock.lean
lean -j1 -o BandClock.olean BandClock.lean
leanchecker --verbose TerminalLoad GapClock BandClock
lean -j1 -s 65536 -o Witness.olean Witness.lean
lean -j1 Audit.lean
~~~

The formal results in [TerminalLoad.lean](lean/TerminalLoad.lean), [GapClock.lean](lean/GapClock.lean) and [BandClock.lean](lean/BandClock.lean) use the proof library for the LLRR walk directly. [Witness.lean](lean/Witness.lean) uses a finite evaluator adapted from `TurmiteLean/Parity/PairedDepartureExample.lean` in the same checkout and proves the small cases by `decide +kernel`. [Audit.lean](lean/Audit.lean) lists their axioms. These are formal claims about the physical definitions. The long-run numerical census and the extraction of its measurements remain external.

## Optional Golly check of the early witnesses

The [bridge check](source/golly.py) requires the validated Turmite Golly bridge with the pinned CPUBridge, the existing LLRR RuleLoader file and the native Golly 5.0 runner. Place its root in `bridge` and direct the script to a new directory. The Golly and CPU engines each reconstruct the visited set from their own measured head positions at **every** physical clock from 0 through 1,739 inclusive. The comparison uses no population proxy. These short histories cover the 64- and 94-cell witnesses only.

~~~sh
python3 -B source/golly.py "$bridge" work/golly >work/golly.log
cmp work/golly/history.csv data/history.csv
~~~

## Figure

With Matplotlib and NumPy installed, use `python3 -B source/plot.py data work/charges.png`. The measurements and all comparisons are independent of the image renderer.

## Lean arithmetic on imported rows

From the study root run the following in a fresh copy using the same Lean version. The code uses small groups to limit memory. On macOS each group waits for the system's normal memory-pressure level before compiling.

~~~sh
python3 -B source/finite.py work/check-counts >work/counts.log
python3 -B source/fees.py work/check-fees >work/fees.log
cmp work/counts.log checks/counts.log
cmp work/fees.log checks/fees.log
~~~

[CheckCounts](lean/CheckCounts.lean) checks all 2,673 provided long-gap rows in the 130–250-billion audit. [CheckCharge](lean/CheckCharge.lean) checks the extracted long-gap records used for the cumulative comparison from blank. Each charged block begins with the preceding closing area and running charge. The generator passes these boundary values along and a failed computation cannot recover a successful result. The extractor, the continuity of the generated block inputs, the clocks recorded in the tables and the completeness of the long-row subsets are external to the Lean kernel. The [receipts for the budget](checks/counts.log) and [receipts for the cumulative test](checks/fees.log) identify the generated source modules by digest. The original arithmetic checks for the running totals consumed complete output lines as the walk progressed. A final byte comparison required the same complete file used above.

For the theoretical implications the `TerminalLoad` and `GapClock` modules were compiled against the existing Lean library, and those two and the additional BandClock module were replayed with `leanchecker`. The small physical witnesses were checked by kernel reduction at compilation. See [kernel receipt](checks/kernel.log) and [axiom report](checks/axioms.log).

