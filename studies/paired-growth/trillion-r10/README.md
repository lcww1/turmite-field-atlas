# Two more crossings in 900 billion moves

**RLLLLRRRRR · One trillion moves · 14 December 2026**

A wait of **405,157,464,716 moves** ended with a 554-move crossing. Just 1,728 moves later the next crossing began. Both used exactly two preparation writes and inset 10. That makes **60 consecutive matches**, from side 33 → 34 through 151 → 152.

[Step through the crossings](crossings.html) · [Explore the waits](waits.html) · [Inspect 91 checkpoints](replay.html)

This is the ten-letter word in Tim McNamara’s convention. The Atlas reflects east and west and calls it `LRRRRLLLLL`. We keep the R-first coordinates throughout this follow-up. The [earlier trillion-move control](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/) has one fewer R.

## The first return took 15 times as long as the previous record

Side means the larger inclusive dimension of the box of all visited sites. A wait starts on first reaching an even side and ends on first reaching the next odd side. The earlier [replay challenge](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/#replay) specified the arrival clocks and two preparation writes at 147 → 148. A separate C++ walk from blank reproduced both, including the 546-move crossing. We resumed its full 100-billion state with a [fixed prediction](design.md) for the next crossing.

| Crossing | First odd landing | Previous wait | Moves | Inset | Waiting writes / route sites |
|---|---:|---:|---:|---:|---:|
| 149 → 150 | 460,487,116,536 | 405,157,464,716 | 554 | 10 | 2 / 553 |
| 151 → 152 | 460,487,118,818 | 1,728 | 562 | 10 | 2 / 561 |

The wait on 148 began at 55,329,651,820. The first write changed (74, −74) from 0 to 1 at that clock. The second changed (−53, 73) from 1 to 2 at 460,487,116,534. Every other departure site on the crossing was untouched. The ant reached (−54, 74) facing north two moves after the second write, then landed on (75, −75) facing south exactly 554 moves later.

For odd side s = 2n + 1, the observed first legs contained 64 and 65 four-move blocks. Subtracting these counts from n gives 74 − 64 = 75 − 65 = 10. Both gaps equal 4s − 42. We checked the ordered reads, turns, first expansions and full site counts, including any writes that cycle a colour back to its starting value.

[First landings](dataset/arrivals.csv) · [Crossing tests](dataset/crossings.csv) · [All four writes](dataset/writes.csv) · [Read windows](dataset/windows.csv)

## Where did the waiting time go?

Call the ant **home** when it is at (0, 0) facing north. A circuit runs from one such visit to the next. We looked for a pattern after the run, using the first and last home visits within each wait.

* All **38** completed waits starting on a side of the form 4k + 2 had exactly one home visit.
* All **37** completed waits starting on a multiple of four had at least two.
* For each odd side from 3 to 151, one circuit contained both the odd landing and the following even landing. We traced that circuit using the turns on the field at home, then checked it move by move against updating dynamics and the saved landings.

| Starting side | Moves to first home | Between first and last home | After last home |
|---|---:|---:|---:|
| 148 | 556 | 405,157,463,368 | 792 |
| 150 | 1,050 | 0 | 678 |
| 152, open | 940 | 539,512,879,660 | 20 to cutoff |

The split includes the two earlier failures of the two-write test at 29 and 31. It describes the timing of circuits more broadly than the fixed-inset streak. The cyclic word has runs of four Ls and six Rs, making the [Truchet contour analysis of Gale, Propp, Sutherland and Troubetzkoy](https://arxiv.org/abs/math/9501233) relevant here. The split by side modulo four is an observation on this walk.

[Wait decomposition](home-waits.csv) · [Expansion circuits](crossing-tours.csv) · [First contacts](contact.csv)

## What remains open

At one trillion moves the head was at (0, −2) facing north. The ant had visited 20,064 sites in a 132 × 152 box. Side 152 had lasted **539,512,880,620 moves**. Only the write at (76, −76) had occurred on the predicted route. Of 569 required first-read colours, 568 were in place. At (−55, 75) the colour was still 1.

[Unboundedness](https://math.stonybrook.edu/~scott/ants/) ensures eventual growth. The next arrival time, position and inset remain open. If the ant reaches (−55, 75) facing north with the relevant colours unchanged, the expected entry is (−56, 76) north two moves later. The conditional prediction is then **570 moves** to (77, −77) south. The unfinished wait is excluded from the 60 passes.

## Evidence and checks

Only the independent C++ implementation ran the full walk. It started from blank on a Ryzen 7 5700X under Arch Linux and continued in 90 segments after the 100-billion checkpoint. All 90 restarts matched byte for byte. Unmodified production TurmiteCore running in Swift matched seven selected segments from saved states, including the approach from 460 billion, both new crossings and their intervening wait. These comparisons share starting states. The Mac and Ryzen reproduced identical derived study tables from the recorded snapshots.

[Verification instructions](METHODS.md) · [Physical records](evidence.tar.xz) · [Swift comparisons](dataset/swift.csv) · [Checksums](SHA256SUMS) · [Parent study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/)
