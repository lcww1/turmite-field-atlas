# Reproducing the expanding-square follow-up

- [Results and prior observations](report.md)
- [Two-lap induction and the minimum seed for a prescribed path](PROOF.md)
- [Nine controls and the four-path lower bound](controls/README.md)

This standalone bundle uses Python's standard library, C++17 and Bash. It was checked with Python 3.13.12 and Apple Clang 21. The dynamical argument combines finite computations with a written proof. The optional Lean checks cover only the strip geometry.

## Checks from the bundle

Run these commands from this directory with a fresh output path. The default replays both sets of finite certificates from blank and checks the stored data, including the compressed one-billion-move extent record. Use a normal Python interpreter with assertions enabled.

```sh
bash rebuild.sh /path/to/new-check
```

Two optional modes are available.

- `bash rebuild.sh /path/to/new-main --main-only` skips the separate nine-template comparison.
- `bash rebuild.sh /path/to/new-full --billion` additionally regenerates the direct billion-move replay and compares the extent log and samples byte for byte. That replay allocates a 17,408 × 17,408 byte plane and aborts if the head leaves it.

The default runs the [C++ checker](cert.cpp), compares its positive and negative outcomes with [cert.log](cert.log), and uses [verify.py](verify.py) to check file hashes and the independent Python calculation. The control comparison runs [test.cpp](controls/test.cpp), then [controls/verify.py](controls/verify.py). No internet connection, Golly installation or external data is required for these checks. [SHA256SUMS](SHA256SUMS) covers all other bundled files.

## Queries and data conventions

```sh
python3 proof.py 17582860 100000000 1000000000000 2000000000000
python3 seedproof.py /path/to/new-seeds
python3 controls/series.py /path/to/new-controls
```

[proof.py](proof.py) simulates from blank to the proof entrance, verifies a two-lap block and answers any integer clock at or after 17,582,860 by locating a block and a move in its expanded trace. The earlier samples at one and ten million are also supported. With no arguments the script reproduces [queries.csv](queries.csv) on standard output and writes seed checks to standard error. Its `read` column gives the raw count at the current head before the next move from the entrance onward.

- [samples.csv](samples.csv) and [events.csv.gz](events.csv.gz) come from [profile.cpp](profile.cpp). The latter records all 31,348 box expansions. The last column is the greatest distance of a departure from the current box boundary since the preceding expansion.
- [family.samples](family.samples) contains six direct comparison rows supplied by the family study. The first eleven columns are t, visited area, width, height, x, y, heading, west, east, south and north. The last three are storage counters excluded from the calculation.
- [seedproof.py](seedproof.py) generates the four JSON states, [site audit](seeds/support.csv) and [history comparison](seeds/history.csv). The JSON head is [x, y, heading, internal state] with internal state 1. Cells are [x, y, colour] sorted by y then x. An initial colour carries no visited history. A clock counts complete physical moves. Heading 0 means north, 1 east, 2 south and 3 west.
- [controls/series.py](controls/series.py) checks all nine traces and writes [their statistics](controls/output/series.csv) and eight example seeds. The three `x8` columns give eight times the limits of the counts of sites with exactly two, three and five local departures, divided by the square root of time.

## Optional independent tools

With Lean 4.34.1 and the standard library, run `lean -j1 StripGeometry.lean` and compare [lean.log](lean.log). This does not check the walker, finite input, traces or dynamical induction.

For the independent short-word comparisons, the frozen RuleLoader bridge used Golly 5.0 and TurmiteCore commit `6ad665468715c47fcc693e4e8adc3d963a3b100f`. See [component hashes](bridge-hashes.txt). The optional programs [golly.py](golly.py) and [controls/transfer.py](controls/transfer.py) require the original bridge and its compiled CPU oracle. Set `BRIDGE` to the bridge root and pass each a fresh output directory. The bridge and binaries are separate dependencies. Each comparison uses the exact step, literal target word, position, heading and all nonzero colours. No alignment transform is fitted.

The four main seeds matched at 25 clocks each, including local time 5,784. The eight additional seeds matched at nine clocks each through four complete two-lap blocks. The default Python checks reconstruct every recorded full-state digest in [matched.csv](matched.csv) and [controls/matches.csv](controls/matches.csv). This verifies the stored comparisons without rerunning the external engines. The bridge accepts words of length one through eight. It was used only on `LRLL` and `LRLLL`. **Golly endpoint history was not measured.** The exact visited counts come from the independent position traces and induction.

[controls/coverage.py](controls/coverage.py) is only needed to rebuild the prior source extracts. Run it in an empty directory with `D` set to the [Field Atlas short-sweep directory](https://github.com/lcww1/turmite-field-atlas/tree/601b674e8d8c0b4d5d5c088b4eb677d3370e87f5/data/short-sweep), `HIGHWAY` to the [Highway Atlas root](https://github.com/lcww1/turmite-highway-atlas/tree/d777db3ba801089c8569ac8eb30ad8950f8ba64f) and `TIM` to the [turmite-autoresearch root](https://github.com/timClicks/turmite-autoresearch/tree/e56a649706e0209c734ec5cc7a9ae3b0a064cba2), using local checkouts of those commits. It writes `compatible.csv` and `samples.csv`, which can be compared with the corresponding files under `controls/`.
