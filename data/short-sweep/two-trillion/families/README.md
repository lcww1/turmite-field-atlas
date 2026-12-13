# Background colour, family growth and censored walks

Start with [the findings](report.md), [the dated analysis plan](PLAN.md) and [the optimisation note](GROUPING.md). The prospective test fixes 138 primitive L-first starts from 12 complete cyclic families before consulting their outcomes. The separate repair set contains 38 finite nine- and ten-letter cases without a common 100-billion observation in the older census. Earlier measurements inform the design. This study makes no discovery-priority claim for the individual walks.

## Verify offline

From this directory run the following with Python 3.11 or newer in its normal mode.

~~~sh
python3 -B verify.py
~~~

The check verifies digests, regenerates the words, checks sample consistency, reproduces the external box comparisons, reclassifies the walkers and regenerates the forecasts and group scores. It verifies highway periods from sparse entrance colours on all future reads. It takes recorded long endpoints and the connection to blank as empirical inputs. The included independent walker can check that connection for every reported highway without the 100-billion reruns.

## Input conventions

One L or R instructs a quarter turn on the old colour. Increment the colour modulo rule length and move. A blank square grid initially has a northbound ant at the origin. East and north are positive. Heading numbers 0, 1, 2 and 3 denote north, east, south and west. Every box includes the origin and final arrival. Area counts every distinct occupied site including colour-zero revisits and a possibly new terminal head.

Cyclic families are the lexicographically first rotation of a word or its whole L/R complement. A rotation is equivalent to starting the original rule at a different uniform colour. A complement reflects the walk. There is no reversal or free phase adjustment. In data/panel.csv the left rotation is k from zero, followed by a complement if mirrored is one. A reference phase is the lowest preassigned rank among those still eligible in its own family. A group with fewer than two such starts cannot test agreement. Exits and eligibility are reported separately.

## Data and provenance

- data/anchors.csv contains the 256 external comparisons, with line numbers in [Tim McNamara’s turmite-autoresearch](https://github.com/timClicks/turmite-autoresearch/tree/e56a649706e0209c734ec5cc7a9ae3b0a064cba2). In his [census walker](https://github.com/timClicks/turmite-autoresearch/blob/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/src/fast.rs#L144-L160), the escape clock includes the move off the finite board while the box excludes its arrival. His [lean walker](https://github.com/timClicks/turmite-autoresearch/blob/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/src/lean.rs#L194-L214) has the same convention. The cross-check omits precisely this one arrival for an escaped record, with its axis and board size in derived/anchor_check.csv. All local measurements retain the full box. An early source stop label is a historical detector output.
- data/sides.csv contains maximum box sides at powers of ten from eight to eleven for McNamara’s [702 survivors](https://github.com/timClicks/turmite-autoresearch/tree/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/experiments/active/2026-11-survivor-slow-growers), reflected into L-first orientation. The source measurements are [CC0](https://github.com/timClicks/turmite-autoresearch/blob/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/LICENSE.md). His [rotation comparison](https://github.com/timClicks/turmite-autoresearch/tree/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/experiments/archive/2026-10-rotation-boxes) considers exact dimensions. Here classes depend on growth ratios.
- data/before.csv and data/gaps.csv use the [pinned Highway Atlas ledger](https://github.com/lcww1/turmite-highway-atlas/blob/14705a7e0bfbdb16256585941dc7cf4a8cee1c82/data/coverage/rules.csv). Its exclusions concern the search for translating highways. They remain in our physical follow-up whenever they reach the clock. Blank clock fields are missing records. data/windows.csv gives two previous [extended detector windows](https://github.com/lcww1/turmite-highway-atlas/blob/14705a7e0bfbdb16256585941dc7cf4a8cee1c82/data/coverage/evidence/extended-period-windows.csv). They constrain the sampled times and periods only. The separate longer-board controls are included as anchors.
- data/samples.csv gives exact scheduled observations. In the tiled walker, tiles counts distinct allocated 512-square blocks, cold_bytes counts cumulative compressed writes to the scratch file, and reloaded counts compressed bytes read back. Dense lanes report zeros in those fields. These storage counters depend on execution mode. data/stops.csv records physical stops. path, pose and full are the earliest clocks for translated positions, then positions with heading, then both plus read colour. Each is measured at the certified period and drift. The stop t is generally later.
- data/checks.csv gives direct independent replay observations, at one million moves for finishers and at the witness for highways. data/period contains period traces and sparse nonzero colours on the infinite future read set at each witness. Sparse support alone need not reconstruct the historical board or visited area.
- derived/classes.csv measures each walk. derived/consistency.csv gives agreement within the fixed endpoint samples and separately among walks that continued beyond earlier comparison times. The earlier survivor set and the earlier set augmented by the new repairs are separate controls. derived/families.csv and derived/predictions.csv give the target and control references. derived/slow_forecasts.csv records the successive increments and held-out prediction errors. The forecasts use increasing or flat curves. They can be offset in level. They test only the three specific curvatures in PLAN.md.
- registered.txt and the three staged SHA-256 files document decisions, source and dispatch order. These are local records. The compiled program digests in binaries.sha256 are for provenance only.

## Numerical validation

The walker uses no wraparound. It tracks departure history in one byte per touched site, spills least recently used tiles with Zstandard and checks CRC-32 on reload. For an observation it counts departed sites plus a virgin final head. A coordinate guard at 100 million from the origin, a two-million-tile metadata cap, a 24 GiB cumulative write limit per walk, and a 1,500-second supervisor watchdog per invocation make finite resource failures visible.

At each probe with enough new moves the walker checks the last 196,608 incoming headings for a shortest period up to 65,536. Ordinary probes are a million moves apart initially, then 10 million after 10 million, then 100 million from 100 million. Historical anchors may split the interval. A translating candidate must reproduce the next period and all future reads, including the initial nonzero colours on every ray. The sparse checker in verify.py observes that a discrepancy can occur only on the initial support or one drift before the post-period support. Equality there on the future read set implies propagation by induction.

The second C++ walker uses independent coordinates and 128-square blocks with a separate touched bit. It rebuilds the trajectory from blank, then counts earlier departures from every translated read site. For each phase and copy, these contributions change only when a previous phase starts hitting the same site. Beyond both the final overlap and the old occupied box, the initial colour is zero and the contribution count is constant. A backward pass undoes colours modulo rule length and locates the final failure of each of the three translation criteria. It does not infer visited history from inverse states.

## Regenerate

Use a fresh scratch copy with a C++17 compiler, zlib and Zstandard. The build scripts use the Homebrew prefix by default. Set ROOT to the library installation prefix if necessary and adjust the target CPU flag for non-Apple hosts. Run research commands under the local research launcher if applicable.

~~~sh
bash src/compile.sh
bash src/group-build.sh
c++ -std=c++17 -O3 src/audit.cpp -o build/audit
mkdir -p scratch/live
export GROUPS_FILE="$PWD/data/groups.txt"
python3 -B src/run.py scratch/live build/group 4
python3 -B src/audit.py scratch/live build/audit scratch/audit
python3 -B src/seal.py scratch/live scratch/audit
python3 -B src/analyse.py
~~~

Use build/walk in place of build/group to run solely in scalar mode. This is a large computation. The supervisor pauses new starts if free capacity falls to 240 GiB or below, or macOS reports memory pressure. Four simultaneous walkers reserve at most 96 GiB of cumulative spill space together, and closed walks discard only scratch copies. Completed results can be reused in the same scratch directory. No restart assumes a partially written trajectory is complete. Runtime, storage counters and whole-file hashes can vary under a different schedule.

For the independent highway checks alone, create a scratch/live directory containing the archived .samples, .done and .period.csv format with src/unpack.py and use the audit command above. The optional src/collect.py refreshes source extracts using T and H set to the two pinned checkout roots. The snapshot files in data/ are sufficient for the main checks and rerun.

## Secondary comparisons after seeing the mixed family

The class comparison in PLAN.md remains primary. After a mixed family was seen, a second comparison retained only walks that would fit the old board. This is a geometric selection test. The original stopping decisions remain unchanged. Maximum and minimum coordinates through the endpoints make this a test of the full measured path in a fixed square. In the original east-positive, south-positive R-first convention, an even board of width W starts at index W/2 on each axis, with relative coordinates from −W/2 through W/2 − 1. Complementing turns mirrors east and west. Taking north positive reverses the second coordinate. Thus both our coordinates must remain in [1 − W/2, W/2]. Using the span alone would miss off-centre exits.

The final test uses [32,768 at 100 billion](https://github.com/timClicks/turmite-autoresearch/blob/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/notes/frontier-2026-10-13-results.md#L705). A staged sensitivity also uses 8,192 at 100 million (consistent with the early escape anchors), [16,384 at one billion](https://github.com/timClicks/turmite-autoresearch/blob/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/experiments/active/2026-11-late-highway-1e8-board-check/README.md#L17) and [32,768 at ten billion](https://github.com/timClicks/turmite-autoresearch/blob/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/notes/frontier-results.md#L911). The geometry constraints are applied to the 11- and 12-letter sample as a counterfactual. The long historical census was restricted to shorter rules.

The separate 747-word coverage comparison uses the original edition of the ledger, read by src/ledger.py from H at the pinned revision. Its three classes record the status of the highway search. A proved exclusion of translating highways can coexist with a measured slow or growing state. Source and class appear separately in derived/coverage.csv.

Generate the supplementary tables and SVG after src/analyse.py with the following commands.

~~~sh
python3 -B src/sensitivity.py
python3 -B src/phase_figure.py
~~~

## Independent check of the exceptional family

A third walk implementation tests all six endpoints from one million to 100 billion for K = 4, 9 and 10 of LLLLLLLLRLLR. These were chosen after K = 9 broke unanimity and K = 10 showed a marked rise after ten million. This is a replication of selected measurements. The second walker already checks the K = 6 highway. The additional program starts from blank in complemented, south-positive coordinates and applies the fixed inverse orientation to its outputs. It uses padded 256-square tiles and retires old tiles once memory reaches a fixed bound. Any attempt to read a retired tile is a fatal error. No value is extrapolated past retirement. The compared quantities include the area, each extreme, both side lengths, head coordinates and heading. data/pair.csv records every check.

To include this additional test in the reproduction, compile src/pair.cpp into build/pair with a C++17 compiler. Then replace the src/audit.py invocation with the command below. Copy scratch/audit/pair.csv into data/ before the offline check.

~~~sh
python3 -B src/recheck.py scratch/live build scratch/audit
~~~
