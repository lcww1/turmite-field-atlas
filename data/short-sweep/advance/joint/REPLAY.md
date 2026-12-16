# Checking the LLRR results

Use a scratch copy of this directory. Keep the sealed originals for comparisons. Commands use Bash, Python 3.11 or later with assertions on, a C++17 compiler, zstd and zlib. The build script uses Apple Clang and Homebrew paths. Matplotlib and NumPy are needed for the plots. Put Lean 4.34.1 and its leanchecker on PATH for the proof checks. Neither Mathlib nor network downloads are required once that toolchain is available. Keep stdout separate from logs. Run the long checks one at a time unless you have memory for several multigigabyte jobs.

## Start with the recorded evidence

~~~sh
set -euo pipefail
mkdir -p work
for f in plans/*.sha256
do
  shasum -a 256 -c "$f"
done
python3 -B source/reconcile.py
python3 -B source/probes.py
python3 -B source/packings.py
python3 -B source/plot.py
python3 -B source/sums.py work/line-sums
python3 -B source/quotas.py work/quotas
python3 -B source/kernel.py work/kernel
~~~

The last command generates 110 additional modules covering 65,587 positive rows. It compiles the proofs and independently replays them. Compare [the audit log](checks/kernel.log), [line sums](checks/overflow.log) and [radial thresholds](checks/quota.log). Gzip metadata may change between runs. Compare decompressed CSV bytes in that case.

The [first design](plans/new.md) covered the joint test and the [second](plans/envelope.md) the effect of late returns. The [shell study](plans/shells.md) and [earlier interval](plans/earlier.md) followed the discovery of failures. All dates and locks are local. The earlier [53,099](plans/census.csv.gz) and [2,336](plans/later.csv.gz) positive records are inputs from the previous sweep. This package does not infer the completeness of those two earlier tables from these records alone.

## Replay only the two counterexamples

The first [anchor](output/anchor.bin.gz) is the exact state immediately before the opening discovery departure. The [second](later/output/anchor.bin.gz) has the same format. Each is an ASCII line containing LLRR, move count, number of previously departed sites, x, y, direction, north-facing returns and width. The payload is an 8,192-square byte field in order of increasing y, then increasing x. Indices are offset by 4,096. Virgin sites are zero, visited sites hold four plus colour. A border of 128 is forbidden. The starting central coordinate is (0,0), north is 0 and directions increase clockwise.

~~~sh
bash source/build.sh details
python3 -B source/pinned.py
work/details < work/frozen.bin > checks/details.log 2>&1
python3 -B source/second.py
python3 -B source/probes.py
~~~

The three [reference sources](source/reference/) and the [walker](source/alignment_walker.hpp) are byte-identical to their originals in [turmite-lean at 23949e6](https://github.com/lcww1/turmite-lean/tree/23949e62679c38ddfd8125df6734f2d72def29d6/scripts). The [loader](source/pinned.py) inserts a checkpoint read into a temporary copy after construction of the run object. The scoring code is unchanged. [The second replay](source/second.py) substitutes the expected clocks and opening area. The published scorers and [detailed extraction](source/details.cpp) at each opening share a checkpoint and a walker. Independence comes from the separate blank replays below.

## Regenerate the anchors and all overflow counts

~~~sh
bash source/build.sh anchor next_anchor from_blank shells
work/anchor 2> checks/anchor.log
cmp work/anchor.bin <(gzip -dc output/anchor.bin.gz)
work/next_anchor < work/anchor.bin > work/later.bin 2> later/checks/anchor.log
cmp work/later.bin <(gzip -dc later/output/anchor.bin.gz)
work/from_blank > work/start.bin 2> checks/start.log
cmp work/start.bin <(gzip -dc output/start.bin.gz)
python3 -B source/earlier.py
work/shells < work/anchor.bin > work/shells.csv 2> checks/shells.log
gzip -nc work/shells.csv > output/shells.csv.gz
python3 -B source/packings.py
~~~

The alternative blank walker counts in a reversed row order and produces a state just before the 130-billion join. The shell audit converts it to a column-oriented representation, with north decreasing the inner index. Two consecutive equal turns at a site identify an aligned pair. Record an event if their outgoing directions agree. Keep the score unbounded and move the centre of its clipping interval as each end would be exceeded. The earlier interval must reconstruct **every byte** of the opening field at 157,152,880,611, including the visited flags, as well as all the counters. The shell audit checks every closing clock and light population against the separate complete-gap file.

## Rebuild the two independent full replays and end-piece census

~~~sh
bash source/build.sh horizon independent recover bridge boundary
work/horizon > output/new.csv 2> checks/horizon.log
work/independent > work/again.csv 2> checks/independent.log
gzip -nc work/again.csv > output/complete.csv.gz
python3 -B source/recover.py
work/recover < plans/areas.txt > output/recovered.csv
work/bridge > output/bridge.csv 2> checks/bridge.log
python3 -B source/inputs.py | work/boundary > work/boundary.csv 2> checks/boundary.log
gzip -nc work/boundary.csv > output/boundary.csv.gz
python3 -B source/future.py checks/horizon.log 2> checks/future.log
gzip -nc work/future.csv > output/future.csv.gz
python3 -B source/reconcile.py
~~~

Both principal simulations begin on blank grids. The phase implementation emits positive rows and the trajectory implementation emits every complete row. The ten shared fields are area, start, end, V, H, light population, interval population, whole-piece population, ring population and the union of whole pieces with the ring. Separate programs recover the missing historical join. Several smaller C++ tests include a larger program after renaming its unused main function. Clang can warn about the missing implicit return in this uncalled function.

## Rebuild the old critical gap and history tests

~~~sh
bash source/build.sh cuts checkcuts prefix seed seedrun seedcheck restart_gaps absent
work/cuts > output/cuts.csv
work/checkcuts < plans/cases.txt > output/second.csv 2> checks/second.log
gzip -nc output/frames.txt > output/frames.txt.gz
work/prefix < plans/terminal.txt > output/selected.csv
work/seed 2> checks/seed.log
cmp work/seed.bin <(gzip -dc output/seed.bin.gz)
work/seedrun < work/seed.bin > output/seedrun.csv 2> checks/seedrun.log
work/seedcheck < work/seed.bin > output/seedcheck.csv 2> checks/seedcheck.log
work/restart_gaps < output/restarts.csv > output/reset_scores.csv
work/absent > checks/absent.log
python3 -B source/probes.py --only
~~~

The optional short Golly comparison requires the existing Turmite Golly bridge, matching pinned CPU tool and native 5.0 runner. Pass its import directory and an unused output path to [check_frames.py](source/check_frames.py). For instance, run `python3 -B source/check_frames.py "$BRIDGE/src" "$SCRATCH/new-frames"` with both paths set for that installation. Keep bridge builds and results outside research repositories. The [stored receipts](checks/golly.log) and [per-clock hashes](output/golly.csv) allow inspection elsewhere. Only the head and nonzero colours at sampled clocks are measured by the endpoint comparison.


## Rebuild the offline explorer

The two profile runs record additional radius histograms for the exceptional rows. They must reproduce every byte of the corresponding complete-gap tables. The builder checks the cumulative sums and minimal retreats separately in Python. Use the optional argument --test with a local Playwright Chromium installation to exercise every case at both viewport sizes. [Browser test log](checks/browser.log).

~~~sh
python3 -B source/profiles.py earlier
python3 -B source/profiles.py shells
python3 -B source/retreat.py work/retreat
python3 -B source/browser.py --test
~~~
