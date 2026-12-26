# Two reads and a bypass

Liam Welsh (lcww1) • 26 December 2026 • RLLLLRRRRR • 36 to 37 trillion physical moves

Open [the study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/bypass-37t/) for the run, scores and two interactive comparisons. The [small witness pack](report/examples/README.md) runs offline without third-party packages. The [36 trillion results](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/histories-36t/) and [earlier archive](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-histories-36t-20261225) provide the starting reduction from 46 to ten histories. Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch).

## What changed

We asked which observations can resolve an earlier ambiguity. A history records which of the centre and western targets shares the frozen home circuit at each state of a particular earlier trip. The physical run first exposed the two timing sites at moves 36,572,788,223,150 and 36,572,788,223,989. The 839-move gap came from a bypass formed on an earlier 404-move trip. The observed positions first reject 50 and then another 25 of the 100 four-site assignments one move after each of those reads. The earlier connection is fixed at six state offsets. Its destination is not identified by the later path.

* **Observed path only.** Three histories survive. The recorded board gives W alone. Opposite gate turns give both W and C. Two right gates give C alone.
* **Also require symmetry at home.** Two pass. A reachable home must agree at reflected gates. The alternative giving C alone can preserve the total count, parity, alternating line sums, home symmetry and the measured path. These necessary checks do not demonstrate a second trajectory from a blank board.
* **Actual western trip.** The 1,252 moves starting at 36,572,788,222,944 included the predicted read of 7 at (−45,46,W), followed one move later by loss of the frozen connection. Seven separately recorded layer snapshots within the same run reconstruct the identical starting field. Those are seven checkpoints of one trip. A subsequent 1,228-move trip left the old square and lower seed on a single 16-pose circuit.
* **Growth.** The side is still 152. The 570-move prediction concerns the difference between the natural first landings on sides 153 and 154. Checkpoints on which an approach is supplied artificially are conditional comparisons. They cannot supply that difference.

## Evidence and limits

Read [the protocol](report/input/protocol.md), [reasoning](report/notes/reasoning.md), [conditional route](report/notes/local-call.md) and [four controls](report/notes/forecast-controls.md). The initial protocol and principal forecast inputs are fixed by reference/advance37.sha256. The supplementary site model and the two local tests were added after the physical run began. The four-arm comparison was specified after the forecast of the western visit and before that visit on the Ryzen. The eight-cell example, detour classification and square edit are retrospective. The records make no claim to an independent public timestamp.

* The clock labels the state **before** the read. Movement consists of a turn, a digit increment modulo 10 at the departure site and a one-cell step. Poses use north, east, south, west = 0, 1, 2, 3. North increases y. Home is (0,0,N). Frozen orbits make no writes. Physical controls increment digits at every departure.
* [Physical ledger](report/raw/walk.csv) indexes little-endian pairs of unsigned 64-bit values in raw/walk.bin, in row-major order at each offset. They store cumulative departures and the last departure clock plus one. I and C are the 101 boundary fields. A records are in-trip layer alerts. The complete endpoint is under resume. The raw records, checked search outputs and proof sources are included.
* [Main calls](report/forecasts/advance37.jsonl) and [supplementary calls](report/forecasts/reads37.jsonl) use the starting field alone, assuming home reflection and the unchanged rectangle. The physical run uses a separate full walk. The main check compares the last complete home, rank and digit digest at every boundary, then all target joins, cuts, reads and survival to return. The supplementary check compares every departure at the 35 selected sites against the physical outer log. A call counts as ahead of a later sample only if that sample's last checkpoint and last sparse record are both earlier than the predicted clock. The recorder can lag the processor. The [timing](report/data/timing37.csv) and [supplement](report/data/readtiming37.csv) disclose that evidence separately from correctness.
* [Projection](report/data/projection37.csv) rechecks the four domains against cumulative counts at every boundary. [Local changes](report/data/corridor37.csv) compares with the original 36-trillion circuit, at trip boundaries. The first disagreement index is the number of original edges retained before the first changed turn, capped at 416. A change in one trip does not invalidate the frozen orbit used for that same trip.
* [Full comparison](report/data/detour37.csv) reports the number of original outgoing links changed by the next home. One changed link forces a single larger circuit. If several change, the original poses can split. The label home means the opening partner remained connected or rejoined by return. Counts under this label take precedence over split. The specific four-seed comparison is separate from this sample.

## Downloads

[Small examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-bypass-37t-20261226/history-examples.zip) · [Full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-bypass-37t-20261226/ryzen-thirty-seven-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

The repository includes the short replays, Lean proofs, code and selected evidence. The full archive also supplies the physical ledgers, restart files and complete verification inputs.

## Checking the full archive

Use Python 3.10 or newer, a C++20 compiler, shasum and, for the proof build, Lean 4.35.0 with leanchecker. From the directory containing report, run

```sh
sh report/verify.sh
sh report/verify.sh --lean
sh report/verify.sh --ledger --forecast
sh report/verify.sh --vector --waits --search
```

The first command checks the manifest, fixed inputs, local examples, event comparisons, prediction tables and reader. Use a fresh parent directory when reproducing from scratch. Compiled executables and caches go into work. The optional modes can take substantial time. The vector mode replays all 100 ten-billion-move blocks, checking counts, last-write timestamps, poses and selected intermediate fields. The ledger mode independently rebuilds the selected trip list and exact ranks from the physical checkpoints. The forecast mode recomputes the prediction values without regenerating the timing evidence. The full interval is a CPU trajectory. Parallel verification and the reduced reflection models do not advance its physical clock.

The historical input for the detour study is included. code/import37.py is only for rebuilding it from the original sibling run directories, including raw checkpoints in the first interval. Do not run it to verify an extracted standalone report.

The new Lean modules are [projection](report/lean/Projection37.lean), [counting](report/lean/Histories37.lean), [four-site route](report/lean/Quartet37.lean), [bypass](report/lean/Bypass37.lean), [home symmetry](report/lean/Reflections37.lean) and [detour](report/lean/Detour37.lean). The proofs have explicit hypotheses. Executable checks connect the finite observed fields and traces to those hypotheses. The trillion-move simulation is not a kernel proof.

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/bypass-37t/) · [Attribution and reuse](../../../REUSE.md)
