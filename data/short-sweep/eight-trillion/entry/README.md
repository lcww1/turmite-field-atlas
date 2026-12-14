# Prospective 272-turn comparison

Start with [the report](report.md), [parent and sibling outcomes](panel-272.png), [the table of certified exits](exits.md) and [failed approaches and interventions](examples/README.md). The [197,076-step competitor](long-period/README.md) includes a separate blank replay. See [methods](METHODS.md) for the scoring rule, algorithms, related work and earlier credits.

## Check the portable evidence

From this directory, use ordinary Python 3.11 or newer without optimisation. No external input or package installation is needed for these two checks.

~~~sh
python3 src/verify.py
python3 long-period/verify.py
~~~

The first verifies the hashes, rebuilds the panel, checks each prepared entrance, reconstructs the measured site-edit counts from the retained strips, checks the recorded period paths, reconstructs primary and sensitivity comparisons and repeats the whole-parent bootstrap. It checks the table and witness arithmetic without replaying every long blank prefix. The second does replay the competing long-period example from move zero. The full event-by-event independent replays are recorded below. Regenerating them requires the compiled programs.

## Study design and freeze records

- [REGISTRATION.md](REGISTRATION.md) states the population, exposures, score, missing data, thresholds and uncertainty calculation. registered.utc and PROTOCOL.sha256 record the design freeze. panel.utc and FROZEN.sha256 bind the roster and inputs. ENGINE.sha256 identifies the tiled search code. scores-frozen.utc and LANDMARK.sha256 bind the landmark evidence and analysis code before follow-up. These are local timestamps and hash records, without a claim of external preregistration.
- [data/panel.csv](data/panel.csv) gives trial, parent, suffix, literal word, conventional number and prespecified replay indicator. ID 01-0 is parent 1 with binary suffix 0 (LLL). The suffix runs in binary order from 0 through 7. Parents selected for mandatory follow-up rechecks have full_check = 1. The actual verification went beyond these.
- [data/draws.csv](data/draws.csv) gives each attempted parent. [data/sources.csv](data/sources.csv) identifies the earlier identity checks. The earlier tables are part of the [pinned Field Atlas evidence](https://github.com/lcww1/turmite-field-atlas/tree/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion). The zero-length exclude.txt is intentional. It records no known equivalent at these lengths. [data/period.csv](data/period.csv), turns.txt and entrance.json give the target trace, turns and prepared state. No record from an earlier study is an outcome label for a selected 35-letter word.

## How to read the results

- [landmark.csv](landmark.csv) has all 384 physical stops, prior exits and scores. [follow.csv](follow.csv) gives fresh blank replays to the later horizon or an intervening exit for the still-running words. The status column uses target for a matching order, drawing for the same undirected edge pattern in another order, other for another drawing and finite for a budget stop. Position, pose and full-read onset fields are −1 when no permanent period is certified.
- [outcomes.csv](outcomes.csv) gives the final destination of every initial word. Its prediction fields always come from the frozen landmark table. [parents.csv](parents.csv) and [score.csv](score.csv) give the paired tables and statistical summaries. Empty concordance or interval fields indicate non-estimability. They are never scores of zero.
- The landmark- and follow- files give the evidence at each stage. Samples include distinct sites, head, heading, inclusive coordinate bounds and the longest failed approach completed by that sample. Failed_move uses one-based move numbers. Mirror 1 is the reflected turn order. Expected turns are 0 for L, 1 for R. The intended next phase is zero-based. Edits −1 denotes a blocked continuation or no qualifying attempt, distinguished by the event field in the stage table. Open_unique marks an unfinished phase-resolved attempt. Letter33 through letter35 record first use of the final three letters, with zero denoting no use through the stop.
- The compressed traces begin at full onset for each certified highway. The [linked table](exits.md) extracts readable CSV files for the later exits and three earlier references. The independent tables record event counts, sample counts, extra endpoint checks, additive certificate counts, completion times and digests of the original failure streams. [exposure.csv](exposure.csv) covers first attempts and the wider retries. first-guards.csv preserves original guarded samples. [timing.csv](timing.csv) and [dispatch.csv](dispatch.csv) give UTC timestamps from the supervisors. They are not benchmarks.
- The strips files contain compact measurements of the relevant initial colours on the projected rays. The row labelled longest refers to the pose immediately before the selected failure, so add one to clock to get the failed move. Use the latest relevant row for the stage horizon. At a confirmed target the entrance row begins at the pose clock. For signed drift (a,b), relative coordinates (x,y) and h = floor(x/a), group sites by (x − ha, y − hb). Classes are sorted by this pair. Within a class list sites in increasing h from the first period support. Colours are base-36 digits and trailing zeroes are omitted. A dot ends each class. The word blocked marks a reflected continuation with infinitely many virgin-site contradictions.
- The private research archive preserves all per-attempt event logs, including the first resource stop, separately from this compact evidence. Each accepted log has a checksum in the independent table. The compiled replays read every event. The procedure below regenerates each full compressed stream and its independent audit. The gzip byte digest can depend on zlib version. Compare decoded values when rebuilding on another platform.

## Regenerate the physical experiment

Use a fresh working copy of the source and design files. The programs use C++20, zlib, Python 3.11 or later and standard Unix tools. The original mini used the research launcher with storage on its external research volume. On that system dispatch through turmite-job and keep new workspaces, scratch, archives and outputs there. Do not rerun in a completed evidence directory.

In the following commands the current directory is the unpacked package. Choose a previously unused scratch name. The two phases are explicitly separated. The complete experiment requires substantial CPU time. The original supervisors wait for more than 64 GiB free at landmark dispatch and check for more than 48 GiB at follow-up. These are operational reserves retained in the archived code. The measurement files themselves take much less space.

~~~sh
mkdir -p reproduce/bin reproduce/logs
cp -R data src reproduce/
cp REGISTRATION.md registered.utc PROTOCOL.sha256 panel.utc FROZEN.sha256 ENGINE.sha256 reproduce/
cd reproduce
c++ -O3 -std=c++20 src/walk.cpp -lz -o bin/walk
c++ -O3 -std=c++20 src/audit.cpp -lz -o bin/audit
c++ -O3 -std=c++20 src/test_strip.cpp -lz -o bin/test_strip
bin/test_strip "$(cat data/turns.txt)"
python3 src/run.py records bin/walk landmark > logs/landmark.log
python3 src/recheck.py records bin/audit landmark > logs/audit1.log
python3 src/collect.py records landmark
python3 src/freeze_scores.py
sleep 2
python3 src/follow.py records bin/walk > logs/follow.log
python3 src/recheck.py records bin/audit follow > logs/audit2.log
python3 src/collect.py records follow
python3 src/score.py
python3 src/exits.py
python3 src/exposure.py records
python3 src/history.py logs
python3 src/rivals.py
c++ -O3 -std=c++20 src/intervene.cpp -o bin/intervene
python3 src/interventions.py bin/intervene
python3 src/verify.py
~~~

For a human-readable export of one regenerated failure stream, run the example below. Move is the one-based first wrong turn. Negative one in edits denotes a reflected continuation that finite changes cannot sustain.

~~~sh
python3 src/ledger.py records/landmark/03-5.log.gz > 03-5-attempts.csv
~~~

An optional identity rebuild uses `python3 src/design.py /path/to/two-trillion` in the scratch copy with the earlier book at the linked revision. Plotting is separate from the checks. With Matplotlib and NumPy installed, run `python3 src/panel_figure.py` after score.py and `python3 src/rival_figure.py` after rivals.py. The [long-period note](long-period/README.md) has its own reproduction instructions.
