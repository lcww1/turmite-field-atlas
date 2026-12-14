# Turmite sweep • Four follow-up studies

13–14 December 2026

Open **Turmite-sweep-findings.html** for the self-contained report, figures, highway construction and 22 selectable boundary histories. Its findings distinguish blank-start proofs, finite-seed constructions, finite censuses and prediction tests. T means a trillion physical moves. No web connection is required to use the report.

## Evidence by question

| Question | Start here | Additional evidence |
| --- | --- | --- |
| Three backgrounds of one cyclic word | [Numerical study and path classes](squares/report.md) | [First divergence and 52-site plateau](theory/README.md), [cubic entrance clock](cubic/README.md), [12-letter proof](twelve/README.md), [16-letter proof](sixteen/README.md) |
| Entry into a 272-turn highway | [Prospective study](entry/report.md) and [individual witnesses](entry/exits.md) | [Interventions](entry/examples/README.md), [long route](entry/long-period/README.md), [transfers](competitor/README.md), [infinite highway family](highway/README.md) |
| Waiting times and two minority turns | [Census and crossing tests](census/report.md) | [All 115 phases](census/derived/census.csv), [separate replication](census/replication/PLAN.md), [one-trillion comparison](census/followup/endpoints.csv), [eight-move detour](census/followup/MECHANISM.md) |
| Two more doublings | [Protocol](depth/freeze/PLAN.md) and [measurement guide](depth/analysis/README.md) | [Every endpoint](depth/analysis/tables/endpoint.csv), [forecasts](depth/freeze/predictions.csv), [scores](depth/analysis/tables/scores.csv), [paired differences](depth/analysis/tables/stats.csv) and [decision](depth/analysis/tables/decision.csv) |

The square studies are supplied in the order they were completed. The three later Lean supplements in cubic, twelve and sixteen supersede the earlier descriptions of computational proof status in squares. The first two clock laws and the highway theorem each have their own Lean project in theory and highway. The 16-letter bundle documents a diagnostic that originally rejected an axiom-free proof because it expected a list of dependencies. The corrected matcher and the same proof were tested together in a second complete replay. The large six-letter square witness was rechecked numerically on its published rim. Its long approach from blank is outside this proof claim.

The [separate replication plan](depth/analysis/reserve/README.md) includes 69 checked input hashes and forecasts based only on 2T observations. None of those 69 words was advanced here.

## Portable verification

Use a writable extraction, Python 3.11 or later with NumPy, Bash and unmodified source files. Run from this directory.

~~~sh
python3 -B verify.py
~~~

This verifies the complete manifest before and after the checks, tests the 83-square comparison, checks the short clocks and both longer square tables, reconstructs example seeds, checks the competing routes and intervention evidence, and recomputes the forecast and census summaries. The [join check](joins.py) connects each key trace to the actual prospectively sampled trial and compares chronological turn orders. Golly and CPU state digests are replayed where supplied. These portable checks do not require the external engines. Native reruns require the independent Turmite Golly bridge and a fresh output folder.

The long-run simulation and Lean builds are separate from this check. Large live grids and millions of transient event records stay on the research volume. Their retained measurements, empirical tests, input extracts, regeneration instructions and provenance are in the study folders. The original registrations are dated local commitments. They are not externally timestamped registrations. The outside sources and control datasets are credited in the companion report and study notes.

## Formal proofs

Use the Lean 4.34.1 toolchain with its standard library. Each argument named scratch below should be a fresh, absent directory under a writable research scratch path. The blank replays require a C++17 compiler to propose the checkpoints. Lean verifies them. Run the Lake builds from disposable copies to keep generated files separate.

~~~sh
(cd theory && lake build && lake env leanchecker FirstRead Plateau PlateauCert PlateauLaw)
(cd highway && lake build && lake env leanchecker Trajectory Band Family)
bash cubic/kernel.sh "$PWD/squares" /path/to/cubic-scratch full
bash twelve/check.sh "$PWD/squares" "$PWD/cubic" /path/to/twelve-scratch
bash sixteen/check.sh "$PWD/squares" "$PWD/cubic" /path/to/sixteen-scratch
~~~

The full cubic build includes the core strip proofs. The [validation folder](validation/) includes an additional clean build of the strip and cubic results with Lean 4.36.0. Commands for each external-engine comparison and the larger native replays are in the relevant READMEs. These timing observations describe shared use of one machine.

## Report source

The [report source](report/) contains the text, layout, visualisations, browser checks and generator. Python 3.11+, NumPy and markdown-it-py are required to render it. The figures use measured coordinates and the construction runs the physical turns locally. From the study root run `python3 -B report/finish.py` to render a new copy inside report. The retained square.raw is a separate literal replay for the three snapshots. To regenerate it on a fresh copy compile report/square.cpp with C++17 and redirect its standard output to square.raw. The optional browser test requires Python Playwright with WebKit.

