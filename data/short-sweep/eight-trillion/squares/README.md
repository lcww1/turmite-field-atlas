# Reproducing the three-phase study

- [Results, evidence and limits](report.md)
- [The cubic approach from blank](affine/PROOF.md)
- [The two-coordinate strip induction and finite seeds](INDUCTION.md)
- [Distinguishing and matching infinite paths](COMPARISON.md)
- [Numerical evidence](data/) and [example seeds](seeds/)

The bundle is standalone apart from the explicitly optional external-engine rerun. Each script uses a fresh scratch directory. Keep the source directory intact for the integrity checks. Use Python 3.10 or newer with assertions enabled, Bash and a C++17 compiler for the full numerical run. The Lean modules need only Lean 4.34.1 with its standard library. Tests here used Python 3.13.12, Apple Clang 21 and native Lean 4.34.1 on Apple silicon.

## Suggested checks

From this directory, give a different, nonexistent output directory to each invocation.

~~~sh
bash rebuild.sh /path/to/quick quick
bash formal.sh /path/to/formal
bash rebuild.sh /path/to/full full
~~~

- **quick** uses only Python, Bash and ordinary shell utilities. It regenerates the packet schedule, checks both independent arithmetic verifiers, checks the small direct cases, repeats the earlier six-letter rim calculation and reconstructs the stored certificates, marker comparisons and short-rule state digests. The six-letter check makes the peak memory about 1 GiB.
- **formal.sh** checks all proof modules serially, reports the axiom dependencies and writes compiled files and `lean.log` to the scratch directory. It verifies the infinite seed families and the shifted checkpoint laws. It runs no simulation from a long blank ancestry.
- **full** adds the primary replays, including the complete raw boards at three entrances, the packet stress checks in two native implementations, and regeneration of four Lean input modules byte for byte.
- **panel** adds fresh blank replays of all 83 selected trajectories using the right-turn engine on the family cases. It compares full raw-board hashes and every saved byte of the exterior bands.
- **literal** adds the same panel using individual moves, including the 33,934,087,648-move comparison at n = 24. The earlier short controls in both panel modes use ordinary Python moves.

The longest three finite stops are separate. To rerun them after a full build, use `python3 -B budget.py /path/to/full`. This replays up to the recorded numbers of right turns and can be time-consuming. The quick check only verifies consistency of the stored stops and the bounds obtained from neighbouring observations.

To query the sixteen-letter certificate at any integer clock at least 124,255,940, run for example

~~~sh
python3 -B primary.py 124255940 1000000000 1000000000000
~~~

The [manifest](SHA256SUMS) covers every other file in the bundle and is checked by `verify.py`. Ordinary Python bytecode caches created later are outside the manifest.

## What is checked in Lean?

The formal model has integer square-lattice coordinates, one label per site and a single head. A step reads the old label, computes the turned heading and the next label, writes at the departure site and advances one unit. In the physical model the label is increased modulo the target word length. True means right. The path comparison is weaker than a fixed isometry in the sense that independent signs are permitted on individual pairwise coordinate differences. Excluding this more permissive relation excludes all fixed rotations, reflections and translations.

| Module | Main role |
|---|---|
| [StripGeometry](StripGeometry.lean) | Original equal-axis plans, from the [public module](https://github.com/lcww1/turmite-lean/blob/6254776975736038c92a657c4c858a9938028877/TurmiteLean/Highways/GrowingStrips/StripGeometry.lean) |
| [StretchGeometry](StretchGeometry.lean) | Independent horizontal and vertical expansion, injectivity, composition and exact transport of exteriors |
| [Motion](Motion.lean), [Copies](Copies.lean), [Section](Section.lean) | Exact finite moves, local writes, repeated translated segments and checking their joins |
| [Block](Block.lean) | `Checked.transport`, `Certificate.block`, `iterate`, `prepared` and `from_seed` |
| [Bounds](Bounds.lean), [Infinite](Infinite.lean), [Frontiers](Frontiers.lean) | Bounds after arbitrary finite prefixes, pairwise separation, unbounded opposite frontiers and eventual escape from fixed boxes |
| [Palette](Palette.lean) | Projection to a physical cyclic palette |
| [Packed](Packed.lean), [Finite](Finite.lean), [Rows](Rows.lean) | Soundness of the finite packet of sites, packed digit updates and the executable segment and closure checks |
| [Small](Small.lean), [East](East.lean), [Twelve](Twelve.lean), [Sixteen](Sixteen.lean) | Four concrete templates with respectively 556, 980, 2,828 and 2,012 physical moves |
| [Main](Main.lean) | `StripMotion.Many`, proved for both prefix classes and the two square phases at all n ≥ 10, with heads at the origin facing north |
| [Checkpoints](Checkpoints.lean) | Exact repeated join clocks and poses from the specified finite-band conditions |

[make_formal.py](make_formal.py) writes the concrete data. The kernel recomputes each segment and checks the legality of every read and every closure comparison using `decide +kernel`. The generator is outside the trusted proof. The large blank-start approaches, the cubic argument, exact visited-area formulas, numerical path comparison and the particular six-letter rim remain computational checks or written arguments. This bundle does not claim a compiled proof of the whole blank sweep.

## Source data and conventions

- [prediction.md](prediction.md) was closed separately before the new primary walk. Its SHA-256 is `2bbcdae2cd251f60b10d1a5edefc91bef73b4c7276b1da3261efb710e81d3ad8`.
- [trace.cpp](trace.cpp) uses sparse 128 × 128 tiles and unwrapped departure counts. [replay.py](replay.py) is a separate dictionary-based move-by-move implementation. [jump.cpp](jump.cpp) finds the earliest right turn among the four cells of a hypothetical all-left loop, and accounts for the intervening complete loops in one operation. It switches to individual moves near the north target. Neither native program wraps coordinates. Memory or coordinate stops cannot supply a certificate.
- [Primary samples](data/primary-samples.csv) and [extent changes](data/primary-extents.csv) give time, area, head and heading, box extrema, number and last time of positive returns to the origin, the preceding raw read, maximum read since the last extent change and maximum raw read through the current time. At an extent change the sample stream resets its running maximum after the extent record. Headings 0, 1, 2, 3 mean north, east, south, west.
- [primary-start.gz](data/primary-start.gz) stores x, y and unwrapped departures at each old departure site at y = 32. [before.csv](data/before.csv) stores the analogous earlier y = 30 control. [primary-lap.csv](data/primary-lap.csv) includes the terminal arrival represented at elapsed 2,012. Its `raw` field is the count at the current head before its next departure. [primary-parts.csv](data/primary-parts.csv) charges discoveries to the section containing the arrived site, with the final head included in the last corner.
- [entrances.csv](data/entrances.csv) gives the per-template offsets and sizes in the decompressed [bands.gz](data/bands.gz). Each band is stored in increasing y, then x, as one raw byte per site in the visited box enlarged by two, skipping the rectangle inset by the listed distance. Full raw-board digests cover all positive departure counts, sorted by x then y, as decimal `x,y,count` records with a line feed. In this table p = 0 denotes a control outside the three-phase sample.
- [certify.py](certify.py) checks the reference dynamics from the stored band, including visit flags. [stretch.py](stretch.py) constructs the projected seeds and replays the lifted paths. [tails.py](tails.py) compares the infinite forward paths. [half.py](half.py) uses [six.rim.gz](data/six.rim.gz), the [early archived six-letter band](https://github.com/lcww1/turmite-field-atlas/blob/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion/squares/early-18749.rim.gz). This stores 0 for virgin, 1 + colour for visited. For the fresh comparison only the entrance head flag is cleared at the first north arrival, so both the initial and terminal head use the same no-prior-departure convention.
- The [affine checks](affine/PROOF.md) need only integer arithmetic and the supplied finite [schedule](affine/schedule.json). The alternative quotient audit represents unit grid positions by exactly representable Gaussian integers in complex coordinates. All count, parameter, timing and threshold operations are integers.

## Optional Golly checks

The [twelve finite seeds](seeds/) are ordinary `turmite-golly-state-v1` states. Cells contain x, y and colour. The head contains x, y, heading and internal state 1. They retain the physical entrance coordinates with a local clock reset to zero. Translating both the head and cells to the origin gives an equivalent state. The two bivariate offsets in a filename are the initial horizontal and vertical stretches.

[example.py](example.py) recorded [156 full-state hashes](seeds/states.csv) by comparing three computations. These used the local Python simulation, the frozen TurmiteCore bridge from commit `6ad665468715c47fcc693e4e8adc3d963a3b100f`, and Golly 5.0 RuleLoader. Component hashes are in [components.txt](seeds/components.txt). Each case has 13 exact states including the initial and terminal clocks, through four double laps. Ordinary checks reconstruct the hashes without rerunning the external engines. The [visited totals](seeds/history.csv) come from position histories. No Golly endpoint history is inferred.

A fresh external rerun needs the separate working bridge with its compiled CPU oracle and [Golly 5.0](https://sourceforge.net/projects/golly/files/golly/golly-5.0/). Use a private working copy of the bridge since missing rule tables are generated there. Set `BRIDGE` to that root. After a full build, choose a fresh scratch directory and run the following from the bundle, replacing `scratch` with the chosen directory.

~~~sh
mkdir scratch
/path/to/full/trace LRLLLLLLLLLLLLRL 32 1000000000 scratch/clock save
/path/to/full/trace LLRLLLLLLLLLLLLR 128 1000000000 scratch/east save
python3 -B example.py scratch/clock scratch/east scratch/seeds scratch/engine
~~~

The sixteen-letter words are used only to derive the entrance tables. All Golly runs use the literal short targets `LRLL`, `LRLLL` or `LLRLLL`.
