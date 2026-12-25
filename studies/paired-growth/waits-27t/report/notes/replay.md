# Reproduction

Download and unpack the [full archive](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-waits-27t-20261225). Work in the directory containing `report`. Use Python 3.10 or later. The short checks need only the standard library and the system SHA-256 utility. On the M5 research machine use the installed turmite-job launcher, with scratch on the external research volume. Use a fresh extraction for a clean rebuild. Scripts cache replay outputs in a sibling `work` directory.

```sh
python3 report/examples/check.py
sh report/verify.sh
sh report/verify.sh --features --lean
sh report/verify.sh --history --waits --vector --search
```

* The first command also works with just [the script](../examples/check.py) and [the cases](../examples/cases.json) together. It uses only the sampled cells and rejects a missing read.
* The second command checks the manifest, input, Ryzen and restart checksums, the frozen forecast files, 101 ledgers, 10 original pair trips, every switch and split witness, side and gap scores, centre evidence and the viewer's data. The input ledger gives absolute time, pose and cumulative counts from the 26-trillion start.
* `--features` rebuilds the circuit and graph metrics for all six intervals. `--lean` runs Lean 4.35.0 and leanchecker over the 53 modules. The scripts use no remote packages.
* The last four switches use a C++20 compiler on a little-endian machine. They can each be run separately. These are substantial CPU checks. `--history` verifies the complete visit history at A and B over the selected blocks. `--waits` replays all post-switch histories. `--vector` checks whole 10-billion-move blocks independently for the centre, original preparation, 127-trip example and all new retreats. `--search` repeats placement selection and billion-move follow-ups for 26–27 trillion. The four historical searches used [history27.py](../code/history27.py) with the packaged ledgers. The extraction option is only for rebuilding the local source archive.

For the main run, [the protocol](../input/protocol.md) and [Ryzen launch script](../input/run.sh) record the initial conditions. The original launch expects a fresh writable run directory with the input files. The stored [raw outputs](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-waits-27t-20261225) are immutable evidence. The M5 replay compared every 10-billion step block with its Ryzen end ledger, final pose, home totals and ordered outer events. Additional passes checked the reflection, centre links and long trips. The [vector implementation](../code/independent.cpp) uses Cartesian direction vectors and a literal rule string.

All clocks are physical moves from the blank start. A time names the state before the next read. Last-write stamps record the time **after** the write. Heading numbers 0, 1, 2 and 3 mean N, E, S and W. At home the incoming pose is (0,0,N). Digits are cumulative departures modulo ten. The ledger is a 132 by 152 array in increasing y then x, from (−55,−76) to (76,75), using two little-endian unsigned 64-bit integers per site. The first is the full departure count and the second the last-write stamp. A home snapshot stores one byte per digit in the same order.
