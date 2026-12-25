# One walk, 46 possible histories, then 10

RLLLLRRRRR · 35–36 trillion physical moves · Liam Welsh (lcww1) · 25 December 2026

Open [the interactive study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/histories-36t/). Extending the pose record from 35.59 to 36 trillion moves reduced the number of possible connection histories from 46 to 10. The [disclosure table](report/data/disclosure36.csv) records the exact reads. The ant's measured trip lasted 348 moves. On its frozen fields the return route from home to the western target opened four times and closed after 1, 2, 1 and 2 moves. One edit sent the same four windows to both targets and two edits transferred them to the centre alone. The physical ant never read either marked heading on the trip.

## Evidence and scope

* [The physical protocol](report/input/protocol.md), [the supplementary mechanism plan](report/notes/plan36.md) and [the later control prediction](report/notes/west-prediction.md) identify what was forecast. The control prediction used the advance call and preceded observation of that trip. Its [receipt](report/forecasts/controls.txt) has the note digest and a snapshot of Ryzen progress. The two minimum pin counts and the 46-history enumeration are retrospective.
* [The model](report/code/advance36.py) starts at 35 trillion, 36 moves into a trip. It reconstructs and checks the preceding home, uses reflection and the existing bounds and predicts the full set of joins, cuts, reads and end-of-trip membership for three fixed headings. The physical run is authoritative about growth. The trip count includes the initial overlapping trip, while the physical extension is exactly one trillion moves.
* [The forecast stream](report/forecasts/advance36.jsonl), [subsequent samples](report/forecasts/observations.jsonl), [first sparse observation](report/forecasts/receipts.csv), [timing comparisons](report/data/timing36.csv) and [event replay](report/data/changes36.csv) separate model output from the physical result. Timings are monitoring records, without an independent time-stamping authority.
* [The four windows](report/notes/windows.md) explains the 64 copies, the 46 schedules of target membership and the distinction between frozen connections and physical visits. [All 1,396 states](report/data/west36.csv) and [the complete decision tables](report/data/transfer36.json) are supplied.
* [The arguments](report/notes/theorem.md) cover path equivalence, planar ordering, simultaneous switches, the gate rule and six-terminal separation. The [contact scans](report/data/pairs36.csv) include every nonempty subset through eight contacts and samples above that. The [pin lists](report/data/pinned36.csv) and [omission witnesses](report/data/cuts36.json) give explicit minimum certificates. The assignment fractions are counts. They make no assumption that edited fields can occur from a blank board.
* [Physical checks](report/data/checks.csv) and [conditional approach replays](report/data/conditional.csv) are separate. [Two-gate clocks](report/data/gate-checkpoints36.csv) and [first divergence](report/data/divergence36.csv) retain a blank result when a read remains censored. The original path used digit 1 at 35 trillion and an edited copy used 9 at a changed gate. On its first departure the turn would differ and the next position would differ one move later.
* [Scores at five horizons](report/data/predictions33.csv), [equal-radius comparisons](report/data/compare33.csv) and [survival](report/data/survival-summary.csv) keep the earlier experimental definitions. Suffixes on shared code and tables identify the experiment version. Overlapping samples need not be independent.

The [northern circuit](report/data/north36.csv) grew from 12 poses to 20 after briefly sharing home. The original 18-port register is preserved in reference. The [next register](report/data/junction.csv) has 22 ports. The vector option also independently regenerates that trip's start field.

## Downloads

[Small examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-histories-36t-20261225/gate-examples.zip) · [Full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-histories-36t-20261225/ryzen-thirty-six-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

The repository includes the short replays, Lean proofs, code and selected evidence. The full archive also supplies the physical ledgers, restart files and complete verification inputs.

## Checking the full archive

For the small pack, see [the example guide](report/examples/README.md). From the directory containing report use Python 3.11 or newer, a POSIX shell, shasum and a C++20 compiler. Use Lean 4.35.0 with leanchecker for the proof option. The first two example commands require only Python. The default verification already runs the examples and the pair scans. Use a fresh extraction with space for a writable sibling directory called work. Set PYTHON and CXX to select executables. Run commands sequentially. Full replays can take tens of minutes or longer.

```sh
python3 -B report/examples/check.py
python3 -B report/examples/check.py --all
sh report/verify.sh
sh report/verify.sh --ledger --waits --search
sh report/verify.sh --vector
sh report/verify.sh --forecast
sh report/verify.sh --lean
```

The ledger option rebuilds active trip selection. The vector option checks the physical interval with a different stepper. The forecast replay recomputes all calls from the start board, ignoring timestamps. The [Lean check](report/data/proof.log) covers conditional mathematical implications. It does not formalise the topological argument, graph optimisation or numerical run. The [checkpoint](report/resume/state.sha256) contains the verified continuation state digests.

Tim McNamara's [slow-grower census](https://github.com/timClicks/turmite-autoresearch) supplied the research lead. See the [published 35 trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/memory-35t/) and [release](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-memory-35t-20261225).

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/histories-36t/) · [Attribution and reuse](../../../REUSE.md)
