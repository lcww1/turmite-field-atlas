# Reproduction and file guide

[Findings](README.md) · [Mathematical method](METHOD.md)

Use a working copy with Python 3.11 or later and assertions enabled. The stored data checks use only the standard library. Use fresh output paths in the commands below. All example paths are relative to this directory. Run in a workspace appropriate for research data and scratch files.

## Verify the released files

```sh
shasum -a 256 -c SHA256SUMS
python3 -B audit.py
```

[audit.py](audit.py) verifies both prospective manifests, recomputes both CSV scores from the saved records, regenerates all derived Lean files in memory for equality checks, and runs [verify.py](verify.py). This includes the new integer lower bound, the initial exact counts, ranks, finite-seed matches and selected physical examples. The period counts use independent forward and backward recurrences. Match ranks in [matches.csv](data/matches.csv) refer to their indicated construction, with zero denoting the first choice. The `orders` column is the size of that construction at this period. A larger family can contain the same order under a different rank.

For independent blank replay use a C++17 compiler in a 64-bit environment. The following command runs those checks as well as the Python ones.

```sh
python3 -B audit.py --scalar ../route-scalar
```

The [recorded run](audit.log) rebuilt all 133 positive certificates byte for byte, including three older inputs and the 130 fresh cases. Its total of 659,957,056 steps counts the screen clocks before the extra one-period checks. The C++ checker reserves a 4 GiB zero-initialised array and touches only the visited part. It requires no compression library. The independently validated Golly bridge supports rule lengths one to eight. The 18–20 letter starts here exceed that range.

## Rebuild the Lean proofs

The three independent directories use Lean 4.34.1 with its standard library and `leanchecker`. Each script creates its own fresh output directory, builds the modules in dependency order, then replays all modules through the kernel. No Lake checkout is needed with the toolchain already installed.

```sh
(cd lean && bash check.sh ../../route-two-build)
(cd fourlean && bash check.sh ../../route-four-build)
(cd longlean && bash check.sh ../../route-long-build)
```

| Directory | Main results | Receipt |
|---|---|---|
| [lean](lean/) | Counter graphs, selected numerical lower bounds, the two-lane switches and both eventual period spectra | [38 modules](lean/check.log) |
| [fourlean](fourlean/) | $1104+80n$, including 64 orders at 1,584 | [9 modules](fourlean/check.log) |
| [longlean](longlean/) | $1916+80n$, including 16 orders at 2,236 | [9 modules](longlean/check.log) |

Each receipt prints axiom dependencies for the main results. The proof terms use only standard Lean axioms. The generators translate explicit rows, edges and dynamic-programming witnesses into statements and proof terms. Lean checks the resulting statements without trusting the generators. The association of a particular observed word with a particular path uses the executable checker. The infinite weighted lower bound in [gain.py](gain.py) also remains outside Lean.

## Generate individual prepared boards

```sh
python3 -B routes.py LLRLRRLLLRLLLRRLLR 424 --rank 365 --save ../example424.json
python3 -B routes.py LLRLRRLLLRLLLLLLRL 552 --rank 41 --save ../example552.json
python3 -B routes.py LLRLRRLLLRLLLLLRRL 908 --rank 3454229 --save ../example908.json
python3 -B layouts.py --period 996 --rank 0 --save ../example996.json
python3 -B gain.py --period 6000 --rank 12 --save ../example6000.json
python3 -B forty.py --word LLRLRRLLLRLLLLLRRLL --period 1092 --rank 3828395 --save ../example1092.json
python3 -B four.py --n 6 --rank 47 --save ../example1584.json
python3 -B stretch.py --family 588 --n 5 --rank 18 --save ../example588.json
python3 -B stretch.py --family 2236 --n 4 --rank 15 --save ../example2236.json
```

The `routes.py` command chooses among the first prospective graphs. `layouts.py` selects from one of the 32 repeated layouts. `gain.py` selects from the weighted subset, which can be empty below 5,724. `stretch.py` takes the observed period as a family identifier and the index $n$ in that family. For example the 588 family at `--n 12` produces a period of 868. The zero-based ranks in different commands need not agree.

Each [JSON file](seeds/) stores the literal rule and period, a north-facing head `[0,0,0]`, the travelling displacement, finite nonzero cells `[x,y,colour]`, the turn string and the old-colour list. East is positive $x$ and north is positive $y$. All omitted cells start at zero. The cut is counted from the certificate's observation clock, independent of its earliest position or colour repetition clock. Drift in the match CSV is the observed blank direction.

The chart requires Matplotlib. The command `python3 -B figure.py` regenerates [periods.png](periods.png) from [the counts](data/counts.csv) in a working copy.

## Raw starts and forward certificates

The [first manifest](protocol.sha256) fixes the original plan and input snapshot. The [second](next.sha256) additionally includes the retrospective additions to the first recogniser and the 19-letter proofs used by them. Each local UTC record indicates ordering of analysis and runs. There is no independent time authority.

The saved physical logs are in [tests](tests/) and [twenty/tests](twenty/tests/). Each `read` line records physical time, distinct visited sites, box width and height, head position, heading and box extrema. A `test` line records the last clock, longer-probe value, guard flag and either the highway parameters or `none`. The `.wide` files include the exact earlier guard clock as an additional read. The logs test the same pose, footprint count and box there. They do not store the full board at that join.

The screen takes a non-mutating look ahead through $3\times65,536$ headings and tests candidate translation on forward rays. At an unresolved stop, a longer probe examines $3\times2,097,152$ headings. Its absence of a short period is a finite observation. The schedule checks one million moves, ten million, then multiples of 100 million through four billion. Coordinate guards stop a walk before it can leave its allocated field. The footprint limit at checkpoints is 900 million sites.

A [scalar proof](source/longer_certificate.cpp) recomputes the entire blank prefix. It checks the endpoint and equality of pre-period and translated post-period colour and ever-departed state along **every** forward ray through the period support. Beyond the visited and period boxes both fields are virgin. Thus by induction the ant repeats the observed decisions and old read colours under translation forever. Proper divisor tests on the chronological directions exclude a shorter positional period.

A `.proof` file has five lines.

1. Literal rule, observation clock, period, displacement, area, head coordinates, heading and four box extrema.
2. Earliest position, pose, old-read and old-read-with-virgin-flag agreement clocks for this translation, followed by the number of ray comparisons.
3. Turns at departures from the observation clock through one period.
4. Old colours on those departures in base 36, one character per site visit.
5. Novelty flags for the *arrivals* on the next $P$ moves, including the last arrival.

## Optional full blank rerun

The following substantial simulation is separate from the checks above. The supplied build commands target Apple Silicon, Clang, zlib and Homebrew zstd. The wider grid reserves 16 GiB of virtual address space for one walk, using demand allocation. Use an otherwise empty scratch destination and leave the evidence tree untouched.

```sh
mkdir ../new-route-run
cp *.py *.md *.utc *.sha256 build.sh ../new-route-run/
cp -R inputs source ../new-route-run/
(
  cd ../new-route-run
  mkdir tests twenty
  bash build.sh
  python3 -B survey.py --run
  python3 -B wider.py
  python3 -B new20.py --run
  python3 -B wider20.py
)
cmp fresh.csv ../new-route-run/fresh.csv
cmp twenty/fresh20.csv ../new-route-run/twenty/fresh20.csv
diff -r tests ../new-route-run/tests
diff -r twenty/tests ../new-route-run/twenty/tests
```

The principal inputs come from the previous 16 December studies. The three observation files match `sweep/output/longer`. The 82 interface entries and 157 edges in `inputs/bank.json` are a JSON snapshot of `chart` and `entries` in `construction/lean/generate_network.py`. These values were checked against the prior scripts. The row and route proofs build on that study's Lean development. The scanner uses the previous grid, parallel stepping, depth and probe sources, with the length checks in the trial and scalar certificate drivers adapted to this comparison. All inputs required for verification are included here.

