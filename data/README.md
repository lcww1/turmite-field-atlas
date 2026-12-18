# Research data

[Original short-sweep stops and links to the current literal classifications](short-sweep/current-evidence.md) · [Formal proof scope](proof-check-scope.json)

All clocks count physical moves. A literal L/R word indexes turns from symbol zero. The ant increments the stored symbol modulo the word length, then moves one lattice cell in its new heading.

| File or directory | Contents |
|---|---|
| [short-sweep/](short-sweep/) | First and subsequent labels for 236 words, sampled footprints, 45 original highway onsets and the checks behind the [short-rule study](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/). |
| [short-sweep/trillion/](short-sweep/trillion/) | Three more short highways, an expanding square and 22 checks of longer reports. |
| [short-sweep/eight-trillion/](short-sweep/eight-trillion/) | 22 compact walks at 2T, 4T and 8T, blank square proofs, a family of seeded highways, 384 entry trials and 115 phases of two-turn families. |
| [short-sweep/two-trillion/](short-sweep/two-trillion/) | The 49th short highway, 92 area forecasts, 431 entry trials, a family test, square inductions and an archive comparison. |
| [deep-runs/](deep-runs/) | First arrivals, side records, forecasts, replay checks and both endpoint checkpoints from the 5T and 10T field study. [Data and conventions](#deep-run-evidence). |
| [300t/](300t/) | The full 300T indexed lattice image, its coordinate and symbol key, and exact discovery clocks for groups 77–84. [Read the illustrated study](https://lcww1.github.io/turmite-field-atlas/studies/300t/). |
| [westward-weave/](westward-weave/) | Every pose in the two 300T excerpts and paired physical clocks for the 496 shared cells. |
| [writing-the-weave/](writing-the-weave/) | Every change to the two rows from the last eastward pass to the first westward read, with endpoints for groups 78–82. |
| [llrr-mirrored-lap/](llrr-mirrored-lap/) | Complete recorded turns and 192 first-read events from the mirrored LLRR lap at 40 trillion moves. |
| [blank-start-100000.csv](blank-start-100000.csv) | Endpoint position, heading, nonzero cells and visited cells after 100,000 moves for all 65,535 L-first words of lengths 1–16. Plate 18 selects the 32,768 words of length 16. |
| [behaviour-cohorts.json](behaviour-cohorts.json) | Class counts for the 236 primitive L-first rules of lengths 1–8 and 747 of lengths 9–10, with five mapped examples. |
| [plate-catalogue.json](plate-catalogue.json) | Captions, literal words, image descriptions and source-record names with SHA-256 digests for all 36 plates. Source references identify the research records behind each plate. |
| [independent-replay-checks.json](independent-replay-checks.json) | Recorded pose, symbol-field hashes, and available visited counts. Golly corroborates the field and head at the recorded checkpoints. Visited history comes from physical traces or the recorded CPU comparison. |
| [long-run-checkpoints.json](long-run-checkpoints.json) | Plate 9's theorem-based footprint transfers, including the 80-trillion-move endpoint. Fields identify the base checkpoint, additional simulation and resulting visited footprint. |
| [stripe/](stripe/) | Fixed stripe runs, changes in agreement, individual cell events and the burst head paths. The accompanying phases file identifies the burst windows. |
| [square-captures/](square-captures/) | Blank-start capture records and coordinates with their persistent symbol pairs, including the 66-cell case in Plate 32. |
| [late-highways/](late-highways/) | Certified-rule summary, the ranked 352-rule survey, five complete periods and the measurements for Plate 36's comparison series. |
| [late-highways/proof-audit-receipts.json](late-highways/proof-audit-receipts.json) | Five archived Lean proof-audit receipts, including theorem names, replay-block counts and SHA-256 fingerprints of the checker and compiled root. |
| [late-highways/road-to-p.csv](late-highways/road-to-p.csv) | Paired physical and registered poses from C−123 to C−110. Each row includes the original read, successor and turn. The film stops on the last row before departure. |
| [late-highways/p-history.csv](late-highways/p-history.csv) | All occupations of the two physical P cells from blank through the pre-departure read at C+30. Columns give the absolute clock, period phase, offset from C, physical pose and symbol. An empty write marks the terminal read. |
| [late-highways/forward-from-c.csv](late-highways/forward-from-c.csv) | The two period traces registered forward from the read of 2 at C. Offsets +0 through +40 are the 41 animated departures. Row +41 is the terminal arrival and records the next operation for reference. |
| [proof-check-scope.json](proof-check-scope.json) | Toolchain and scope of the formal checks behind the plates. |

### Deep-run evidence

The [field study](../studies/deep-runs/index.html) uses absolute physical move counts. An extent row gives the arrival clock on a new north, east, south or west extreme. A frontier contact is a departure from a cell with an unvisited cardinal neighbour. These clocks differ by one when the departure enters a new cell.

| Literal rule | Interval | Records |
|---|---|---|
| `LRLLRRLLLLLRRR` | 100M–100B screen, then 100B–5T | [Screen](deep-runs/100b-screen.json), [bursts](deep-runs/release-bursts.csv), [side records](deep-runs/release-extents.csv), [event ledgers and release head path](deep-runs/release-evidence.zip), [5T state](deep-runs/release-checkpoint.gz) |
| `LLRRRRRLLLL` | 1T–10T | [Forecast comparison](deep-runs/growth-forecast.csv), [original forecasts, first arrivals and verification](deep-runs/growth-evidence.zip), [10T state](deep-runs/growth-checkpoint.gz) |
| `LLRLLLLLRRRRRRLL` | 21B–5T | [Timing summary](deep-runs/clockwise-summary.json), [lossless extent clock ranges](deep-runs/extent-clock-ranges.csv). Run [expand_clocks.py](deep-runs/expand_clocks.py) beside the CSV to emit all 1,814,068 records in time order. |
| `LLRLRLLLLRR` | 10B–5T | [Summary](deep-runs/boundary-summary.json), [36 bursts](deep-runs/boundary-bursts.csv), [paired boundary passes](deep-runs/shared-passes.csv), [321-cell replay](deep-runs/boundary-replay.json) |

Run `python3 tools/verify_deep_runs.py` from the repository root to check both final states, the burst counts, the proposed three-burst comparison and the forecast scores against the distributed data.

Each ZIP contains the run summary and its final checkpoint SHA-256. The two `.gz` states decompress to `ATLS0001`. The little-endian header `<8s16sQiiiI` holds magic, zero-padded rule, step, head x, head y, heading and tile count. Each tile starts with two signed 32-bit coordinates followed by 64 × 64 bytes in row-major order. Global coordinates are 64 times the tile coordinate plus the local offset. Zero means never occupied. Other bytes encode one plus the current symbol, retaining visits after a cell cycles to blank. Headings 0–3 mean north, east, south and west.

### Reproducing the highway comparison

From the repository root run `python3 tools/verify.py`. It uses Python's standard library. It checks all 9,404 archived period departures, the visit counts at C and the registered approaches and the first different reads, turns and arrivals after C. It also checks the two prefix populations in Plate 18.

In the period CSVs, `phase = 0` is the certified entrance. Headings 0, 1, 2 and 3 mean north, east, south and west. The last departure lands at the initial position plus the certified displacement. In the registered comparison, C is (0, 0), B is (0, −1) and D is (−1, 0). The coordinates come from quarter-turn rotations and translations of the original walks. A registered heading uses up, right, down and left in the same numerical order. The physical headings are retained alongside them in [shared-final-34.csv](late-highways/shared-final-34.csv).

The joint trace begins 38 moves before the return so the first common edge can be located. The row for zero moves remaining identifies the read at C and the successor it writes on the next departure. The 34 approach moves run from the row for 34 moves remaining through the row for one.

The late-highway summary names the Lean theorems for the certified entrances, least periods and onset bounds. The portable numerical check replays the supplied finite traces. The original Lean proof campaign established the all-future claims. The 352-word survey describes the then-open subset of the 1,017-rule east-frontier cohort. After these five certifications that cohort had 654 certified expanding squares, 16 certified highways and 347 open rules.


### Reproducing the history of P from blank

Run the following from the repository root with a C++17 compiler. The two blank-start walks total 5,993,529,776 moves. The verifier records every hit at the specified physical coordinates and checks every archived position, incoming heading and read from each certified entrance through C+30. Its finite allocation checks the lattice bounds on every move. The shorter Python check compares the event ledger with the period tables.

```sh
c++ -O3 -std=c++17 tools/verify_p_history.cpp -o /tmp/turmite-verify-p-history
/tmp/turmite-verify-p-history > /tmp/turmite-p-history.csv
cmp /tmp/turmite-p-history.csv data/late-highways/p-history.csv
```
