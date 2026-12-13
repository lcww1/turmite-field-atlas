# Checking the square study

Read [the results](report.md) and [the induction](PROOF.md). This local review did not change the public sites. The six-letter input uses LRRRLR in its literal order. The previous eight-letter result is credited to the [Field Atlas study](https://github.com/lcww1/turmite-field-atlas/tree/601b674e8d8c0b4d5d5c088b4eb677d3370e87f5/data/short-sweep/trillion/square). The comparison target is the [eleven-letter formal certificate](https://github.com/lcww1/turmite-lean/tree/3f87fc8d87abc4e61f92ad000ad06677f0f7da45/TurmiteLean/Highways/SquareCircuit).

## Fast checks from the supplied data

Use a fresh writable workspace and unoptimised Python 3.11 or later on a 64-bit system. No third-party package is needed for these commands.

~~~sh
python3 verify.py
python3 check6.py 137220849664 1000000000000 2000000000000
~~~

The first command validates the file hashes, redoes the finite two-lap check, compares the continuation with later direct records, checks the finite Golly witness hashes and makes a short blank replay of the eleven-letter reference through 65 northern and southern clocks. The second gives exact six-letter area, pose, read, extents and block index. It accepts integer times from 120843081688 onwards. The query follows a table computed afresh from the entrance. Within a block it jumps over all completed strip copies arithmetically, then uses the requested phase of the active segment. The discovery count includes the current arrival. All box changes lie in corner segments.

For a separate C++17 check of all three examples, run the following with a new output directory. It starts the 64-circuit continuation at the supplied late rim, applies the closure test at the earlier and later six-letter entrances, reruns the eight-letter certificate from its public rim, checks the eleven-letter control from blank and runs rejection controls.

~~~sh
bash rebuild.sh quick
~~~

To reconstruct the earlier six-letter and eight-letter rims independently **from blank**, the optional command below performs over 135 billion physical moves. It also checks the preceding six-letter trace. Allow approximately 2 GB of working memory for the larger entrance and use another new directory. The C++ program stops rather than allowing an allocation-boundary crossing. No private checkpoint is needed for the proofs. On the research mini invoke the above checks through the local job launcher, in a dedicated external research workspace.

~~~sh
bash rebuild.sh blank-check --blank
~~~

The numerical implication from the entrance rims to the infinite continuation depends on the finite checker, its implementation and the written induction. Only the optional blank check independently connects both stored rims to blank starts. The original long run also compared native checkpoints directly.

## Geometry and the formal reference

`lean StripGeometry.lean` uses Lean 4.34.1 with its standard library. The source includes the three plans. It checks composition of successive expansions, transport of exteriors and existence of a unique preimage covering every site outside the enlarged hole. Geometry is only one part of the proof. The movement inside a block, future comparisons and incidence of visits are established computationally and with the [written argument](PROOF.md). See [kernel dependencies](geometry.log). The existing eleven-letter theorem was inspected separately using `Reference.lean` against a built checkout at commit `3f87fc8d87abc4e61f92ad000ad06677f0f7da45`. Its imported theorem dependencies are recorded in [reference.log](reference.log). These commands neither rebuild the entire original library nor formalise the large blank prefixes.

## Evidence guide

- [protocol.md](protocol.md) records the exploratory plan. The record is a dated local log. Candidate times and cuts were chosen after inspecting data.
- [early-18749.rim.gz](early-18749.rim.gz) contains 160 layers inside the entrance box, scanned south to north and west to east, omitting the central rectangle. Values are zero for virgin and 1+c for visited colour c. [entrance.cpp](entrance.cpp) generates it from blank. The number −18749 labels this earlier phase relative to the later replay entrance in two-lap units. The public query numbers it zero.
- [checkpoint.rim.gz](checkpoint.rim.gz) gives 192 layers at move 137220849664, obtained from the original native checkpoint. [record.cpp](record.cpp) rejects any read beyond the retained band and records all extent changes during the lead-in plus 64 complete laps. [moves.csv](moves.csv) records maximum depth so far within the current circuit, reset at each north extension. [laps.csv](laps.csv) uses row 0 for the end of the lead-in. Its duration and gain fields begin on row 1.
- [six.csv.gz](six.csv.gz) contains the direct samples, including one-million-move samples over 100–125 billion, the old archive clocks and the full native checkpoint clock. The stored headings use 0,1,2,3 for north,east,south,west. Origin returns exclude time zero. [heartbeats.csv](heartbeats.csv) resolves rounded progress labels to multiples of 2³⁰ moves. The archived display counter is signed modulo 2³². The raw area and all poses and extents are retained. [witnesses.py](witnesses.py) performs the overlap checks.
- [phase-search.csv.gz](phase-search.csv.gz) compares 2,901 extrapolated northern clocks to forward motion from the 100-billion checkpoint. Its return counts are local to that continuation. A successful row matches all extents, pose and area. These exploratory observations only select a starting phase. Certifying that phase additionally requires the complete future checks.
- [north-changes.csv](north-changes.csv) captures the north-side extensions near the adopted start. [backward-control.csv](backward-control.csv) shows the start and final disagreement window for the contracted trace. [traceback.py](traceback.py) drops the eight strip passages of the reference block, moves corner segments inward two cells on each axis and compares the shortened block, beginning at the predicted clock, with recorded motion from blank. The hypothetical block starts with its head already counted. The four-cell cuts map to zero copies when extrapolating back one block. That extrapolation is a falsification test, outside the induction.
- [proof8.bin.gz](proof8.bin.gz) is an unchanged copy of the Field Atlas eight-letter rim. Its separate encoding uses zero for virgin and 8+c for visited. [closures.log](closures.log) records successful finite checks. [rejections.log](rejections.log) tests one-lap blocks, central cuts and a deliberately erased visit bit. [band.hpp](band.hpp) is a checked compact band implementation. The Python verifier uses independent rectangular coordinate indexing.
- [probes.cpp](probes.cpp) extracts 2049 records per window including the initial sample. [golly.py](golly.py) uses the independent Turmite Golly bridge. Initialise its BRIDGE environment variable to a disposable bridge root with the pinned CPU build, rule and Golly 5.0. From the quick-check output directory, run it with a fresh directory followed by the cases `opening entrance interior lap64`. The bridge compares complete decoded states against the expected finite seed evolution. [Recorded hashes](golly/) and the seeds permit cross-checking these values locally. This dependency is needed only to rerun the external engines. No Golly coverage is claimed for the eleven-letter control. The first local depth probe had a buffer reset error, fixed before release. The rebuilt native probes now have to match every one of the 8,196 saved-seed and analytic trajectory samples. The optional [older_golly.py](older_golly.py) rechecks the previous atlas’s four other finite restrictions from the published seed hashes, original eight-letter rim and three highway period tables. It reads D as defined below, with no external engines needed.

## Rechecking the historical overlap

The [overlap audit](historical.log) records 139,044 matched historical clocks, including 59 recorded positions for the eight-letter case. The 139,048 input rows also contain four extra clocks used for validation. For the 59 positions only x and y were recorded. The separate [five query controls](eight-checkpoints.csv) compare headings as well as position, area and extents.

The optional historical checks read two private, immutable TurmiteCore TMK1 checkpoints identified in [native-hashes.txt](native-hashes.txt), the LRRRLR hunt log, and the [pinned short-sweep data](https://github.com/lcww1/turmite-field-atlas/tree/601b674e8d8c0b4d5d5c088b4eb677d3370e87f5/data/short-sweep). Use the usual external job launcher and fresh directories. Set D to that data/short-sweep folder, H to the directory containing LRRRLR, and SRC to this extracted package.

~~~sh
python3 "$SRC/clocks.py"
python3 "$SRC/anchors.py"
c++ -O3 -std=c++17 "$SRC/blank.cpp" -o blank
./blank LRRRLR "$H/LRRRLR/archive/checkpoint-100008984576.bin" "$H/LRRRLR/checkpoint.bin" < six.txt > six.csv
./blank LRRRRLLR < eight.txt > eight.csv
python3 "$SRC/witnesses.py"
~~~

These are long CPU runs. Use a little-endian 64-bit system with working memory for the dense planes, up to about 9 GB for the six-letter case. The native comparison checks rule, exact step, pose, visits, colours, area, extents, symbol counts, tile ordering and the original FNV checksum. A separate NumPy reader, [native.py](native.py), extracts the outer layers of the final checkpoint after SHA-256 verification. To rerun the exploratory timing search, compile [early.cpp](early.cpp) next to blank.cpp and run with the 100-billion checkpoint as its argument. Its return count is local to the continued interval. The final lifetime count comes from the independent blank runs.
