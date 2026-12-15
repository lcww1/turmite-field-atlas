# Evidence and reproduction

Use Python 3.10 or newer with assertions enabled. The Python checks use only the standard library. Figure rendering is optional and uses Matplotlib. From the packet root, a fresh output path gives a working copy and preserves the evidence.

```sh
python3 -B src/verify.py /absolute/path/to/fresh-output --cpp
```

The optional `--cpp` compiles the separate audit walker with a C++17 compiler and reruns short prefixes, certified periods, the future-ray test and reverse onset checks. It also verifies the independent restart overlaps through the new discovery. Without it, the checker uses the recorded audit outcomes. Either mode verifies hashes, checks the earlier plan and crossing freeze, extracts [observations.zip](observations.zip), regenerates all tables and compares them byte for byte. It also performs the three independent square entrance replays at 512,319, 519,304 and 12,434,411 moves, checks the induction data, replays the laboratory stretches and regenerates the central circuit tests and edge certificates. The long raw simulations are separate from this quick check.

The [square checker](src/square.py) can be used on its own.

```sh
python3 -B src/square.py 10000000000 100000000000 8000000000000
python3 -B src/square.py --length 14 100000000000
python3 -B src/square.py --phase 11 100000000000
```

Outputs are physical time, area, width, height, x, y, incoming heading, west, east, south, north and the current residue. Headings 0, 1, 2, 3 are north, east, south, west.

To redraw [the figure](gap-four.svg) in SVG and PNG use `python3 -B src/figures.py tables EXISTING_OUTPUT_DIRECTORY`. The left panel uses the direct first-passage sequences for the bursts. It samples the three proved square clocks every 50 side increases, including the endpoints. The right panel shows only opportunities with a full match at another inset or the correct fixed duration. The complete denominator is in [crossings.csv](tables/crossings.csv).

## Complete rerun

For a long cold replay, use `bash src/reproduce.sh /absolute/path/to/a-new-directory`. It requires Bash, a C++17 compiler, the zlib and zstd development libraries, and disk for temporary tiled grids. Set `CXX` for the compiler and `ROOT` for the library prefix if needed. Allow hours on a desktop computer. The script places all builds and outputs under the given path and does not call any remote service. It checks the frozen observation inputs before the later pass and compares the derived tables. It schedules the same jobs sequentially except for two parallel census workers. The research run overlapped the census, crossing and clockwise jobs. Order between unrelated tasks has no effect on their data. A fresh timestamp for the local forecast file is expected. Store and launch research jobs in accordance with the local machine's workspace requirements.

## Provenance

The [design](pre/PLAN.md), [inputs](pre/gap-four-phases.csv) and [earlier matching criteria](pre/earlier-plan.md) were fixed before new trajectory inspection. Their [manifest](pre/DESIGN.sha256) includes the local UTC freeze of 14 December 2026, 22:26:23. The SHA-256 of that manifest is `83298e17da5737f405c044393c457522a55a81dfed69496f0c06dcc03f7e6823`.

After the four LRR training passes, [predictions.csv](data/predictions.csv) and its [inputs](data/prediction-inputs.sha256) were sealed at [22:29:53 UTC](data/prediction.utc), before the first applicable 100-billion replay at 22:30:06 UTC. The prediction SHA-256 is `20abeab203fa0f2ff389534c7fa3f8841cdb7819a6319a936249fd9a998ee18b`. These timestamps and hashes are a local audit trail, with no independent timestamp authority. [Source hashes](data/observation-engine.sha256) bind the observation code.

- The [earlier census](https://github.com/lcww1/turmite-field-atlas/tree/a2151e358eb8c44a4665e0f94de58a948829fbbe/data/short-sweep/eight-trillion/census/src) supplies the simulation, projection, family and closure methods. Here they are adapted to 14 and 15 letters, a larger area and the four-word opportunity panel. The large tiled logger is generated from `walk.cpp` by `large.py` and supplied directly as `large.cpp`.
- The [clockwise study](https://github.com/lcww1/turmite-field-atlas/tree/a2151e358eb8c44a4665e0f94de58a948829fbbe/data/short-sweep/eight-trillion/squares) supplies the historical checkpoints and control hash references. The new centre run uses a separate right-turn implementation. The square argument uses the earlier finite-band approach with an explicit two-copy interaction check.
- The public Highway Atlas [coverage](https://github.com/lcww1/turmite-highway-atlas/blob/13592433df3f1826b88122579bf0bfdd78a60628/data/coverage/rules.csv) and [non-highway roster](https://github.com/lcww1/turmite-highway-atlas/blob/13592433df3f1826b88122579bf0bfdd78a60628/data/coverage/evidence/non-highway-roster.csv) were checked against the frozen status list. [All 29 coverage records](data/atlas-coverage.csv) and [six roster records](data/atlas-roster.csv) are included.
- The validated Golly bridge accepts lengths one through eight. All words here are longer. The independent validation uses literal native and Python implementations within the stated scope.

## Observation archive

| Folder | Meaning |
|---|---|
| early | The fixed-grid first-pass side records, raw traces and wait ledgers. The wide case also has a full tiled side log and physical summaries through ten billion. |
| late | The separate observation pass to 100 billion, arc and support details for the three offset forecasts, and the wide case's full side log. |
| census | Detector runs for the other 25 words, with point samples, completions and positive period traces. |
| second | Separate detector runs for the three small LRR trajectories, direct square entrances and direct ten-million-right controls. |
| audit | Independent one-million-move states and the two highway closure and onset records. |
| passage | Three extra single-step first-passage replays for the retrospective timing analysis. |
| overlap | Resume checks from 152, 179 and 471 billion rights, including a clipped field for the last million literal moves. |
| centre | Complete positive departure-count fields at right-turn checkpoints, raw summaries and discoveries before the final macro stops. The terminal virgin head, if any, is counted in the derived discoveries. |

The plain `.samples` rows start with t, area, width, height, x, y, heading, west, east, south and north. Additional columns, when present, are allocated tiles and spool bytes written and read. A `.done` row adds the outcome at the front. For a highway the next row is period, dx, dy and forward closure comparisons. A `.sides` row is side, t, x, y, heading, four inclusive extrema, area and up to twelve following reads. The centre `.state` files consist of repeated headers (rights, t, x, y, heading, number of positive cells) followed by that many x, y, unreduced departure triples. The main tables use named columns. Raw states and timings are kept separately from interpretation.
