# Checking the corridor results

[Study](README.md) · [Original measurements and conventions](../README.md) · [Reuse](../../../REUSE.md)

## Kernel proofs

Use Git, Bash, tar, Python 3 and Lean 4.34.1. An elan installation can read the included toolchain files. Run these commands from this directory with a clone of [turmite-lean](https://github.com/lcww1/turmite-lean) that contains revision `764a3c617c38149d0c51793cbf034d2f296c6066`.

    bash proof/check.sh /path/to/turmite-lean
    bash proof/local.sh | cmp - data/local.log

The first script extracts the pinned `studies/four-edges` into a temporary directory, builds FourEdges, checks [Corridor](proof/Corridor.lean), replays its declarations via LeanChecker and compares the [log](data/lean.log). The second uses the sibling [Wave](../work/Wave.lean), [Lower](proof/Lower.lean) and [FortyTwo](proof/FortyTwo.lean). It needs no other repository. The logs contain axiom checks. All proofs use only standard Lean axioms.

**Computational premise.** The statement of `indistinguishable` is an implication. Its premise is exactly `Direct.test Direct.bytes = true`. The acceptance record and source code are in the [pinned study](https://github.com/lcww1/turmite-lean/tree/764a3c617c38149d0c51793cbf034d2f296c6066/studies/four-edges). Its README describes how to rerun the compiled computation with `check.py --full`. This follow-up reuses that evaluation. Neither script above performs that large evaluation. The Lean proofs for the local updates have no such computational premise.

## Measurements

From this directory run

    python3 -B verify.py | cmp - receipt

Use Python 3.10 or later with assertions enabled and the zstd command on PATH. This checks the classification against the sibling record tables, the incoming-row counts, all four visits to each of 335 sites, and the order and translations of the recorded passages. It uses saved observations. It does not infer completeness from a short replay.

For the full native scan run the following after [rebuilding the earlier data](../README.md). This requires C++17, Bash, Linux, the libzstd development files and significant CPU time.

    bash rebuild.sh /path/to/note-44-run

The path must contain the existing even-billion snapshots in `snap`. The program reads them without modification. The seven-letter first-contact scan checks the poses at billion boundaries. The sixteen-letter scan starts on a zero lattice and checks the final pose. The separate west replays start at moves 16 billion and 22 billion, with all target sites still zero at 16 billion. The record table establishes that the walker has not reached west level 5,332 by that clock. The study ran the native components in blocks using the validated snapshots. The wrapper runs them sequentially.

### Data dictionary

Each zstd file in `data/` decompresses to space-separated integer rows. Clocks count completed moves before a departure. Headings N,E,S,W are 0,1,2,3.

* `cuts7` and `cuts16` contain original time, side (E,N,W,S = 0,1,2,3), level, tangent coordinate, radius, incoming error count, error count on the two columns of the return, first error x,y,colour (zero triple if none), first re-entry time (−1 if absent), x,y and heading. The last three fields and the first error are in the outward-east frame. First error scans the farther row first, with increasing x on each. [cuts.cpp](work/cuts.cpp) marks all four edges after the outgoing zigzag. Since the ant moves to a neighbour each time, its first entry must be on that perimeter. The overlaid watch counts do not change the physical colours.
* `preparation` gives k, lower and upper v, end time, first departure time in the remaining region, number of departures there, extra or incorrect visits and missing visits. [trace.cpp](work/trace.cpp) also checks the full starting region, including cells that will never be read.
* `incoming` gives k, time, r, counts of sites written zero times, once or more often since level 6,082, total writes since then, sites with changed colour, sites that have cycled since move 16 billion, mismatch count and latest previous write. `diagonal` gives j, clock, heading, old colour and visit number. [supply.cpp](work/supply.cpp) follows individual cells.
* `passages` and `impact` give clock, u, v, heading and old colour. The former holds three contiguous time windows. The latter records all departures in the specified rectangle in the interval from 6,943 to 6,944. The two replays agree on their overlap.
* [receipt](receipt) records the quick-check output. Triples give the counts for growth, equality and loss. The first two rows of each table are also checked directly against the corner locations and exact end clocks.
* The diagram and web page can be regenerated with `python3 page.py` and Python-Markdown 3.11.5. They use the article, the sibling page template and a short physical simulation of the two local passages.

### Related proofs

The [60-trillion repeated-site study](https://github.com/lcww1/turmite-field-atlas/tree/b5ca81358dd25b58b17a187f0ed62477c0e5f1ac/studies/paired-growth/home-return-60t/report/examples/count60) suggested checking the number of departures at each site rather than just its membership in a path. The frozen-trip hypothesis of that study is specific to its ant. The 42-move check here actually updates each colour on every departure. The [four-edge copy argument](https://github.com/lcww1/turmite-lean/blob/764a3c617c38149d0c51793cbf034d2f296c6066/studies/four-edges/Copies.lean) supplies the intermediate states needed to transfer ordered reads on the 16-letter walk.
