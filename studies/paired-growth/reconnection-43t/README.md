# How many turn changes reconnect home?

Liam Welsh (lcww1) · RLLLLRRRRR · 42 to 43 trillion physical moves · 26 December 2026

A single shortest-path calculation finds the fewest reflected pairs that reconnect home to a chosen pose, however many circuits are involved. The [earlier 13-pair case](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/order-42t/) had just one shortest solution. Here a brief connection to column 48 left **eight different shortest repairs**, each requiring twelve pairs. Only eight pairs are indispensable in every repair.

[Study page](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/reconnection-43t/) · [Proof and examples](report/notes/routes.md) · [Small replays](report/examples/README43.md)

## Three ways a connection can behave

* [Eastern route](report/notes/east.md). Two visits prepared a six-move passage to column 48. Home lost the route two moves after gaining it. A detached circuit of 28 poses explains why the next arrival is difficult.
* [Centre](report/notes/centre.md). A one-move connection at 42,632,966,894,482 preceded the actual visit by 66,149,191,046 moves. Later a four-move trip near the origin brought the centre back again.
* [Northern gates](report/notes/north.md). Five of 21 choices decide access to (−6,46,N) on this board. All 2,097,152 settings matched the rule. The next physical trip made sixteen gate visits, all turning right.

## A test beyond two circuits

We used every complete home trip with at least one departure satisfying max(|x|, y, −1−y) ≥ 27. The [physical logs](report/data/frame-count.csv) contain 1,117,082 such departures. They came from 50,014 complete trips. We found no partial trips or duplicate frames. Both middle departures changed the turn in 6,641 of them. In each of these we kept those two changes and tested restorations of the other reflected pairs on the final frozen board. The target was the original upper middle pose. This selection favours long excursions. It does not estimate frequencies among all home trips.

| Selection or outcome | Trips |
|---|---:|
| Complete trips reaching the outer region | 50,014 |
| Both middle departures changed their turn | 6,641 |
| At least three old circuits involved | 6,641 |
| Target still reachable without repair | 1,552 |
| At least one pair needed | 5,089 |
| More than one shortest set | 1,522 |
| Indispensable count below the minimum | 2,189 |
| Positive minimum with no indispensable pair | 117 |
| Opposite heading impossible to reach | 2,676 |

The highest minimum was 22 pairs, first at 42,182,714,170,524 in a trip of 380 moves touching 16 circuits. The largest number of circuits in any eligible case was 61. For every trip, a full-board replay verified a shortest solution. For the opposite heading, the old circuit test and a separate search agreed in every case. The [distance table](report/data/bydistance43.csv) and [individual results](report/data/routes43.csv) give the counts. Outcome rows can overlap.

Where there were at most nine optional pairs, we tried every setting for both targets (25 trips and 6,224 settings). A separate ten-million-move control near the origin and farther out tested another selection of [46,227 small cases](report/data/pilot43.csv), covering 728,996 settings. The two selections can overlap.

## The physical walk and the 570 moves

The Ryzen completed 100 blocks of ten billion moves, ending at (0,0,N). From the reference home at 41,999,999,999,992 through the home at 43,000,000,000,000, it completed 73,252,251,504 trips. Side 152 and all 20,064 visited sites were unchanged. There were 54 departures at 34 of the 352 [gate sites](report/data/gates43.csv). None went out through its gate. Four [northern gate poses](report/data/laterGates43.csv) have now read 8, 9 and 0. The next visitor at each would read 1 if the digit remains unchanged. There were no perimeter or reverse-path departures.

The [101 checkpoint tests](report/data/conditional.csv) on copies all passed. Imposing the approach from (−56,0,N) takes 152 moves and prepares (−55,75) on departure 150. From the resulting side-153 pose (−56,76,N), all 570 predicted reads and turns lead to (77,−77,S) at side 154. **The natural transition remains untested.** A physical arrival at 153 must precede the test of the interval to 154.

The [first registered switch](report/notes/centre.md) occurred at (43,1,S) after reads 8, 9, 0. The initial lower bound was 30 trips. The actual number was 46,366,192,036. We found 11 openings across successive guard definitions. The physical walk made 14 [upper departures at x ≥ 45](report/data/strip43.csv), reaching column 46. We tried imposed arrivals in column 45 on even rows 0 through 18, starting from the final digits. [One entry on row 4](report/data/shortest43.csv) reaches (48,7,E) six moves later. Excluding row 4, two consecutive entries on row 10 reach (48,9,E). Row 6 alone takes four further entries. Other visits could change these [conditional routes](report/data/drives43.csv).

## What to watch next

The [next guard](report/data/next-seeds.csv) has 11 circuits, 932 poses and 197 approaches. The lowest [bound](report/data/next-bounds.csv) is 43 completed trips. Five approaches have that bound. The [chain check](report/data/chains31.csv) eliminates (48,8,S) as a first switch, because (48,9,E) must turn first. That leaves (40,1,E), (40,2,S), (46,6,S) and (48,9,E). The last two need just 9 then 0. These bounds leave the waiting time open.

For the [separate guard including the detached eastern loop](report/data/eastNext43.csv), the possible first switches on that loop are (44,4,S) with a lower bound of 47 trips, (45,5,S) with a lower bound of 47 trips, (46,6,S) with a lower bound of 43 trips, (47,7,S) with a lower bound of 47 trips. Recompute if another member of this family switches first.

**Watch (46,6,S) in particular.** It is the only remaining candidate shared by the two shortest lists. If it opens the eastern loop first, the new frozen turn reaches (48,7,E) in three moves. The ant itself turns west on the opening read. Record the first loss of the link, whether it survives until home and the first physical arrival separately.

## Timing and validation

The two [forecast transcripts](report/forecasts/prestart.txt) began before the physical run. Only 1 primary and 6 site records were already saved at launch. Using the last checkpoint and link in a separate subsequent sample, 113 of 113 [primary records](report/data/timing43.csv) and 345 of 345 [site records](report/data/readtiming43.csv) were ahead. The latter cover 1,020 departures. The stricter [primary receipt test](report/data/advance-test43.csv) passed 13 of 13 timed event calls. These samples measure timing relative to the recorded streams. They cannot date every Ryzen instruction.

At 42.63 trillion the Ryzen reported severe memory pressure and the stream of checkpoints paused. The original Ryzen job remained active and supplied the final record. An independent M5 continuation from the same checkpoint agreed at all [38 common states](report/data/companion43.csv), including all cell counts, last-write times, pose and home counters. Its [outer, link, focus and side logs](report/data/companionLogs43.csv) agree after ignoring the local focus image index. This uses the same walker with updated restart metadata. A separate [Cartesian implementation](report/code/independent.cpp) replayed all [100 blocks](report/data/vector-blocks.txt) with 597 selected intermediate fields.

## Downloads

[Short replays](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-reconnection-43t-20261226/reconnection-43T.zip) · [All examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-reconnection-43t-20261226/history-examples.zip) · [Full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-reconnection-43t-20261226/ryzen-forty-three-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

The repository includes the short replays, Lean proofs, code and selected evidence. The full archive also supplies the physical ledgers, restart files and complete verification inputs.

## Checking the full archive

From the directory containing report, use Python 3.10 or later, a C++20 compiler and shasum. The Lean check uses Lean 4.35.0. Keep a fresh sibling work directory for transient files.

```sh
sh report/verify.sh --routes
sh report/verify.sh --lean
```

The default checks compare the hashes, validate the restart, replay the small examples and enumerate all northern assignments. The routes option also replays all eligible home boards against the physical outer reads. The prefix option repeats the ten-million-move test. The forward and rewind options recover the three centre boards and the northern and eastern boards respectively. The capture, forecast, ledger and vector options redo substantial computations. See the [verification script](report/verify.sh) for the exact flags.

The [protocol](report/input/protocol.md) preceded the run. The proof, candidate classification and historical explanations are follow-up analyses. Python and C++ check the connection of the compressed graphs to the recorded digits. The Lean certificates prove statements about the graphs with explicit hypotheses.

Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch) that motivated this work.

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/reconnection-43t/) · [Attribution and reuse](../../../REUSE.md)
