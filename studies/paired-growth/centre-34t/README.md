# RLLLLRRRRR from 33 to 34 trillion moves

Liam Welsh (lcww1) · 25 December 2026

Open [the study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/centre-34t/) for results. [The original plan](report/input/protocol.md) separates the pre-recorded forecasts from the retrospective experiments. [Methods and limits](report/notes/methods.md) explains how the two machines were compared.

## Findings to reproduce

* [The centre episode](report/notes/reconnection.md) includes 25 transient joins, the surviving one and a physical read two moves before the next cut. Compare [the advance transcript](report/forecasts/advance34.jsonl) with [the scored trips](report/data/centre34.csv). The two home squares are encoded in [Square34.lean](report/lean/Square34.lean).
* [The earlier 301-move passages](report/notes/passage.md) share a 289-step route plus three unit squares. See [Passage34.lean](report/lean/Passage34.lean) for the conditional results.
* [Physical checkpoints](report/data/checks.csv) and [forced approaches](report/data/conditional.csv) answer different questions. Only natural first arrivals can settle the 570-move prediction.
* [Rank comparisons](report/data/compare33.csv) and [fixed thresholds](report/data/predictions33.csv) cover earlier openings and reopenings. The suffix 33 denotes the original test suite. Its current-window input comes from 33–34 trillion. The combined event records begin at 25 trillion. The earlier marker pair uses the two trips starting at 23,613,960,091,888 with the saved board in reference/pair24.bin.

## Downloads

[Small examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-centre-34t-20261225/passage-examples.zip) · [Full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-centre-34t-20261225/ryzen-thirty-four-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

The repository includes the short replays, Lean proofs, code and selected evidence. The full archive also supplies the physical ledgers, restart files and complete verification inputs.

## Checking the full archive

Run from the directory containing `report` after extraction. Use a new directory for each independent verification. On the research Mac, invoke the local job launcher from the external volume. Other machines can use a normal shell. The [small examples](report/examples/README.md) run with Python 3.10+ and its standard library alone.

```sh
python3 report/examples/check.py
python3 report/examples/squares.py
python3 report/examples/all_digits.py
python3 report/examples/layouts.py
```

The full verifier uses Python 3.11+, a POSIX shell, shasum, a C++20 compiler and a writable sibling directory called work. Set PYTHON or CXX to override executables. Use Lean 4.35.0 for the proof option. The full vector replay and the forecast replay can take tens of minutes or longer.

```sh
sh report/verify.sh
sh report/verify.sh --ledger --waits --search
sh report/verify.sh --vector
sh report/verify.sh --forecast
sh report/verify.sh --lean
```

The default checks include the stored forecast comparisons, board controls and exact enumeration of two million edited fields. The ledger option regenerates the selected physical blocks and their ranks. The vector option replays every physical move with Cartesian coordinates. The forecast option recomputes the complete prediction stream from one starting board and compares the calls without using the original timestamps. The Lean option rebuilds the modules in order and runs leanchecker. [The kernel log](report/data/proof.log) records the local check.

The prediction used the first home at 33 trillion. No intermediate physical checkpoint supplied input to that computation. The timestamp logs indicate when evidence was available locally. The frozen-field calculations assume the recorded rectangle and reflection. Code and data establish a finite experiment. No new growth interval or general waiting-time law follows.

Thanks to Tim McNamara for including this rule in the [slow-grower census](https://github.com/timClicks/turmite-autoresearch). See also the [previous published study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/opening-33t/).

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/centre-34t/) · [Attribution and reuse](../../../REUSE.md)
