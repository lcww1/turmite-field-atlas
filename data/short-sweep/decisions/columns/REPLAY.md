# Verifying the column study

[Results](README.md) · [Mathematical details](METHOD.md)

Use a new scratch directory on the research volume. On the Mac mini start all work through the installed turmite-job launcher in an external workspace. Declare the workspace, expected storage and output directories according to its local instructions. The commands below are the payloads inside such a job, run from a copy of this study at its root. Set SCRATCH to an existing absolute path where the named output subdirectories do not yet exist.

## Three levels of reproduction

### Check the records

Use Python 3 with assertions enabled. The study used 3.13. No plotting libraries are needed for the checks.

    shasum -a 256 -c SHA256SUMS
    python3 -B source/review.py "$SCRATCH/review"

The review checks the local locks, reconstructs the templates, verifies the old overlap, scores the traces, checks the six- and twelve-column reductions, replays the local tiles and checks both forecasts. It reuses the long records. Compare the [review receipt](checks/review.log) and the [detailed scores](checks/scores.log). The large compressed CSVs compare by uncompressed content. The original pilot hash is recovered from the first 3,000 data rows of the instrumented table. Earlier files referenced under growth are included in prior and control.

To redraw the figures, use NumPy and Matplotlib and a fresh copy of the output directory.

    cp -R output "$SCRATCH/plots"
    python3 -B source/figures.py "$SCRATCH/plots"
    python3 -B source/strips.py "$SCRATCH/plots"

### Check the formal parts

Use Lean 4.34.1 and leanchecker. The script recompiles the included triangle dependencies and the new modules, then requests kernel replay. Run in an empty scratch directory. The companion memory study and its baseline imports needed by North are included under [north-lib](proof/north-lib/modules.txt), so the full audit is self-contained.

    study=$PWD
    mkdir "$SCRATCH/formal"
    (cd "$SCRATCH/formal" && bash "$study/proof/check.sh" "$study/proof")

The [kernel receipt](checks/kernel.log) includes all 52 modules, including North. Its axiom checks and those of the other study theorems report only standard Lean axioms. The symbolic lemmas are separate from the physical integrations. The concrete local tile transitions are checked with kernel reduction. The large finite exterior and control computations are external. The conditions in [METHOD.md](METHOD.md) remain explicit.

### Regenerate the physical walks

Use a 64-bit system, a C++17 compiler accessible as clang++, and Python 3. Allow several hours for sequential replay. Provision large virtual memory reservations for the direct-address walkers, at least 6 GiB of usable physical RAM, and 3 GiB of working disk space including allowance for archiving. The compilation and all generated data go into the new directory. The script runs the polynomial control checker too.

    bash replay.sh "$SCRATCH/walks"

The runs behind these files were made separately, with freeze points between them. The combined script has been syntax checked. Its full integrations were run individually. The records-only review has also been run end to end. The script combines them for future reproduction. All integrations start from the unpainted origin. They have no checkpoints, no inferred reads, no jumping over a hypothesised pattern and no averaging across literal words. The available independent Golly bridge accepts only words through length eight and was not used on these 19- and 20-letter rules.

## Data and independence

| Files | Meaning |
|---|---|
| [blank.cpp](source/blank.cpp), [edge.cpp](source/edge.cpp) | Independent north-frame and half-turned walks through x = 60,000 and control x = 4,000. Compare all first-entry rows byte for byte. |
| [edge19.csv.gz](output/edge19.csv.gz), [edge19-stats.csv.gz](output/edge19-stats.csv.gz), [edge19.bin.gz](output/edge19.bin.gz) | Entries, crossing summaries and selected full old-label strings. Read the strings in row order, taking steps bytes if captured is 1, none otherwise. The same convention applies to edge20. |
| [monitor.cpp](source/monitor.cpp), [monitor.csv.gz](output/monitor.csv.gz) | A separate physical replay that uses earlier observed durations to locate the proposed cuts. This tests piece labels and geometry. |
| [scale.cpp](source/scale.cpp), [scale.csv.gz](output/scale.csv.gz) | Fresh direct-address integration through x = 68,000. Checks first exits without supplying clocks. Counts visits below row −3 and transitions there after the lead. |
| [ring.cpp](source/ring.cpp), [ring.csv.gz](output/ring.csv.gz) | North-frame replay through x = 68,000, with a sliding tape and exact departure histograms. [profiles.py](source/profiles.py) checks clocks, area, reach, turns, gates and first crossing of row −4. |
| [packed.cpp](source/packed.cpp), [packed.csv.gz](output/packed.csv.gz) | One further blank replay. All common fields are compared against ring for all 68,000 earlier intervals. Only this integration covers the final extension. |
| [test15.py](source/test15.py), [scores15.csv.gz](output/scores15.csv.gz) | Score the exact preregistered choices, equalities and alternatives against paired earlier records. Residuals are observed minus predicted. A [second scorer](source/independent.py) checks the two locked forecasts and the physical records separately, including actual entry y and heading. |

In the last three integrations each row x records the interval from T(x) to T(x+1). Its t, area, y and h describe arrival at x+1. Gain and duration are successive differences from the initial t = 0 and area = 1. The 20 count fields are virgin, old colour 0 after a prior departure, then old colours 1 through 18. Reach is x minus the smallest abscissa among departures in the interval. Directions N, E, S, W are 0, 1, 2, 3. The literal word fixes the right turns at indices 2, 4, 5 and 9.

### The moving tape

The north-frame ring retains 16,384 columns in blocks of 128. It rejects any lookback above 16,256 before accessing the tape. The maximal observed lookback was 16,247. The final packed walker retains 34,304 columns at latitude at least −128 using five bits per cell and 256 columns below that line using bytes. The lookback caps are 34,176 and 128. At a new block boundary the oldest block is cleared. Its latest member has already fallen strictly outside the allowed range. The front never retreats, so a return to a discarded position would trip the guard before any read. Absolute latitude, duration and total time are also guarded. A guard exit censors all unobserved predictions. [Resource record](checks/packed.log)

## Source history

The earlier [growth data](https://github.com/lcww1/turmite-field-atlas/tree/4cd95bac23cceff39930fbfdaf13c739da95187b/data/short-sweep/advance/growth) supplied the overlap, a precursor to the direct walker and the [length-20 polygon certificate](https://github.com/lcww1/turmite-field-atlas/tree/4cd95bac23cceff39930fbfdaf13c739da95187b/data/short-sweep/advance/growth/twenty). The proof library comes from the [triangle study](https://github.com/lcww1/turmite-lean/tree/c4ed13bae311e7c92715c306a3c8eda235ba4492/studies/short-sweep/advance/triangle). The companion memory study supplies the imports for North. The .utc and .sha256 files document local sequencing only. They do not provide an independent timestamp or statistical independence of related scales.

