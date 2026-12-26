# One turn decides the gate

Liam Welsh (lcww1) · RLLLLRRRRR · 26 December 2026

[Open the study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/gate-38t/) · [Try the small experiment](report/examples/index.html) · [Read the previous study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/bypass-37t/)

The [37-trillion report](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-bypass-37t-20261226) left two symmetric answers to an earlier question. On a 348-move trip at 35,581,028,190,820, which target shared the frozen home circuit at offsets 169, 172, 173, 177, 180 and 181? The new observations select the western target alone at all six instants. This describes circuit membership at those times. The ant did not physically reach the western target on that trip.

## Decisive evidence

On the trip beginning at 37,036,964,576,520, the gates (45,1) and (45,−2) both read digit 1. The clocks of the first distinguishing positions were 37,036,964,576,711 and 37,036,964,576,718. They reduced the three path-compatible histories to two and then one. If we impose home symmetry, the first suffices.

These were pre-run tests in the [protocol](report/input/protocol.md). Two reduced models started from the 37-trillion field. The [site calls](report/forecasts/reads38.jsonl) recorded both readings ahead of the physical logs. Compare [their timing](report/data/readtiming38.csv), [the target calls](report/forecasts/advance38.jsonl), [their timing](report/data/timing38.csv) and [all 101 projections](report/data/projection38.csv). The sample immediately after the gate-trip forecast had last recorded a sparse departure at 37,020,747,424,227. A processor can be ahead of its log.

## What we learned after the run began

* [One archived turn](report/notes/inference.md) resolves the same uncertainty with home symmetry. The fourth previous right at either gate selects digit 9 from five possible digits at 34 trillion. The three nearer turns together still admit 8.
* [Which counts are possible?](report/notes/traffic.md) The earlier eight-cell example requires a negative crossing count. A smaller edit fails when the unique inverse forces an unavailable turn. After elementary filters, 8,440 eight-cell edits remained. The axis and directed crossing tests reduce this to 251. A shared earlier home excludes 140. Eight more fail on reverse replay. The remaining 103 survived one billion reverse moves each after the last common suffix. They have no demonstrated blank origin.
* [How much should we retain?](report/notes/cover.md) In the recent window beginning at 32,738,252,714,860, exactly 36 individual turn comparisons are needed to exclude those 103 edits. The result concerns indexed turns, with ordinals measured backwards from 34 trillion. A single older comparison suffices. [Questions](report/data/questions38.csv) and [disjoint witnesses](report/data/packing38.csv) give a checkable certificate.
* [Why the approach took so long](report/notes/relay.md) explains 26 transient connections on the way to the actual gate read. The final four-move preparation replaced three poses of a 388-pose circuit. Its length stayed fixed. The resulting path went through home and both gates.

## Growth and waiting times

The [physical checkpoints](report/raw/walk.csv) count actual moves on the Ryzen CPU. The independent replays, forecasts and backward controls add nothing to that clock. The growth test requires the difference between the natural first landings on sides 153 and 154. [Supplying a 152-move approach](report/data/conditional.csv) on copies checks the 570-move continuation independently. At the opening cut the only missing colour for a direct start was at (−55,75). The approach writes that cell at offset 150.

At 38,000,000,000,000 the ant was at (2,0,S), eight moves into a trip. The last home was 37,999,999,999,992 and 73,252,318,764 trips had completed since the cut. The side remained 152. All 101 copies gave the predicted trace. The physical walk made no departures at the 720 test sites. There were 14 departures across the 352 monitored gates, including four outward departures. Side 153 and the natural 570-move gap remain open.

Two inherited comparisons needed the western visits from the preceding trillion. The [baseline](report/reference/western37.csv) retains the 76 site counts at x = −45. The separate outer-layer check includes two visits at each of 80 sites at x = −46. The corrected initial checks reproduce the original watch mask exactly. These corrections affect the audit of the starting field. The raw walk and its forecast files are unchanged.

The [movement summaries](report/data/checks.csv) track contacts, layers and reverse departures. [Gate scores](report/data/guard-score.csv) apply until the first relevant switch. [Waiting-time predictions](report/data/predictions33.csv) and [rank comparisons](report/data/compare33.csv) use the earlier fixed tests, including negative outcomes. They concern named events in their own observation windows. They do not forecast the natural side-153 clock. [New bounds](report/data/next-bounds.csv) apply at the last complete home.

## Downloads

[Small examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-gate-38t-20261226/history-examples.zip) · [Full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-gate-38t-20261226/ryzen-thirty-eight-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

The repository includes the short replays, Lean proofs, code and selected evidence. The full archive also supplies the physical ledgers, restart files and complete verification inputs.

## Checking the full archive

Start with the [small replay instructions](report/examples/README.md) for two quick standard-library tests. For the complete archive, work from a directory containing report. Use Python 3.10 or later, a C++20 compiler and shasum. Use a fresh parent directory for a clean build. The scripts put build products and replay caches in work.

```sh
sh report/verify.sh
sh report/verify.sh --lean
sh report/verify.sh --bridge
sh report/verify.sh --deep
sh report/verify.sh --ledger --forecast
sh report/verify.sh --vector --waits --search
```

The default checks include the manifests, both small examples, all screen counts, the first million reverse steps per retained test or its earlier contradiction, every short failure by a second implementation, the exact turn coverage certificate, archived projections, and the reader. Some optional modes take substantial time.

* **--lean** rebuilds the modules and runs leanchecker with Lean 4.35.0. See [the log](report/data/proof.log). [Back38](report/lean/Back38.lean) proves predecessor uniqueness and the gate tests. [Incidence38](report/lean/Incidence38.lean) proves traffic identities. [Relay38](report/lean/Relay38.lean) gives the conditional transfer of the long arc to the next physical trip. [Cover38](report/lean/Cover38.lean) proves the minimum for the finite incidence table. The executable checks supply the hypotheses and data. The kernel does not execute the trillion moves.
* **--bridge** replays the enclosing ten-billion-move physical blocks with the independent vector stepper, then follows both gate headings for 2,763,385,744 moves and compares all rewiring fields and switches.
* **--deep** repeats the full billion-move limit on the 111 reverse trials.
* **--ledger** rebuilds selected trip ranks and boards from raw checkpoints. **--forecast** recomputes predictions without re-creating the timing evidence. **--vector** replays all 100 blocks and compares clocks, poses, counts, timestamps and selected home fields. **--waits** and **--search** repeat the optional waiting-time and translated-control tests.

The [snapshot verifier](report/code/snapshots38.py) can additionally check the older samples if the 32-, 33- and 34-trillion archives are available. After the bridge build, pass the three raw directories as positional arguments in that order. The small witnesses and normal checks use the supplied cumulative counts directly.

## Credit

Research and simulations by Liam Welsh (lcww1). Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch) that motivated this study.

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/gate-38t/) · [Attribution and reuse](../../../REUSE.md)
