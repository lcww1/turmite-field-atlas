# Forty identical moves before two distant returns

Liam Welsh (lcww1) · 24 December 2026 · RLLLLRRRRR

[Read the illustrated study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/reconnection-24t/) · [Step through the two walks](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/reconnection-24t/report/inspect.html) · [Reconnection results](report/notes/mechanism.md) · [Download the witness and Lean proofs](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-reconnection-24t-20261224)

When the three cells west of home, at home and east of home contain 1, 3 and 5, reflection supplies three more digits. These six digits force ten squares, including every read and every heading. In two measured episodes the same switches reconnect different targets. An intact stretch of an earlier circuit gives the next trip under the additional conditions in [Twin.launch](report/lean/Twin.lean).

## Reproduce the examples

Run these commands from the directory containing this README. Python 3.11 or later and its standard library suffice for the replays. The last command requires Lean 4.35.0 and leanchecker.

```sh
python3 -B report/witness/twin.py
python3 -B report/witness/bridge.py
sh report/lean/check.sh
```

The [two-board guide](report/witness/TEN-SQUARES.md) gives all clocks, coordinates and the file layout. The two downloads have a [checksum manifest](SHA256SUMS). The small archive runs with just `python3 -B twin.py`. Run the proof command in the directory where the proof archive was extracted.

[Six.common](report/lean/Forty.lean) proves the local trace. [Memory.first](report/lean/Opening.lean) characterises the first change of a detached route. [Reopen.reconnect](report/lean/Deadline.lean) bounds the wait for a projected link when the stated westward pose and right turn are present. [Bridge.exactTrip](report/lean/Splice.lean) reconstructs the next trip from intact pieces after the switches.

The accompanying tests use 2,200 regularly spaced home boards between 2 and 24 trillion moves and a separate selection of event boards. All 778 eligible grid cases were checked. The two named targets are (44, 0, S) and (48, 10, N). See the [results](report/witness/grid.csv), [clock convention and causal tests](report/notes/mechanism.md) and [proof log](report/data/proof.log). Each binary field stores 20,064 bytes in the same order as the small witness. The grid contains the preceding home at each ten-billion-move block start with an eight-byte little-endian clock, followed by its field. The moment files pair a home, next home and target bit mask (1 for marker, 2 for centre) in CSV with a field in the binary stream. These replays verify consequences of the supplied boards. Establishing their provenance from blank requires the long run.

The walker remained on side 152 at 24 trillion moves. The proposed 570 moves from the first landing on side 153 to side 154 await a natural crossing.

Thanks to [Tim McNamara](https://github.com/timClicks/turmite-autoresearch) for the slow-grower census that motivated this investigation. See also [the earlier twelve-trip theorem](../returns-23t/).
