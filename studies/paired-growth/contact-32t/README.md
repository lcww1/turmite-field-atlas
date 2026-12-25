# Why the 21st connection reached the centre

**RLLLLRRRRR · 31–32 trillion physical moves · Liam Welsh (lcww1) · 25 December 2026**

[Illustrated summary](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/contact-32t/) · [Nine small replays](report/examples/README.md) · [Methods and limits](report/notes/methods.md) · [Original protocol](report/input/protocol.md)

**The walk finished on side 152** at (2,−2,S), eight moves after home. It had not reached side 153. There were 12 departures from the 352 monitored gates, no outward turns there and no departures on the reverse route. The unmodified walk supplies no natural 153→154 test. On [101 separate copies](report/data/conditional.csv), supplying the approach reproduced the 570 moves, colour reads, turns and endpoint. The physical board still shows 1 where the prepared route needs 2 at (−55,75).

## One successful opening after twenty failed links

At the centre (44,0,S) a link means a search from home would reach that precise heading if writing stopped. The ant can lose this link long before it actually gets there.

* The [first eight trips with centre openings](report/data/openings.csv) contained 20 joins. Each link was cut again. Across those eight trips the nearest part of the detached circuit moved inward through radii **42 → 38 → 34 → 29 → 27 → 23 → 12 → 10 → 1**.
* A 12-move trip began at 31,797,232,740,276. On its third read, at **31,797,232,740,278**, (1,1,N) read 0. A circuit of 692 poses joined the 12-pose home circuit. The heading opposite the arrival at (1,1) lost contact seven moves later. The centre remained connected.
* The return and the protected path to the centre shared just one cell, (1,0). The return read 2 there facing west. Writing 3 left its turn unchanged. Counting the opening move, nine more moves to home and 252 from home gives **262 moves**. The [calculation](report/code/arrival32.py) yields the first visit at **31,797,232,740,540**, reading 9.
* The next visit came **488 moves later**, reading 0. This opened a link to a western heading (−45,46,W). Three moves later (44,0,N) detached on a square of four poses. After one more move (44,−2,S) read 4. The western heading detached on 804 poses. The ant did not travel to that western site on this trip.

The [last small example](report/examples/centre32.py) starts with just the board two moves before the successful switch. It calculates three itineraries and replays their 988 physical moves separately. These times are **reconstructions from identified starting boards**. We did not forecast the waiting time to the successful trip.

## How a link changes

When connected, protect the frozen path from home up to the target. When disconnected, protect the entire target circuit. A completing return that avoids the target can meet those poses only at the opposite heading on a shared cell. Its first such read of 0 or 4 changes membership. If no such read remains, the result is fixed for this trip. The theorem depends on the reachable-board and path assumptions in the [methods](report/notes/methods.md).

For example, the first centre join at 31,707,021,703,920 survived 66 moves, returned at +69 and failed again at +76. Its partner had detached at +11. The preceding switch at (42,1,E) puts the opening read 1 + 148 + 212 = 361 moves ahead on the following trip. [Examples seven and eight](report/examples/README.md) preserve both boards.

## What the tests established

**Given the starting board of an identified opening trip**, the [conditional calculation](report/data/survival.csv) reproduced all 326 opening histories at 326 different clocks. There were no abstentions. Only 30 targets were connected at home. Of the 300 that lost contact, 69 rejoined at least once and four finished connected. The target and its partner differed on first loss in 34 cases and on closing status in six.

* Of 307 first partner losses, 22 left four poses and six left eight. Four of those 22 and one of those six reconnected. For the actual targets there were no four-pose losses and two eight-pose losses. Neither reconnected. [First-loss table](report/data/first-loss.csv).
* On the 274 later cases the target outcome was secure after a median of six moves, with a median of 154 moves still to go. All 254 non-immediate decisions have an explicit subset of exchanges that gives the other answer one move earlier. This is a mathematical test of robustness. Merely carrying the observed status at +6 forward got 159 of 317 eligible cases right across the full interval. Always predicting loss got 296 on those same trips.
* The [single-board test](report/data/snapshot.csv) matched all 1,618 placement snapshots. Ignoring the digit would have misidentified the next change in 665. Of 13,427 subsequent exchanges across target cases, only 480 flipped membership. The [jump method](report/data/last-change.csv) skipped 12,947 membership inspections while applying all necessary intervening exchanges.
* For all 30 targets still connected at home, the [arrival calculation](report/data/arrivals32.csv) gave the exact subsequent read clock and digit in separate writing replays. Sixteen of their protected routes had no cell in common with the return. Fourteen shared at least one cell. All 24 surviving partner calls also agreed.

**Earlier cell prediction remains open.** There were 336 eligible records, 331 observed first visits and 326 observed switches. The whole-path rule reduced 10,830 candidate records to 7,184 and the additional route test to 6,430. The latter changed 11 exact switch calls, gained two correct answers and lost none, taking 180 to 182. Mean traffic gave 185. A separate existing score using route cost plus the required visits, restricted to whole-path candidates, gave 188. First visits stayed at 243/331. The early survival forecast gave 301/326 against 296 for always predicting loss.

There were **no qualifying new primary C cases after separation**. Inclusive main had three, with one exact switch hit by the whole-path rule. Additional placements had six with two hits. Keep these distinct from already-apart controls. These [pooled scores](report/data/chain-summary.csv) involve overlapping windows from one trajectory. They cannot settle the comparison on fresh primary cases.

## Earlier forecasts and physical watches

The first outer read was at (43,3,S) at 31,041,003,354,926. The first outer switch was at (42,2,S), reading 0 on its fourth visit at 31,104,304,263,416. The first minimum, (48,10,S), had a lower bound of 33 trips. The actual winner had a bound of 37 and took 7,640,522,255 completed trips. The next read detached the tracked heading on 64 poses with 294 moves still to go. All 20 refreshed outer openings matched the conditional calculation. Just one of the chosen targets was still linked at the next home. This separate sample can overlap the centre examples.

The local watch at (45,12,E) read 9 once at 31,240,225,105,721, leaving 0 ready. The marker at (48,10,N) was untouched, as was the opposite heading. From the last home before 32 trillion, the smallest local bound is 44 trips at (45,12,E). The outer minimum is now shared by (41,0,E) and (41,1,S) at 46, followed by (48,10,S) at 47. These are lower bounds on trip counts, with no deadline or implied order of arrival.

[All physical changes](report/data/links.csv) · [From initially detached trips](report/data/physical-survival.csv) · [Refreshed outer openings](report/data/guard-survival.csv) · [Watched cells](report/data/watches.csv) · [Candidate rankings](report/data/refined.csv) · [End-state bounds](report/data/next-bounds.csv)

## Reproduce the checks

[Nine small replays](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-contact-32t-20261225/survival-examples.zip) · [Full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-contact-32t-20261225/ryzen-thirty-two-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

Run `python3 -B report/examples/check.py` or `sh report/lean/check.sh` from this directory for the short examples or proofs. Extract the full archive in a fresh directory for the other checks.

From the parent directory of `report`, use Python 3.11 or later and `shasum`. The nine examples need only Python. The optional native checks use C++20 and create scratch files in `work`. The vector replay covers a trillion moves and can take substantial time with an empty cache.

```sh
python3 -B report/examples/check.py
sh report/verify.sh
sh report/verify.sh --waits --search --vector
sh report/verify.sh --lean
```

The Lean command rebuilds 75 modules with Lean 4.35.0 and runs leanchecker. See the [kernel log](report/data/proof.log), [last-change theorem](report/lean/Last32.lean), [single-board criterion](report/lean/Read32.lean) and [physical arrival theorem](report/lean/Arrival32.lean). The proofs establish conditional implications. The trajectory and applications to concrete boards are checked computationally.

Liam Welsh conducted this study following [Tim McNamara’s slow-grower census](https://github.com/timClicks/turmite-autoresearch). See the preceding [31 trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/links-31t/).

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/contact-32t/) · [Attribution and reuse](../../../REUSE.md)
