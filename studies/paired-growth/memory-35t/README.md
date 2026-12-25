# RLLLLRRRRR from 34 to 35 trillion moves

Liam Welsh (lcww1) · 25 December 2026

Open [the illustrated study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/memory-35t/) for the results. The [original protocol](report/input/protocol.md) sets out what was to be measured. [Methods and limits](report/notes/methods.md) separates the prospective calls, the mechanism check and the later two-cell controls.

## Find the evidence

* [Seven changes and reads](report/data/links35.csv) and the [timing table](report/data/timing35.csv) compare the [advance transcript](report/forecasts/advance35.jsonl) with the physical walk. [The shared tile](report/data/bridge35.csv) shows how the earlier eight-pose circuit was used.
* [Two reads at each gate](report/data/tile35.csv) explain the [controls](report/data/control35.csv). [Parallel35](report/lean/Parallel35.lean) proves the two-read itinerary result. The numerical premise comes from the physical ledger.
* [The square argument](report/notes/geometry.md) gives the geometric reduction, the 312 signatures from blank and the conditional recovery rule. [North35](report/lean/North35.lean), [Routes35](report/lean/Routes35.lean) and [Repair35](report/lean/Repair35.lean) check the stated algebraic and dynamical implications. The planar argument is written out separately.
* [Census totals](report/data/totals35.csv), [detailed counts](report/data/counts35.csv), [representative fields](report/data/samples35.csv), [earlier histories](report/data/near35.csv) and [the three repair boards](report/data/repairs35.csv) distinguish observable configurations and constructed tests. The sample binary concatenates fields in CSV order.
* [Physical checks](report/data/checks.csv) and [conditional copies](report/data/conditional.csv) are separate. A natural arrival at 153 followed by one at 154 would test the proposed 570 moves.
* [Equal-radius comparisons](report/data/compare33.csv) and [fixed thresholds](report/data/predictions33.csv) retain the earlier experiment design. The suffix 33 identifies that design.

## Downloads

[Small examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-memory-35t-20261225/square-examples.zip) · [Full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-memory-35t-20261225/ryzen-thirty-five-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

The repository includes the short replays, Lean proofs, code and selected evidence. The full archive also supplies the physical ledgers, restart files and complete verification inputs.

## Checking the full archive

For the small standalone tests see [the example guide](report/examples/README.md). From the parent of the report run the following with Python 3.11 or later.

```sh
python3 report/examples/tile35.py
python3 report/examples/repair35.py
python3 report/examples/check.py
```

For the complete checks use a POSIX shell, shasum, a C++20 compiler and a writable sibling directory called work. Set PYTHON and CXX to override executables. Use Lean 4.35.0 for the proof option. Use a fresh extraction for full recomputation. Run commands sequentially. The longer replays can take tens of minutes or more.

```sh
sh report/verify.sh
sh report/verify.sh --ledger --waits --search
sh report/verify.sh --vector
sh report/verify.sh --forecast
sh report/verify.sh --census
sh report/verify.sh --lean
```

The default verifies file digests, event calls, local comparisons, examples, the stored census tables and selected boards. The ledger option rebuilds the physical trip selection. The vector option independently replays all moves. The forecast option regenerates the prediction stream from the single starting field and ignores the timestamps. The census option reproduces the 100 block tables and checks each block sample. The Lean option rebuilds the modules and runs leanchecker. See [the local kernel log](report/data/proof.log).

Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch). See the [previous study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/centre-34t/) and its [release](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-centre-34t-20261225).

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/memory-35t/) · [Attribution and reuse](../../../REUSE.md)
