# Reproducing the crossing tests and the two-turn census

[Results](report.md) · [Primary design](PLAN.md) · [Secondary design](replication/PLAN.md) · [Exploratory follow-up](followup/PLAN.md)

## Portable check

From this directory run the following with Python 3.10 or newer and its standard library. Leave assertions enabled.

```sh
python3 -B verify.py
```

The check reads local files only. It verifies SHA-256 digests, local phase ordering, the 115 phase enumeration, recorded control clocks, board and trajectory classifications, joins to earlier checkpoints, and finite translating witnesses. It reconstructs forecasts from the early logs, checks the shared parts of both runs and replays short crossing windows from colour traces. It also replays each tested crossing word directly from blank for 100,000 moves, retests the strip construction on synthetic inputs, reconstructs the small Golly control states and checks every derived table and SVG. It checks the matched follow-up against the original six census clocks and recomputes its rolling labels from first side arrivals.

This is an audit of the evidence. The large histories are represented by physical states, arrival records, short read windows, departure counts and finite certificates. Recreating the full histories from blank requires the native reruns below. Local hashes and timestamps make the recorded sequence inspectable. They carry no independent timestamp authority.

## Inputs and conventions

The [Field Atlas](https://github.com/lcww1/turmite-field-atlas/tree/1506f68a20a89278f59c2d172ec7a8661a548bd4) supplied the 138-start sample, four earlier witnesses and the [paired-growth controls and analysis](https://github.com/lcww1/turmite-field-atlas/tree/1506f68a20a89278f59c2d172ec7a8661a548bd4/studies/paired-growth). The [Highway Atlas](https://github.com/lcww1/turmite-highway-atlas/blob/7bd5d410a97c5b744ceac8c4ace1e883a9a2044d/data/coverage/rules.csv) supplied proof status at the design cutoff. Tim McNamara's [100-million census](https://github.com/timClicks/turmite-autoresearch/blob/9f933d66bcbdf405a81095a7c95a655773cf95b4/experiments/archive/2026-10-census-sweeps/results/sweep_2_12_100M.csv) supplied the earlier width and height comparisons. Files in `data/` are sufficient for the portable check. The optional `src/source.py` and `src/seeds.py` reproduce historical extracts using the pinned git objects in sibling checkouts named for those repositories, under the directory in the environment variable `PUB`. Run them in a fresh copy.

All walks start at the origin facing north. A move reads colour c, turns according to letter c counted from zero, increments the departure cell modulo the word length, then moves one lattice unit. Coordinates increase east and north, with headings 0, 1, 2, 3 for north, east, south and west. The atlas exchanges L and R and reflects east and west to compare Tim's literal R-first words. The starting phase and the clock stay fixed. The rectangle includes all occupied positions, even the current head and cells now back to colour zero. Area counts distinct occupied cells. Width and height are inclusive.

The census and the paired-growth study ask different questions. The complete 115-start frame uses two minority turns. The primary 17 were selected on slow growth and an LRR prefix in the earlier study. They include other numbers of minority turns. The replication screens the ten additional LRR starts in newly completed two-turn families. The panels are not additive.

## Files

- `design.sha256`, `census.sha256` and `assay.sha256` bind the design, historical inputs and initial implementations. The secondary and exploratory designs have separate digests. These small manifests use paths relative to this directory. `data/timings.csv` uses census log entries and original file creation and modification times for the paired passes. The study registrations predate the new runs they describe. The ten-billion inset files were written before the longer runs.
- `data/two-minority-turns.csv` carries the input status. `data/previous_samples.csv` includes both earlier census starts and archived crossing checkpoints. `data/new_samples.csv` and `data/new_stops.csv` cover the 69 new census runs. `new_checks.csv` is a separate direct replay at one million moves or through the translating witness. A highway stops at its witness. The path, pose and full clocks are the earliest repeating position, position with heading, and position with heading and ordered colour respectively, at the reported period. They need not coincide.
- `data/period/` gives each observed period and the nonzero initial colours needed by its future translates. Missing future cells are blank. The main engine checks equality of the before and shifted-after fields on all forward translates of the route. A separate simulator checks the colour at every phase by counting prior visits from all overlapping copies, then walks back to find the onset clocks. The short Python checker verifies the period and field closure from the stored witness. It does not recreate its entire blank ancestry.
- `data/predictions.csv` and `replication/predictions.csv` record frozen insets. The corresponding `prediction-inputs.sha256` files hash each uncompressed early file by basename and the prediction table. The gzip members in `early/` retain arrivals, physical states and an independent total of intervening departures. Those in `late/` retain the second run from blank, its physical states and the read field and counts on the forecast support. The short trace window is at most 8s + 64 departures per odd side. Read symbols A and B denote colours 10 and 11.
- `derived/census.csv` gives one row per starting colour. `census-families.csv`, `by-gap.csv` and `by-selection.csv` distinguish complete families, restrictions to a common board and historical proof status. A mixed family contains at least one slow and one growing direct finisher. Pair counts use unordered pairs of finishers in the same family. The compact board permits both coordinates from −16,383 through +16,384. The staged proxy also tests widths 8,192 at 100 million, 16,384 at one billion and 32,768 at both later clocks. This comparison filters the measured extents. It does not reconstruct every historical stopping rule.
- `derived/rules.csv`, `families.csv`, `rates.csv`, `conditions.csv`, `censored.csv` and the transition tables use one predeclared primary set. Two earlier controls carry `control=1` and are excluded from all primary rates. Parallel tables in `replication/` use only the separate eligible set. Within `rates.csv`, mean pair weights opportunities equally, mean rule weights starts with tests equally and mean family averages those rule means within each represented family, then weights those families equally. A missing rate has no denominator. Streak lengths count crossings and links join two consecutive crossings. A streak of one is isolated.
- `followup/` holds the exploratory matched pair at length eleven. A sampled state has the same coordinates, heading, area and full extrema as the census. Each integer starting time u gives the decade ending at 10u. Its side ratio changes only when u reaches a first arrival T or the ceiling of T/10. The exact intervals between breakpoints are in `decades.csv`. `episodes.csv` coalesces neighbouring identical labels. Both endpoints are inclusive, in steps of ten moves at the displayed end clock. These overlapping intervals are descriptive.

The [burst audit](followup/MECHANISM.md) adds a separate blank replay through the 469th side, a retained field and 1,404,266 raw reads. Rows in `followup/field.txt.gz` run from south to north, with x increasing across each row. A dot means never occupied. Digits and A encode visited colours zero through ten. The initial box and head are in `followup/burst-arrivals.csv` at side 273. Offsets in the intervention and projected-read tables are zero-based. The direct blank replay and the edited copies are scored separately.

## Secondary comparison with shorter starts

[The retrospective note](comparison/NOTE.md) records how the candidate boundary arose. The pinned [shorter survey](https://github.com/lcww1/turmite-field-atlas/tree/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep) and [McNamara classes](https://github.com/timClicks/turmite-autoresearch/blob/9f933d66bcbdf405a81095a7c95a655773cf95b4/experiments/active/2026-11-survivor-slow-growers/results/classes.csv) supply the earlier measurements. The optional `src/shorter.py` reads the same pinned suites as `src/source.py` into `comparison/`. Run `python3 -B src/boundary.py` then `python3 -B src/boundary_figure.py` for the matrices. The checker generates all L-first words and independently reconstructs them from rotations of the two-minority templates. It verifies the historical joins by exact word, recomputes every observed label and preserves the records with no endpoint.

## Physical engines and independent checks

The census reuses the [earlier family study's engines](https://github.com/lcww1/turmite-field-atlas/tree/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion/families/src). Three separate compact boards can be interleaved on one core. Near an edge or upon detecting a candidate, the state transfers to a sparse plane with compressed cold tiles. The screen compares up to 65,536 moves of candidate period in a 196,608-heading window. It samples at million-move intervals through ten million, then every ten million through 100 million, then every 100 million. Additional comparison clocks can split these intervals. A finite miss is inconclusive about longer periods or later changes.

The paired-growth first pass adapts the earlier `long.cpp` parity implementation. Its trial crossings are rolled back before the walk resumes. The second uses a direct heading update and an independent overlay, plus 64-bit visit counters on every forecast cell. Both stop at a storage guard. A match depends on the actual first increase in side, the ordered route and colours, field geometry and exactly two correctly timed wait departures. Comparing colour differences alone could miss whole colour cycles. Under `later-tests.csv`, `pose` checks the prior corner and heading, `field` checks the full strip at entry, `writes` checks departure counts and their timing, and `arrival` checks the actual landing and its heading. The `entry_shift` test joins matches and is not needed for an isolated match. `conditions.csv` counts these tests separately, so failure counts can overlap. `censored.csv` is the authoritative source for waits and crossings open at each clock.

The verified Golly bridge accepts one to eight letters. The longer target rules exceed that range. For two shorter controls, `src/golly.py` checked native Golly 5.0 RuleLoader states against a dictionary walk, using the exact coordinates, colours, heading and step. The binary SHA-256 was `c63c713f83ad3a605ac09d1ae826f448fb6460ae584f568c05b89438db3551b9`. The portable check reconstructs those dictionary states and compares their canonical SHA-256 values with `data/golly.csv`. The dictionary walk measures visited cells and intervening writes. The nonzero Golly population alone cannot supply either.

## Optional long rerun

Use a new, empty working directory on a volume suitable for the native run. Copy the package to that directory as `reference/` and run the following from its parent. The commands use C++17, zlib and zstd, two CPU workers and Python 3.10+. On an Apple silicon Mac the build script defaults to the Homebrew prefix. Use `ROOT` for another dependency prefix, or substitute the compiler's equivalent of `-mcpu=native` on other architectures. The original supervisors reserve a free-space cushion of 240 GiB for census dispatch and 220 GiB for the paired passes. Those local scheduling thresholds are adjustable in the working copies of `census.py` and `train_and_test.py`. The output files themselves are much smaller.

```sh
mkdir replay && cd replay
cp -R ../reference/src .
mkdir data derived replication followup work
cp ../reference/data/anchors.csv ../reference/data/controls_*.csv data/
cp ../reference/data/previous_*.csv ../reference/data/crossing-candidates.csv data/
cp ../reference/data/two-minority-turns.csv data/
bash src/build.sh
c++ -O3 -std=c++17 -mcpu=native src/pair.cpp -o build/pair
python3 -B -u src/census.py work/live build/group >work/census.log
python3 -B src/census_collect.py work/live build/audit work/checks
python3 -B src/train_and_test.py build work
python3 -B src/replication.py --run work/extra build
build/pair followup
python3 -B src/pack.py work work/extra
python3 -B src/tables.py
python3 -B src/measures.py
python3 -B src/figures.py
python3 -B src/followup.py
c++ -O3 -std=c++17 -mcpu=native src/burst.cpp -o build/burst
mkdir work/burst
build/burst work/burst
python3 -B src/burst.py --collect work/burst
python3 -B src/detour.py
python3 -B src/detour_figure.py
diff -r ../reference/derived derived
```

Use `src/tables.py` to run the registered scoring functions. The frozen `observe.py` direct entry point lacks a command-line import. The wrapper calls its unchanged scoring function. Timestamps, hardware counters, compressed bytes and run times can vary. The comparisons of interest concern the physical states and tables. For the optional native Golly replay, provide the independently installed bridge root and a fresh output directory to `python3 -B src/golly.py BRIDGE FRESH_DIRECTORY`.
