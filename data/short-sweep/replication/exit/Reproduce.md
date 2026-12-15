# Verify the LRRLRLLR exit

[Result and proof](README.md) · [Earliest projection](entrance.json) · [Full period](cycle.csv)

Use Python 3.10 or newer with assertions enabled. Work in this folder. For commands that write files, choose a separate writable scratch directory. On a managed machine, run these commands with the local research launcher and the declared external workspace and outputs.

## Portable checks

```sh
python3 -B verify.py entrance.json
python3 -B check_package.py scratch-reduced
```

The first command needs only [verify.py](verify.py) and [entrance.json](entrance.json). It checks the local start, exact last failures, infinite forward continuation, primitive period, drift, drawing shift, novelty schedule and conditional area calculation. [Expected output](validation.log)

The second command uses only the supplied data and Python standard library. It requires a nonexistent scratch directory. It additionally checks both ways of computing the visited counts, verifies the beginning and end of the 3,556,603-move reduced interval, replays every old code in between and compares regenerated files. The compressed interval and corner are lossless. [approach.zlib](approach.zlib) contains one old code per departure, starting at 3,623,949,267,461 and ending immediately before detection. [corner.zlib](corner.zlib) contains row-major detection codes ordered by increasing y then x, with inclusive limits in [detection.json](detection.json).

All CSV clocks are physical moves completed before the indicated departure. [cycle.csv](cycle.csv) uses phase zero at the **first full event**. [detected-cycle.csv](detected-cycle.csv), [least-period.csv](least-period.csv) and the interval tables use phase zero at **detection**, 2,251 periods and 21 steps later. The two tables consequently give different phases for the same horizon. The independently computed positions, headings, reads and visited areas agree. In [phase-counts.csv](phase-counts.csv), `old_departures` is the support after three complete periods, the conservative stability threshold used for the proof. The simpler formula in the report also checks the individual novelty flags during those initial periods.

## Verify against the two full checkpoint files

The two large checkpoints are retained separately. Set `BEFORE` and `AFTER` to the Zstandard block files from [block 18](LRRLRLLR-18.txt) and [block 19](LRRLRLLR-19.txt), respectively. The last line of each of those records gives the expected SHA-256 of the corresponding input. The raw inputs require about 490 MB together. The C++ program uses a dense working rectangle of approximately 1.56 GB and checks bounds throughout. Its output includes the final 2²⁵ old codes in scratch. The run requires C++17, zlib and libzstd. Supply the local include and library directories using the normal compiler flags if needed.

```sh
mkdir scratch-full
shasum -a 256 "$BEFORE" "$AFTER"
c++ -O3 -std=c++17 -I/opt/homebrew/include replay.cpp -L/opt/homebrew/lib -lzstd -lz -o scratch-full/replay
scratch-full/replay "$BEFORE" "$AFTER" scratch-full/tail.bin
python3 -B project.py "$AFTER" scratch-full
python3 -B future.py scratch-full scratch-full
python3 -B onsets.py scratch-full scratch-full/tail.bin scratch-full
python3 -B verify.py scratch-full/entrance.json scratch-full
cmp entrance.json scratch-full/entrance.json
cmp cycle.csv scratch-full/cycle.csv
cmp area.csv scratch-full/area.csv
```

[project.py](project.py) uses Python ctypes with the installed libzstd. If the library is outside the search path, set `LIBZSTD` to the file. It parses the detection state independently of the C++ replay. [future.py](future.py) makes the unlimited forward comparison at detection and the inclusive interval counts. [onsets.py](onsets.py) backs up through the final physical codes until the last position disagreement, then checks every intervening visit and constructs the compact entrance projection.

The checkpoint reader expects the original little-endian SW12-1 encoding. The state header contains two 64-bit counters and seven 32-bit integers followed by four padding bytes. The sample byte length and block sizes are unsigned 64-bit. Frames encode at most 64 full rows. The trailing CRC32 covers the entire preceding file.

## Optional prior context and Golly checks

With `ATLAS` set to a local repository containing the pinned Highway Atlas commit, the following re-extracts the four reference tables and their hashes. `BRIDGE` denotes the frozen Turmite Golly workspace on a Mac with Golly 5.0 available.

```sh
python3 -B context.py "$ATLAS" scratch-full
cmp prior.json scratch-full/prior.json
python3 -B golly.py "$BRIDGE" scratch-full/bridge scratch-full
cmp golly.csv scratch-full/golly.csv
```

The bridge helper copies source to fresh scratch and verifies the source and binary hashes. It runs the native RuleLoader with the original literal word, actual coordinates, exact absolute clock and unchanged orientation. The finite projected state begins at 3,623,949,267,461. Its ten observed endpoints include clock zero relative to this checkpoint, the position onset, the full-event onset, each one-period comparison, and later returns. The last covers eleven periods past the full event. The comparison is of complete projected states. Golly's cumulative visited area is not measured.

