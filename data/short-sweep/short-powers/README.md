# How late could a short rule start translating?

**19 December 2026** · [Results](summary.csv) · [Return comparisons](returns.csv) · [Lean statements and proofs](https://github.com/lcww1/turmite-lean/tree/2f9e597075ba7234190c3e9b0aa0c8505f4b1632/studies/short-powers) · [Open register](https://lcww1.github.io/turmite-highway-atlas/open-problems.html#short-rules)

**Update, 31 December 2026.** Of the 13 spellings tested, [LLLRR](https://github.com/lcww1/turmite-lean/tree/9b4d631c229ab18913abc1131300162fc13b6da5/studies/lllrr) now has a proof excluding every period. The [other 12](https://lcww1.github.io/turmite-highway-atlas/open-problems.html#OP-08) remain open. The [later studies](https://github.com/lcww1/turmite-lean/tree/031e0adfe74ab3852f39f6e265264e25cd15580e/studies/before-read) of LLRRL and LRRLL measure home trips and layer visits. Their longer runs leave the period scan thresholds below unchanged.

All four primitive words in the table and their four doubles remain open. A finite test gives a sharper constraint on any putative highway. If a nonzero translation begins at move A and repeats every P moves, with **1 ≤ P ≤ 17,179,869,184**, then A + P must exceed the threshold below. A longer period is outside this checkpoint test.

| Root | Same head path | Last move T | A + P must exceed | Longest matching suffix | Returns to origin in extension | Longest nonzero read age |
|---|---|---:|---:|---:|---:|---:|
| LRL | LRLLRL | 3,866,141,655,168 | 3,866,141,655,040 | 68 | 12 | 17,003,330,988 |
| LRR | LRRLRR | 10,017,189,134,464 | 10,017,189,134,336 | 51 | 25 | 16,984,313,912 |
| LRLL | LRLLLRLL | 3,925,801,435,264 | 3,925,801,435,136 | 51 | 51 | 16,914,283,432 |
| LRRR | LRRRLRRR | 4,059,499,069,568 | 4,059,499,069,440 | 64 | 3 | 16,815,630,920 |

For example, a period of 65,536 for `LRR` requires A ≥ 10,017,189,068,801. No such highway is asserted. Doubling preserves the path, onset and displacement. It can change the colour read and its age statistics. The last column gives root maxima with both departures inside the extension. They are lower bounds on the corresponding maximum for the doubled spelling.

## Why the test works

Every step turns a quarter turn, so horizontal and vertical moves alternate. A positional translation forces equality of directed steps one period apart and its period must be even. For each even lag P from 2 through 2³⁴, compare the last 128 directed steps at T with the 128 ending at T − P. The two blocks must match if A ≤ T − P − 128. For the four roots all 8,589,934,592 candidates per run fail. The [checker](probe.cpp) stores one bit per move for the sign of its direction. At even lags the axis already agrees. Two 64-bit comparisons are exact, including overlapping blocks. The controls `LLR` and `LLLR` recover first matches at 18 and 52. A match is necessary and alone cannot establish continuation.

Three checks have different scope.

* **Kernel from blank.** Lean 4.34.1 certifies A + P > 65,536 for all positive P on nine roots and every positive power. It checks 65,664 moves per root, the final block comparison and path transfer. Its [axiom report](https://github.com/lcww1/turmite-lean/blob/2f9e597075ba7234190c3e9b0aa0c8505f4b1632/studies/short-powers/axioms.txt) lists the dependencies.
* **Long blank computation.** Nine fresh scans through 2³⁴ + 128 moves test the same inequality with threshold 2³⁴. The five additional words are `LLLRR`, `LLRRL`, `LLRRR`, `LRRLL` and `LRRRL`. Each test starts at the origin facing north on a zero lattice. A candidate period greater than 2³⁴ satisfies this blank bound automatically.
* **Late computation.** The large table relies on the provenance of the retained blank checkpoints and the external replays. Lean proves the general implication from the finite mismatch test. It does not authenticate the saved worlds or execute the multi-trillion-move prefixes.

## What the hunts establish

[All 166 observations](samples.csv) in [long-hunts.csv](../long-hunts.csv) agree at their exact clocks with the original frontier replay or hunt logs listed in [sources.csv](../sources.csv). The last area sample differs from the final checkpoint in every case. The [checkpoint clocks](checkpoints.csv) match the Highway Atlas historical depth fields. On the M2 and M5 Pro, [SHA-256 hashes](checkpoints.sha256) agreed for the four logs and eight saves. Both machines hold copies of the same data.

The [TMK1 reader](checkpoint.cpp) checks the literal rule table, initial and current heads, checksum, symbol counts, track counts and bounding box. It advanced the previous saves by 18,186,502,144 moves for `LRL`, 8,606,711,808 for `LRLL` and 19,075,694,592 for `LRRR`. Every colour, visited cell and head pose agreed with the corresponding final save. Both `LRR` saves have the same digest and clock. A [backward walk](reverse.cpp) independently reproduced the head coordinates and 21 × 21 central colour census at the last eight heartbeat times, using multiples of 2³⁰ consistent with the printed clocks. [Reverse checks](reverse.csv) give the reconstructed unit heading as well. The logs omit that heading. Reversal does not reconstruct visited history.

The saved hunt logs contain [59,672 detection and retraction pairs](detector.csv). The contemporaneous `vant-hunts` source (6517b55) selected uncensored episodes. TurmiteCore detector source c9a90a4 used a default maximum period of 4,096 and cadence 1,024 after startup. These are source references. The precise executable on each historical launch is unverified. Detector announcement intervals are distinct from physical lifetimes. The new test uses no detector state, backoff, or announcement cadence.

## Memory and returns

Each record gives the two consecutive departures from one site, the nonzero old colour at the second, and the elapsed moves. There is no intervening departure there. An old colour of zero is excluded even when a cell has been visited. In `LRL`, for instance, departures 3,849,084,823,831 and 3,866,088,154,819 at (−8792, −11701) have age 17,003,330,988. The read colour is 2. The [memory criterion](../decisions/memory/) would require such witnesses at unbounded ages arbitrarily late to rule out a highway.

[The return experiment](returns.cpp) checks the mirrored next turns at (x,y) and (x,−1−y) at each north-facing origin return. All 114,919 returns of `LLRR` through ten million moves were symmetric. All nine research roots break this condition. Lean verifies specific [counterexamples](https://github.com/lcww1/turmite-lean/blob/2f9e597075ba7234190c3e9b0aa0c8505f4b1632/studies/short-powers/Mirrors.lean). The first observed failure among the five slow phases occurs between moves 52 and 336 depending on phase. Despite more than 550,000 north-facing returns each, none restored exact symmetry after move 256 in the ten-million-move run. A recurrence proof would need a weaker invariant. The late highway `LRRLRLLR` has 122 north-facing returns in the same interval, a warning about extrapolating from returns alone.

## Reproduce

Use Python 3, a C++17 compiler and a 64-bit host. The default check builds in temporary storage, replays the four public windows, tests round trips from blank, runs the controls and checks the return comparisons. The second command also uses a separate sparse Python implementation with unpacked directions.

```sh
python3 -B verify.py
python3 -B verify.py --independent
python3 -B verify.py --prefixes
```

The prefix mode runs all nine large blank scans. Two further modes are much more expensive. The original checkpoints and complete streams are outside this repository. If the original hunt directory is available, `python3 -B verify.py --hunts /path/to/vant-hunts` checks it and replays the extensions. Alternatively, `python3 -B verify.py --regenerate LRL` reconstructs a full prefix from blank and verifies its continuation and stream digest. Substitute any root in the table. Allow hours for trillions of moves and substantial memory for the per-cell time array. The guard rejects any head leaving the 65,536-square storage panel. Simulation never wraps.

### File conventions

* [Public windows](windows/) contain the final 4,194,432 moves of each continuation as a first-access stream. At the first departure from each distinct site, read one nibble, low first. Zero means previously unvisited and c + 1 means visited with colour c. Later reads use only the accumulated writes. An odd nibble count has high padding F. The final byte records the terminal site code before counting any new arrival. The `seed` row in the corresponding [deep record](records/) supplies initial time, position, heading and visited count. These windows reproduce the endpoint and test lags through 2²². The larger [stream digests](streams.sha256) refer to the full 2³⁴ + 128 extensions.
* [Raw records](records/) use `blank` for fresh walks, `deep` for checkpoint continuations and `tail` for public windows. Times count completed physical moves. Coordinates are east and north. Headings 0–3 are N, E, S, W. `sample` rows give rule, start, clock, x, y, heading, distinct local departure sites, positive-time origin and north returns, last clocks for each, local repeat reads with nonzero colour and two witness groups. Each group gives age, earlier and later clocks, x, y, colour. The second group tracks doubled colours only for fresh walks. Age zero means no witness recorded. `end` gives rule, start, stop, x, y, heading, cumulative visited, distinct local departure sites, local box (min x, min y, max x, max y) and a witness with both departures in the second half. `suffix` gives rule, start, stop, cap, maximum agreement capped at 128, smallest maximising lag, full matches, first full match or zero, and the two sign words in chronological order, earliest bit least significant.
* In [returns.csv](returns.csv), `first_split` is the first departure where the two turns in a consecutive pair at the same site differ, pairing local departures 1–2, 3–4 and so on. −1 means absent. `first_asymmetry` and `last_symmetric` are north-return clocks, with zero for no observed event. `peak_pairs` is measured on returns and `final_pairs` at the stop.
* [Endpoint checks](endpoints.csv) compare Golly 5.0 RuleLoader, pinned TurmiteCore and a sparse replay at 100,000 moves using the [earlier digest convention](../exclusions/#independent-endpoint-cross-check). All 15 states agree. Golly visited history was not measured.
