# Which trip opens the way?

**RLLLLRRRRR · 32–33 trillion physical moves · Liam Welsh (lcww1) · 25 December 2026**

[Illustrated report](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/opening-33t/) · [Small replay](report/examples/README.md) · [Methods and limitations](report/notes/methods.md) · [Prior study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/contact-32t/)

The primary questions are whether a failed opening leaves a useful warning, whether we can calculate the first opening trip from one earlier board, and how the western route fits into the return to growth. The physical walk and the trials begun from its snapshots are separate. The older 31–32 trillion centre result contributes four starting boards for **one** earlier event. The 32–33 trillion timing experiment is a separate interval.

## Where to start

1. Open [index.html](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/opening-33t/) locally for the physical endpoint, the timing comparisons and the western route map. The [advance call](report/data/call-3280.json) predicted the centre switch at move 32,798,171,176,101 before the physical record arrived. See [the two passages](report/notes/passage.md) for the timing and limitations.
2. For a small reproduction run `python3 -B report/examples/check.py` from the parent of this directory. The optional `--long` adds the longest board. Run `python3 -B report/examples/west33.py` for the 2,420-move example with no compiler. See [examples](report/examples/README.md).
3. Read the [original protocol](report/input/protocol.md), [forecast fingerprints](report/reference/forecast33.sha256), [additional comparison](report/reference/comparison33.txt) and [methods](report/notes/methods.md) for how the experiments were separated. [Earlier decision criteria](report/notes/decision.md) describe the separate survival test developed for the previous interval.

## Downloads

[Small examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-opening-33t-20261225/opening-examples.zip) · [Full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-opening-33t-20261225/ryzen-thirty-three-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

The repository includes the short replays, Lean proofs, code and selected evidence. The full archive also supplies the physical ledgers, restart files and complete verification inputs.

## Checking the full archive

Extract into a writable directory with room for temporary files. Run from the directory **containing** `report`. Python 3.10+ with the standard library, a C++20 compiler, a POSIX shell and shasum are required. For the kernel run put Lean 4.35.0 and leanchecker on PATH. The scripts do not require network access. Use a fresh work directory to exclude caches. On the M5 use the local turmite-job launcher and an external research workspace.

```sh
sh report/verify.sh
sh report/verify.sh --waits --vector --search
sh report/verify.sh --lean
sh report/verify.sh --long
```

The default checks the digests, recomputes the geometry and cost profiles, replays the recorded trips, rebuilds both programs for the limited forecasts, re-scores the models, checks the recorded long predictions against the observations, and rebuilds the offline reader for comparison. The optional flags replay the longer histories, vector ledgers and placement search, kernel-check the Lean modules, or rerun the expensive timing calculations. The vector replay covers a trillion physical moves and may take a long time on a fresh machine. The historical 25–32 trillion portion uses extracted earlier witness boards and summaries as inputs. Its earlier raw ledgers belong to the previous studies.

## Evidence

* [Physical checkpoints](report/raw/walk.csv), [guard events](report/data/guard-openings.csv), [trip census](report/data/current-blocks33.csv), [reflection checks](report/data/reflection.csv), [independent blocks](report/data/vector-blocks.txt) and [continuation hashes](report/resume/state.sha256).
* [Grouped itinerary result](report/data/all33.json), [upper-half result](report/data/tile33.json), [all historical delays](report/data/delays33.csv), [opening and cut clocks](report/data/changes33.csv), [long tests](report/data/earlier33.csv).
* [Placement samples](report/data/windows.csv), [per-case forecasts](report/data/experiment33.csv), [confusion tables](report/data/predictions33.csv), [conditional comparisons](report/data/compare33.csv), [survival](report/data/survival-summary.csv).
* [The starting circuit](report/data/rim33.csv), [necessary work on crossing cells](report/data/barrier33.csv), [checkpoint profile](report/data/profile33.csv) and [next lower bounds](report/data/next-bounds.csv).
* [Lean modules](report/lean/modules) and [kernel log](report/data/proof.log). These check conditional mathematical results. They do not prove when the ant will next grow.

With thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch) and the exchange of reproducible examples. All further analysis and errors in this report are my responsibility.

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/opening-33t/) · [Attribution and reuse](../../../REUSE.md)
