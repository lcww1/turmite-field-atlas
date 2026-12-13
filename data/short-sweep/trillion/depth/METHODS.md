# Fixed 95 · one trillion moves each

The dated registration and fixed95.csv define the selection and comparisons. Each word is literal and L-first. Positive x points east, positive y points north. The ant starts facing north on a blank square lattice and moves by turning on the old symbol, incrementing modulo word length and stepping forward. We count distinct positions including both the start and terminal head. One word contributes one deterministic trajectory. Cycle means are arithmetic means of the selected members of that cycle, followed by equal weighting of the represented cycles. A cycle is a rotation class modulo mirror symmetry.

## Files

- anchors/WORD contains 65 historical observations from the December stage-2 logs, independently cross-checked with the published sample data for time, area and box. Position comes from the logs. The columns are moves, visited, width, height, x and y. The final eight lines specify the new sample times, with unused expectations set to zero. No missing outcome is assigned zero.
- records/WORD.samples contains the runner's own observations in the same order, followed by incoming heading 0 to 3 for NESW, minimum x, maximum x, minimum y, maximum y. records/WORD.done stores the status and exact stop in the same units. The second line records circ4 at completion, or period and displacement on a proved highway.
- endpoints.csv includes all statuses, last actual scheduled samples and stop clocks. fits.csv contains only actual finisher pairs. estimates.csv uses sample standard deviation divided by square root of the number of words or cycles, and repeats the calculation omitting each entire family. RESULTS.md is the summary. Those files are generated only after the last worker exits.
- The controller uses 12 independent workers. Checkpoints retain the cropped departure plane, with zero for a cell never departed and values 1 through m for departed cells, congruent to the stored colour modulo m. The terminal head must be included in a recount. Snapshots bind the word, state, history and compressed blocks with a CRC. They use native byte order and ABI. Recovery is on the same host. Snapshots are separate from the result archive.
- Atomic checkpoint replacement takes place at most about 50 billion moves apart and at each new scheduled sample. Restarting the same supervisor with the same build skips completed records and resumes the remaining ones from their most recent validated checkpoint. tests.log covers the interrupted and uninterrupted billion-step comparison and a corruption test.
- src/frontier.cpp independently recounts the departure plane plus head and identifies visited four-neighbours of the unbounded virgin component. src/readout.py fits angular harmonics 1 through 8 to frontier radius about its centroid, with a relative ridge of 10⁻⁶ on nonconstant terms and amplitude divided by mean radius. The fourth-moment circularity uses all visited sites about the box centre. shape-control.txt compares all three quantities with the twelve largest-area baseline records in this cohort at 10¹¹. Columns give the word and the computed and archived [circ4, outer, eps4] triplets at archived precision.

## Guards and analysis

The area guard is 2 billion visited cells per walk, checked in batches of at most 32,766 moves. A near-edge trigger at 1,024 cells from the 65,536-square grid invokes a shadow highway test and otherwise stops with grid_guard. The shadow trace never modifies the trajectory. From 10¹¹ moves the same test runs about every two billion moves. A heading prefix of length 196,608 produces a candidate only for nonzero drift and a period through 65,536. A positive result also requires exact translated closure on the forward rays of the candidate's read support. A miss is inconclusive. The detector may look past the stop in a private shadow field, and only physical moves enter the clock and area.

Fit log area against log moves by least squares with intercept over each inclusive decade using nine scheduled observations. The two comparisons are the new slope minus 2/3 and the new minus previous slope. The original compact screen and the separate full shape override are reported for each finisher. Changes in behaviour never remove a completed pair. The two-standard-error flags are descriptive. These 95 words were selected for their previous behaviour.

## Reproduction

The run uses C++17, zstd, zlib, Python 3.13 and NumPy. For an independent one-word replay create empty build/ and work/ directories at the archive root. Compile src/depth.cpp under depth/ with the system compiler and the appropriate zstd include and library paths. For example, from the evidence directory on an Apple silicon Mac with Homebrew

~~~sh
mkdir -p build work/live
clang++ -O3 -std=c++17 -I/opt/homebrew/include depth/src/depth.cpp -L/opt/homebrew/lib -lzstd -lz -o build/depth
build/depth LLRLR depth/anchors/LLRLR work/live/LLRLR 1000000000000
~~~

For the full experiment run all 95 distinct words the same way. Use a fresh directory. The scripts under src/ document the original producer layout. The macOS supervisor expects a fresh workspace with build/depth, build/frontier, depth/src, depth/fixed95.csv, depth/anchors, work/live and depth/records. It expects a depth/run.sha256 manifest generated for that build using shasum -a 256 on the binaries, sources, cohort and anchors. Historical log extraction scripts are provided for provenance. The prepared anchors are included. The single-word command above does not use the supervisor. The supplied analysis can also be verified directly from the small records without retaining any checkpoint, using the independent verifier in the package.
