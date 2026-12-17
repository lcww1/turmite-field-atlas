# Reproduction

[Results](README.md) · [Definitions](METHOD.md) · [All scored rows](output/scores.csv.gz)

Use a fresh scratch directory. On this Mac mini start through the installed turmite-job tool, in a workspace on the external research volume, with the expected disk space, outputs and final closure declared. Run the following payloads from a copy of this study with an existing absolute SCRATCH path. No further published or private files are required.

## Review the archived observations

Use Python 3.10 or later with assertions enabled. Version 3.13 was used for these records.

    shasum -a 256 -c SHA256SUMS
    bash replay.sh "$SCRATCH/review"

The review verifies the local registration hashes and predecessor files, reconstructs every forecast and score, checks the complete strings against earlier digests, and recomputes the inventory and clock identities. The main forecast depends on only the Python standard library. Optionally reproduce the fitting and figures with NumPy and Matplotlib.

    python3 -B source/fit.py prior
    python3 -B source/figures.py "$SCRATCH/review/output"

## Replay from blank

    bash replay.sh "$SCRATCH/physical" --walk

Use a 64-bit system, clang++ supporting C++17, and sufficient room for one 4 GiB process plus ordinary system overhead. Allow 2 GiB working storage including the final archive. The script compiles the [packed C++ solver](source/packed.cpp), starts a fresh physical orbit at the blank origin and compares its records with the archive. The compilation and generation commands were used for this study. The review mode can check the entire arithmetic pipeline in much less time than another physical run.

The solver has the same update representation as the [preceding implementation](prior/previous.cpp). The replay widens the tape, expands the guards, records two additional row-crossing clocks and the selected old-label strings. It does not use model forecasts to drive any movement. Replaying the older prefix with wider storage checks stability under these changes. This is the same implementation family. The previous walk had separate validation through 68,000. There is only one integration for the new part. The available independent Golly bridge supports literal words of length at most eight.

### Why discarded cells cannot be mistaken for blank

For y ≥ −128 the walk retains 47,104 columns and clears an entire 128-column block only as the leading column enters a new block. The access guard before every read allows a lag no greater than 46,976. The newest cleared position was already strictly beyond this cap. The record column grows monotonically, so a return there must trip the guard. For y < −128 the same calculation uses 256 retained columns and lag at most 128. The permitted absolute latitude is 138,240 and the allocated height is 138,496. The upper tape uses five bits per site and the lower tape one byte per site. Total reserved tape storage is 4,112,777,218 bytes including two padding bytes. A time above 235 billion moves, a crossing above 100 million moves or a selected capture above four million bytes stops the process. Unavailable rows are censored.

## Audit the Lean proofs

The proof uses the unchanged physical-motion definitions from the predecessor's bundled triangle library. Lean 4.34.1 and leanchecker are required. All six modules build in scratch.

    study=$PWD
    mkdir "$SCRATCH/formal"
    (cd "$SCRATCH/formal" && bash "$study/proof/check.sh" "$study/proof")

See the [kernel audit](checks/kernel.log) and the [conditional statements](proof/Inventory.lean). No finite simulation output is imported as a theorem.

## Files

| File | Contents |
|---|---|
| [prior/next.md](prior/next.md), [prior/resetpath.txt](prior/resetpath.txt) | Earlier first-failure registration and frozen exceptional read-string hashes. |
| [plan.md](plan.md), [predictions](output/predictions.csv.gz) | Primary and secondary tests frozen before integration. |
| [Boundary](boundary.md), [inventory](inventory.md), [link](link.md) | Supplementary predictions from earlier evidence during the prefix replay. Each .utc companion names the latest fully observed crossing then visible. |
| [walk.csv.gz](output/walk.csv.gz) | One row per crossing x, with arrival time t, area, y and h at x+1. The initial time is 0 and area 1. N, E, S, W are 0, 1, 2, 3. The histogram separates virgin departures, old colour 0 and old colours 1 through 18. Upper return and second crossing are offsets from T(x). |
| [capture.bin.gz](output/capture.bin.gz), [tiles.csv](output/tiles.csv) | Chronological read bytes concatenated for captured rows only. Each row contributes t minus the immediately preceding row's t. No headings or coordinates are inferred by alignment. |
| [results.json](output/results.json), [scores.csv.gz](output/scores.csv.gz) | Per-panel totals and row residuals, observed minus predicted. Eligible counts show when the inherited single forecast is in the pair. |
| [breaks.csv](output/breaks.csv), [boundary.csv](output/boundary.csv) | First misses and nearby histogram residuals relative to the closest ordinary profile in absolute sum. Ties use A, B, C, H order. |
| [inventory.csv.gz](output/inventory.csv.gz), [inventory.json](output/inventory.json), [sequence](output/sequence.txt) | Population checks and colour-count residuals. The sequence uses the nearest profile by maximum absolute error with conventional labels at j=1,2. Exact matches are recorded separately. |
| [Weights](output/weights.json), [second scorer](source/crosscheck.py) | Independent arithmetic on the same traces. Computes the two-colour identities and detects transfers between colours 4 and 5. |

The .utc and .sha256 files record the local sequencing of the work. Some text in the supplementary notes calls the previous archive the released prefix. It was sealed locally and remained unpublished at this stage.

