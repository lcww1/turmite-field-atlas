# Reproduce the triangle study

Use a new scratch directory with Python 3.11 or later, Bash, Lean 4.34.1 and its matching `leanchecker`. No Lake project or community library is required. The optional figure uses NumPy and Matplotlib. The optional native comparisons require a validated Golly bridge.

On the research Mac, use the external research workspace and the installed job launcher for every command. Declare the additional output location if it lies outside the workspace. The paths below are relative to this folder in a scratch copy. Preserve the supplied data and logs when regenerating evidence.

## Quick check without Lean

~~~sh
shasum -a 256 -c SHA256SUMS
python3 -B review.py generated-check
~~~

The [review script](review.py) regenerates the point and route declarations from blank, including the entire 500,195-move prefix. It checks all 87 Lean source hashes against the [manifest from the verified build](checks/all.sha256). It also reconstructs the four supplied seed files and confirms their uncompressed hashes and exact cell lists. Provide about 300 MiB for this check. Passing the hash test verifies reproducibility of the source declarations. The proof itself needs the kernel check below.

## Full kernel check

~~~sh
bash build.sh complete-build 2
cmp checks/all.sha256 complete-build/all.sha256
cmp queries.csv complete-build/queries.csv
cmp events.csv complete-build/events.csv
~~~

The last argument is the number of parallel workers for the independent prefix and bounded-region modules. The default is one. For two workers allow a few GiB of working memory and at least 1 GiB of free scratch space. A local two-worker run takes several minutes.

[build.sh](build.sh) uses a fresh directory, copies the source and asks [propose.py](propose.py) for the reference states and checkpoint proposals. [HexData.lean](HexData.lean) uses an elaborator to turn long strings into natural numerals. The correctness of the parser and the Python simulation is not a premise. Every generated boundary numeral, including the first blank board, must satisfy the kernel checks.

[check.py](check.py) compiles with one thread per process, then runs the matching kernel checker separately on each file. The core consists of 69 modules. [extra.sh](extra.sh) completes the exact queries and the prepared family. The final [87-module receipt](checks/verified.csv) gives elapsed build and replay seconds by module. Summing these times over parallel jobs does not give wall time. The public conclusions use only standard Lean axioms. The recorded audits include the [blank result](checks/Results.log), [clock law](checks/RecordLaw.log), [late observations](checks/Snapshots.log), [read bound](checks/Nines.log) [prepared family](checks/Family.log) and [common grid](checks/Shared.log).

The small generated theorem files are included in [generated](generated/). The large literal grid declarations are regenerated from the script on demand. The hashes in [all.sha256](checks/all.sha256) are relative to the complete build directory. Binary imports are regenerated locally.

## More exact clocks

To print candidate coordinates at other times, supply one or more integer move counts at least 580,451.

~~~sh
python3 -B query.py 580451 581101 1000000000000
~~~

To check additional samples in Lean, use the scratch build from the previous section. This replaces only generated files and receipts in that build.

~~~sh
bash extra.sh complete-build 580451 581101 1000000000000000000000000
~~~

The [locator](events.py) keeps all 28 standard samples and adds the requested clocks. It constructs a short list of extra reference points for the requested offsets. The kernel then verifies the new [sample statements](generated/Snapshots.lean) in the build. Every new declaration names its exact physical time, area, position, direction and four box edges.

The [query table](queries.csv) uses 0, 1, 2, 3 for north, east, south, west. The marker is the zero-based interval within the block. The piece is the reference offset of a finite segment. The copy number is zero for a fixed segment. The partial area counts new sites through the head at the requested offset within that copy. The [edge table](events.csv) records offsets from the block start, with `extra_start` and `extra_end` multiplied by the block index. To reconstruct the number of first departures at the start of an interval in block k, add `2991*k + 36*k*k + extra_departed*k` to `start_departed`. The head at that instant may still be fresh.

## Physical cross-checks

[The audit](audit.py) uses a sparse coordinate dictionary with headings indexed east, north, west, south. From blank it checks every box in blocks 4 through 14 against the event law and every first-departure count at the interval starts. It also checks all 20 historical records against the generated theorem statements and area and pose exports. [Audit output](checks/audit.log).

[history.csv](history.csv) contains the literal LLRLRRLLL rows of the earlier prefix study file `sweep/output/live-trace.csv.gz`. That source's compressed SHA-256 digest is `e57a9f3d9033b3c20f4b0ba0d8506ad69950280d254e1fb80e9aafe4409e6983`. It is used only as an external comparison. The proof requires no prior simulation files.

The [two earlier blank highway records](examples/earlier.csv) reproduce the first two data rows of the 16 December study ledger `sweep/plans/history.csv` (SHA-256 `7466635e84c1d4bc0dc44499c2b7468543fa9eb1f352331408455ba2fc844619`). These comparisons use existing results. The new kernel check is independent of them.

The [prepared-start guide](family/README.md) describes the additional controls using Golly 5.0 and the production CPU engine. Golly's length range excludes the literal nine-letter blank result.

## Figure

In a scratch copy with the checked event table, run `python3 -B figure.py`. The two panels show literal departure sites in blocks 0 and 60. In block k, departures at x at least 236 + 6k are blue and other departures are green. The grey sites are earlier history. The scales differ between panels. The graph at right uses the 18 edge clocks for block 4.

