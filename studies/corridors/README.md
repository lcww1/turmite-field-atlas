# How a corridor entrance regenerates

[Explore the entrances](https://lcww1.github.io/turmite-field-atlas/studies/corridors/) · [Read the argument](theorem.md) · [Lean proofs](work/Wave.lean) · [Radius table](data/radii.csv) · [Reuse](../../REUSE.md)

**[When a replenished corridor fails to launch](https://lcww1.github.io/turmite-field-atlas/studies/corridors/competition/)** · Of 608 gains from blank, 18 reach the diagonal from the opposite heading alone. [Field note 47](competition/) follows 1,785 preparations, compares two kinds of damage and proves the reversed entry in Lean.

**[How a corridor prepares its own obstruction](https://lcww1.github.io/turmite-field-atlas/studies/corridors/launch/)** · The same 42 turns exhaust finite paint in `LRRRLLR` and repeat forever from blank in `RRLLRLR`. [Field note 46](launch/) gives an exact supply test, five Lean modules and blank-start certificates for 128 rules.

**[Follow-up · Identical entrances with no bound on corridor length](https://lcww1.github.io/turmite-field-atlas/studies/corridors/returns/)** · The 16-letter result now holds for every radius at general maximal entrances, conditional on the published four-edge computation. The recurring squares need not have the pattern K studied below.

Can a walker tell how far its next straight passage will go from the colours around its head? A blank-start `LRRRLLR` ant reaches 590 rotated copies of the same 3,001 × 3,001 square. **Every passage has a different length.** The 16-letter ant `LRRRRRRLLLLLRRLR` also reaches the same pattern through radius 1,311. The samples cover 100,000,000,000 and 10,652,305,407 moves respectively.

A corridor here is a segment of repeated LLRR turns. The head zigzags between two lines. A corridor can be very long even though an eventual translating highway never forms. The [four-edge proof](https://github.com/lcww1/turmite-lean/tree/764a3c617c38149d0c51793cbf034d2f296c6066/studies/four-edges) establishes permanent expansion and rules out highways for the 16-letter ant, conditional on a separately evaluated finite test. It does not supply the entrance colours measured here.

## Evidence and limits

| Question | Evidence |
|---|---|
| How do unequal neighbouring heights meet? | `tile`, `stitch` and `next` in the restricted two-row interpreter. A ready pair grows to one beyond its higher tip. |
| How does a flat edge form? | `cone` and `plateau` solve the height recursion given a region of supplied passages. |
| What does the next larger square require? | `translation` and `enlarge` check a colour identity and a sufficient condition involving two incoming rows and prescribed departure counts. |
| Can the proposed circuit repeat indefinitely? | The finite schedule requests LRRL on successive visits to a single site. `four_visits` excludes that request for the seven-letter word. |
| How often do these patterns appear from blank? | Finite simulation and replay. No assertion of unbounded matching squares. |

The study is self-contained. The number 44 identifies its place in a series of research notes. For local use download the study folder and open `index.html`. The slider runs offline.

## Quick checks

From the extracted folder, with a C++17 compiler, Bash, Python 3.10 or later and the zstd command installed, use the following. The C++ and Python assertions must be enabled. Expect about 1 GiB of memory for the largest check and allow a few hundred MiB for temporary files.

    sha256sum -c SHA256SUMS
    bash check.sh | cmp - verified
    bash lean.sh | cmp - lean.log

The first line can use `shasum -a 256 -c SHA256SUMS` on a Mac. The Lean script compiles and replays every declaration of Wave in a temporary directory. The verified theorems do not depend on the simulations. The physical tile interpreter deliberately halts on a move outside the stated local protocol. The exit theorem establishes that the protocol reaches the next row. The proof handles words beginning LRR by using the three old-colour responses actually required, counting writes without wrap at a site that is no longer queried.

The native checks repeat the interval and contact classification, affine schedule comparison, 106-million-step physical replay from the selected record, independent masks for arbitrary initial phases, per-site changes from the real tape and the large square comparison at north levels 9,259 and 9,260. They start from the supplied observations. The native code uses world axes east and north with headings N,E,S,W numbered from zero. The local frame is specified in the paper.

## Data guide

* `entrances.csv` is the interactive data set. It contains RL-launched record entrances matching the specified pattern through radius 103 or larger. The rule column gives word length, tangent is the signed coordinate along the leftward tangent, and length counts turns from that record to the first mismatch. `radii.csv` summarises exact equality with one fixed pattern. The radius column is not the largest possible match to an arbitrary second record.
* `strips.csv` is the 39,404-line transition census inherited from note 43. The seven-letter side codes in the raw files are E,N,W,S. `views.zst` includes the four last open records and gives time, side, level, tangential coordinate, radius, nearest discrepancy x and y and its colour. `sixteen.zst` gives time, side, level, tangential coordinate, radius, R span and preceding turn bit using N,E,S,W. Its records were compared with the same prefix of `walls.tsv.zst` from the square investigation. The longer wall diagnostic is not used to extend the view sample.
* `bands.zst` gives the time, orientation, level, start coordinate and pair count of each maximal sequence of at least four 00 pairs linked by RR. Colour 0 may have been reached by cycling. `depth.zst` gives exclusive end, start, minimum and maximum face height on the intervening half-open intervals, split also at the two-billion boundaries. The 394 pairs in the report occur within a single checkpoint interval.
* `contacts.zst` adds first contact time, relative x,y, heading and the colour below the old bottom to each sweep clock. The 114 shorter primary sweeps are included. A time of −1 indicates an initial colour-condition failure with a mismatch count in the next field. A time of −2 is censored at the 100-billion cutoff. `delayed.csv` gives the 113 qualifying recoveries despite a non-increasing initial width. `west.csv` follows the full 3,025-sweep sequence.
* `word.zst` contains 106,317,598 observed old colour digits between west records 6,081 and 6,874. `literal.zst` supplies first-contact colours for the independent forward replay starting at 6,082. `patch.zst` contains the rectangle x=−2000…3200 and y=−3200…2000 with increasing local y then x in that initial frame. `actual.log` gives level, time, duration, old test radius, two-row error count, number of writes, excess writes, verified required writes and target count.
* In `schedule.json` each item of the two templates has the form `[literal,block,a,b]`. Append the literal and then a+bk copies of the block. `epoch.py` uses the first two circuit pairs to fit the two schedules and tests them forward. The later extrapolation is deliberately followed to its first contradiction. `initial.zst` supplies initial colours in order of first visit along that extrapolated path. `tracklog` reports the first impossible colour and turn requirements. `costs` records forced changes from the measured initial tape, with clock, x,y, heading, target colour, original evolving colour on the proposed path, compatible phase mask before the visit, cumulative mandatory edits and compulsory bit changes. The latter count excludes completion of face parities.
* `northA.zst` and `northB.zst` contain the two raw 3,753-square windows, in increasing local y then x, followed by 3,780 pairs of strip colours in outer,inner order. `examples.py` checks their common region directly and verifies the finite Golly inputs and endpoints.

## Independent checks and full rebuild

The [Golly 5.0 comparison log](validation/checks) covers the pose and painted support at three endpoints per clipped seed. The files in `validation/case_*` use the entrance frame. Coordinates increase east and north. The head tuple is x, y, heading (N,E,S,W = 0,1,2,3) and ant state 1. Zero substrate cells are implicit. In the Golly encoding negate y, use substrate states 0 to 6 and encode a head over colour c as 7 + 4c + heading. One generation is one move. The clips supply all cells read through the first disagreement.

Run `python3 validation/verify.py` to check the endpoint digests after the native replay. This checks the archived comparison. It does not launch Golly. The original local bridge and Golly binaries are excluded. Visited history and the link to the blank start come from native replay.

The longer Linux reconstruction uses little-endian 64-bit checkpoints, libzstd development headers, several GiB of workspace and substantially more time. Supply a new output directory. An optional second argument points at existing even-billion checkpoints from the seven-letter survey. Without that argument the code generates them from zero and checks every billionth pose. Nothing should be placed in the new directory beforehand.

    bash rebuild.sh /path/to/new-run

This script assembles the component commands for independent reconstruction. The investigation ran the large scans in separate blocks on the Ryzen host using existing validated seven-letter checkpoints, the earlier frontier and wall tables and fresh scans of the 100-billion and 10,652,305,407-move samples. It did not repeat all earlier checkpoint generation. `work/page.py` can regenerate the interactive page using Python-Markdown 3.11.5. The verification programs use the Python standard library.
