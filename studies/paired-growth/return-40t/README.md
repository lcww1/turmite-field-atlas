# Two ways back to home

Liam Welsh (lcww1) · RLLLLRRRRR · 40 trillion physical moves · 26 December 2026

**The two targets at (43,1,S) and (43,−2,E) reconnected to home.** After seven short-lived joins in the [previous interval](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/traffic-39t/), both targets survived to the next home and the moving ant reached them on the next trip. A later trip brought them back by exchanging eleven poses.

[Illustrated summary](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/return-40t/) · [First return](report/notes/return.md) · [Second return](report/notes/exchange.md) · [Inverse histories](report/notes/reverse.md)

## The decisive turn

The two approaches with the lowest registered bound both read 9, then 0. Of 204 registered approaches across nine circuits, 3 were seen by the first switch. The first switch at (38,2,S) joined the upper circuit for one state. The switch two moves later at (37,1,S) restored the connection. The first physical target reads were at 39,014,883,416,478 and 39,014,883,416,517. Clocks count moves completed before a read. The [short replay](report/examples/return40.py) and [Lean proof](report/lean/Return40.lean) separate actual visits from conditional tests on the two frozen layouts.

## A different return

At 39,117,280,675,316 a twelve-move trip brought an 868-pose circuit to home. It kept 857 of the former long circuit's poses and took eleven from the short one. [The exact exchange criterion](report/lean/Exchange40.lean) assumes the measured cyclic order. The detached piece must have eleven poses for the length to stay fixed.

The [complete-trip census](report/data/survey40.csv) examined 73,252,233,803 trips from the two home cuts. Of 12,961,118,296 twelve-move trips, 52,920,027 had the specified opening colours and 6,376,228 satisfied the cyclic order. Of those, 604,531 preserved the original lengths. Among these, 1 had long length 868, 1 of those had the example's exact twelve reads and 1 of the length-868 transfers carried both specified headings. The family was selected after observing this case.

## Where the growth sequence repeats

We searched independently inside each trillion-move window. The three changes are 4 to 8, 8 to 20 and 20 to 32. Repeated lengths are allowed between changes. Each upper four-cycle touched by a changed turn is counted once per trip. We follow each fixed heading on that square whose site and reflection stay unread. The count of paired headings can exceed the number of starting squares.

| Trillion moves | Touched squares | Pairs at 8 | Pairs at 20 | Pairs at 32 | Distinct starts reaching 32 |
|---|---:|---:|---:|---:|---:|
| 32–33 | 20,554 | 6,650 | 175 | 7 | 3 |
| 33–34 | 20,515 | 6,550 | 140 | 5 | 3 |
| 34–35 | 20,523 | 6,477 | 161 | 2 | 1 |
| 35–36 | 20,570 | 6,642 | 157 | 4 | 2 |
| 36–37 | 20,456 | 6,481 | 168 | 3 | 2 |
| 37–38 | 20,546 | 6,495 | 158 | 8 | 4 |
| 38–39 | 20,517 | 6,567 | 122 | 6 | 4 |
| 39–40 | 20,564 | 6,628 | 143 | 2 | 1 |

The earlier seven windows produced 19 distinct starts. All 19 went on to a physical visit, including the column-43 case in this interval. From the home starting the final growth trip to the home starting the visit trip, its gap was 73,011,595,268 moves. The next longest was 15,562,751,348. The median was 881,407,740 moves. The last window provided a twentieth case at (38,0,S). The next physical trip after reconnection visited both targets in this pair. Its approach also took 332 moves, yet [25 of 64 settings](report/data/contrast40.csv) differed from the column-43 result. This [further comparison](report/examples/contrast40.py) shows why the trip length alone cannot predict survival.

[Search code](report/code/motifs40.py) · [Paired replays](report/examples/growth40.py) · [First subsequent visits](report/data/nextvisit40.csv) · [Return trips](report/examples/nextvisit40.py)

A circuit is followed only while it stays entirely in the upper exterior, max(|x|, y) at least 27, with its reflected partner. A circuit that leaves this region, grows beyond the search limit, or crosses a window boundary can be missed. For a given square a changed turn on its sites is necessary for growth. The survey inspects both possible headings of every switched upper site before each trip and checks every outer colour, previous stamp and end count. The short replays verify selected trips. Exhaustiveness for the seven previous windows requires their separate raw ledgers. The 40-trillion archive includes the latest ledger and all selected examples. Neither the observed returns nor the intervention proportions establish a universal return law.

## The twelve edited histories

The [recovery method](report/notes/reverse.md) crosses the two points where the earlier calculation lost alignment. Each candidate is continued for up to twenty blocks of at least ten billion moves, stopping on whole trips. The new budget failures total 0 of 12. Earlier measured prefix counts still exclude all twelve. These alternative histories are separate from the physical run.

## Physical checks and timing

The Ryzen resumed at (4,4,N) at 39 trillion, 56 moves into a trip. Its previous home was 38,999,999,999,944. At 40 trillion the pose was (2, 0, 2) with north, east, south and west numbered 0 through 3. The last complete home was 39,999,999,999,996. [Endpoint checks](report/data/checks.csv) give 0 perimeter departures and 0 departures on the reverse route. Of 32 departures at the 352 gate cells, 8 exited outward. Side 152 persisted. The [conditional 570-move test](report/data/conditional.csv) passed on all 101 copied fields. There was no natural side-153 arrival and no physical 153-to-154 interval to time.

### The eastern gates

[Two trips](report/examples/strip40.py), 892 and 596 moves long, accounted for eight exits at the inner gates. Each reached column 47. At (47,14) and (47,13) the digits advanced from 8 to 9 to 0. All three digits turn right. The first trip changed a different route at (46,11) and (47,12).

For entries from the west at rows 11, 13, 15 and 17, the minimum number of imposed entries to reach column 48 dropped from three to two. The unique shortest pair enters (46,11,E) twice. On the second local passage the ant reaches (48,13,E) in four moves. The test preserves five specified cells between passages except for the first passage's own writes. At other entry rows the bound can be shorter. The [conditional call](report/forecasts/strip40.txt) supplies no mechanism or date for the second entry. From the end of the second trip through 40 trillion, the number of subsequent physical departures on those five cells was 0.

### Timing

Both reduced walks matched all 100 ten-billion-move endpoints. The 338-site stream also matched 1,245 departures. The early site record correctly called both switch reads and both target reads on the following trip before the corresponding physical records arrived. The second successful return was reconstructed after it occurred. In the [primary stream](report/data/timing40.csv), 3/110 calls and in the [338-site stream](report/data/readtiming40.csv), 7/232 calls were ahead of a subsequent physical sample. Of the primary event calls with a later register row, 1/10 passed [both timing tests](report/data/advance-test40.csv). Late matches count only as replays. The samples compare recorded checkpoints and register clocks, not continuous wall-clock execution.

## Downloads

[Six short replays](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-return-40t-20261226/return-40T.zip) · [All examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-return-40t-20261226/history-examples.zip) · [Full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-return-40t-20261226/ryzen-forty-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

The repository includes the short replays, Lean proofs, code and selected evidence. The full archive also supplies the physical ledgers, restart files and complete verification inputs.

## Checking the full archive

Run the Python examples from the examples folder with Python 3.10 or later. Run the full archive from the directory containing report with Python 3.13 and a C++20 compiler. Use a fresh work directory. The default command is sh report/verify.sh.

- --lean builds and kernel-checks all 106 modules with Lean 4.35.0.
- --deep reconstructs the twelve homes and repeats the long reverse runs.
- --exchange repeats the twelve-step census across the entire trillion.
- --forecast regenerates both transcripts from the starting field.
- --ledger replays the physical trip selection.
- --waits, --vector and --search repeat the ancillary comparisons.

The [protocol](report/input/protocol.md) records the starting questions. The twelve-step census and six-site comparisons are exploratory follow-ups. Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch) that motivated the study.

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/return-40t/) · [Attribution and reuse](../../../REUSE.md)
