# Eight cells control the two southern exits

At the upper gate of the 19-letter walk `LLRLRRLLLRLLLLLLLLL`, inspect just rows −2 and −3 and columns x−7 through x−4. In this small rectangle, **four colour patterns propagate across columns under 40 possible contact scripts**. Each script forces the two observed downward exits from the rectangle, with exactly six inherited colours in the next rectangle. We verified the local motion, inheritance and a conditional non-translation result in Lean. The contacts arriving from the rest of the pocket are still a dynamical hypothesis.

[Lean protocol](Ports.lean) · [Transfer](Validity.lean) · [Conditional theorem](Consequence.lean) · [Kernel replay](proof.log) · [Data and reproduction](README.md)

## The physical question

Use the [established half-turn frame](https://github.com/lcww1/turmite-field-atlas/blob/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions/columns/METHOD.md). A crossing starts when the head first reaches column x. After a deterministic lead it stands at $(x-6,x-92)$ facing south. It can make a long, irregular excursion in the upper pocket. The open problem is to show that it enters the right lower passages indefinitely. The smaller machine described below removes part of this uncertainty by computing the two downward exits from a list of *incoming* contacts.

A call begins when the walker enters the eight cells. It ends at the first step outside them. The surrounding walk may take any time and change other sites before the next call. Relative columns are fixed throughout each crossing. In each row the numbers below are old colours from west to east.

| State | Row −2 | Row −3 | Predicted occurrence |
|---|---|---|---|
| E | 10 6 5 4 | 10 8 5 4 | Ordinary even |
| E′ | 11 6 5 4 | 10 8 5 4 | Two columns after a reset |
| O | 10 8 5 4 | 12 8 5 4 | Ordinary odd |
| O′ | 13 10 4 4 | 12 8 5 4 | Immediately after a reset |

Use $D_j$ for entry at $(x-j,-2)$ southbound and $N_j$ for entry at $(x-j,-3)$ northbound. $W$ enters eastbound at $(x-7,-2)$ from the west. Use $B_j$ for exit at $(x-j,-4)$ facing south and $U_j$ for exit at $(x-j,-1)$ facing north.

| Start | Supplied entries in order | Forced exits in order | Durations in moves | Next |
|---|---|---|---|---|
| E or E′ | $W^k,D_6,N_5,D_4$ | $U_7^k,B_6,U_5,B_4$ | $k$ singles, then 4, 12, 4 | O |
| E or E′ | $W^k,D_6,N_5,D_6,D_6,D_6$ | $U_7^k,B_6,U_5,U_5,U_5,B_4$ | $k$ singles, then 4, 12, 2, 2, 4 | O′ |
| O | $D_7,D_7,N_6$ | $U_6,B_5,B_5$ | 2, 4, 6 | E |
| O′ | $D_5,N_6$ | $B_5,B_5$ | 4, 6 | E′ |

Either even script works for every $0\le k\le9$ from E and $0\le k\le8$ from E′. This gives $2(10+9)+2=40$ scripts. Their utility for a proof is that **the location of a reset and the number of west contacts need not be predicted exactly**. As long as the incoming contacts remain in this larger language, the two southern exits hold. No completeness claim is made about the language.

Each west contact touches only the top left cell, which falls outside the next box. In the 12-move local return through $N_5$ that same cell must support two successive left turns. The permitted counts place both reads among colours 10 through 18, 0 and 1. The last two are important because cycling past 18 preserves the next two left turns. This explains why varying $k$ leaves the transferred six colours intact. The proved bounds are sharp for these two script shapes. At $k=10$ from E or $k=9$ from E′, the prescribed 12-move return exits early through $U_7$ after eight moves. One extra west contact makes the return exit there after only four moves. With still larger counts the sequence of single northward deflections already fails during the west contacts. This excludes those *scripts* and makes no prediction about the eventual departure of a walk that leaves them. In fact the first failed west contact itself exits through $B_6$ after seven moves. See the [short counterexamples](cutoff.log) and [their direct replay](cutoff.py).

The long even script sends the ascending return back out to the north. A later series of three descending entries selects the alternative odd state. The external distance travelled between these visits can be large.

## What the kernel checks

The proof uses the original physical motion definitions from [GateBridge](https://github.com/lcww1/turmite-lean/blob/b540e60e23b4f4d7cb036508c5cb5b643829d8e8/studies/short-sweep/decisions/columns/proof/GateBridge.lean). The local check is on the exact 19-colour update. It does not identify colours that happen to turn the same way.

1. `checked` exhausts the 40 scripts by kernel evaluation. It verifies all pre-exit locations, the first exterior pose and the next two-row pattern after shifting the box by one and supplying two 4s. The equivalences in `sharpEven` and `sharpAfter` cover every natural west count.
2. `physical` transports the check to any translation of the box on any board agreeing on the eight cells. Between calls the external board can change freely if those eight colours are retained. `preserve` proves this agreement for physical segments avoiding the box. `nextPhase` moves the statement to the translated box.
3. `follow` composes the local calculation with physical walks outside the box. The input `feed` must provide the next contact while staying in the prescribed larger region and avoiding the rectangle before entry. At the end it must supply the lower passage to the original bottom gate. Each continuation has access to the exact duration and exit of the local call only through implications discharged by the local theorem.
4. `advance` transports the surrounding exterior and proves that the next gate has the next local pattern. The final 181 steps and the next lead avoid the old box. The new right pair lies in the reference exterior.
5. `noHighwayOfContacts` concludes that every eventual positional translation with positive lag is impossible under `Exterior`, `Paint` and `Supplies`. The first two concern the known reference calculation. `Supplies` asks for an admissible sequence of incoming contacts and the corresponding excursions away from the box, including confinement in the larger rectangle and the terminal lower segment, at each reachable prepared gate. This is still open. The theorem does not prove that the ant from blank satisfies those conditions indefinitely. It only restricts contacts inside the small box and confinement inside the larger rectangle. It does not exclude other crossings of row −4 outside the small box.

## Where the two 4s come from

[refresh.py](refresh.py) checks the initial E′ state at the actual blank approach to the first upper gate at x = 140. It follows the exterior calculation through x = 315, skipping the interior exactly as specified in the earlier study. Every new right pair equals 4,4.

For x ≥ 316 the pair could only have been touched by the five columns $j=x-4,\ldots,x$. At the tested latitudes the fixed begin, top and bottom pieces cannot contribute there. Each climb copy has a departure latitude $a-j+4r$ with $189\le a\le196$. Reduce $x,j$ by twelve and the copy index $r$ by three. The phase remains fixed and labels map in chronological order. The first three copies in the larger column lie too low to meet the pair. The last three in the smaller column lie too high. Hence the two histories descend to the verified panel. This finite template verification is external to Lean and relies on the earlier exterior construction.

## Local forecast and its scope

After examining x = 140 through 499, archived examples and the reset mechanism, I wrote a [forecast](forecast.md) and saved its [digest](forecast.sha256) before running the dense eight-cell instrument. For $b=90+3\cdot2^m$ with $m\ge4$, the strict forecast has a long even script at b, O′ at $b+1$, E′ at $b+2$. On even crossings from $b-2$ through $b+8$ the west count is zero. All other even crossings have three. The forecast uses only six of the 40 checked scripts.

**All 7,692 forecast columns from 500 through 8,191 matched the entire entry board, ordered contacts and local reads.** Among those, 20 already had a full stream in the earlier two studies. There were 7,672 without such a stream. This is a new test of a local property on an already traversed interval. The original durations and long returns were known. It does not predict the full clock, and the local timestamp is not an externally registered plan.

| Initial pattern and calls | Frequency in the 7,692 columns |
|---|---:|
| E, $k=3$, short | 3,822 |
| E, $k=0$, short | 16 |
| E, $k=0$, long | 4 |
| E′, $k=0$, short | 4 |
| O | 3,842 |
| O′ | 4 |

The [contact checker](contacts.py) also projects the 420 archived early crossings and 14 archived break-test crossings onto the two rows. Those streams test the entries and actual reads, without inferring unvisited colours. The independent strip instrument is what checks all eight initial colours on every column through 8,191. The 35 selected independent traces also agreed, including both crossings at the defect and the three overlaps with the break study. Over all sources 8,134 distinct columns were checked on contacts. [Measurements](strip.csv.gz) · [Numerical checks](contacts.log)

A useful next proof step is to bound the number of eastward arrivals at the top left cell before the first $D_6$ and to force the narrow menu of other arrivals. The full 40-script calculation gives room for deviations from the successful six-script forecast.

## How many ways can the rectangle work?

A separate, broader calculation lets the exterior pick any entry consistent with the parity of the incoming axis, constrains the two southern exits and the northbound return as above, forbids escape to the east and demands one of the two opposite-parity patterns in the next box. There is no initial limit on the number of calls. **Exactly 2,134 pairs of a starting board and an entry word pass this local test.** They use at most 33 calls and at most 52 moves inside the box. Waiting between calls is unconstrained. Neither number bounds the full crossing time.

[All accepted words](catalogue.csv.gz) · [Python graph](catalogue.py) · [Graph counts](catalogue.log) · [Independent C++ graph](crosscheck.cpp) · [Second counts](crosscheck.log)

| Start | Reachable states | Can still finish | Accepted next states and counts | Max calls | Max local moves |
|---|---:|---:|---|---:|---:|
| E | 15,416 | 71 | O 68, O′ 1,080 | 33 | 52 |
| E′ | 15,404 | 69 | O 58, O′ 860 | 32 | 51 |
| O | 97,559 | 30 | E 55 | 12 | 30 |
| O′ | 71,559 | 26 | E′ 13 | 14 | 31 |

At each move the arrival axis and the parity of the sum of the coordinates both alternate. From the given vertical start this forces vertical arrivals on even sums. At even x the possible entries before a southern exit are $D_4,D_6,W$. At odd x they are $D_5,D_7,V$, where $V$ enters eastward at $(x-7,-3)$. After the first southern exit the prescribed next entry is $N_5$ at even x or $N_6$ at odd x. The same menu of arrivals from the north or west resumes after any subsequent north or west exit. The second southern exit ends the local word. In the CSV, primes appear as plus signs. An exit code records distance west, minus row, then heading.

A state stores eight colours and a stage indicating before, awaiting or after the lower return. Both programs start with one board and generate successors until no reachable state is new. A path that exits through a forbidden side is rejected. A word is accepted only when the shifted board, with the two fresh 4s, equals the required next pattern. Tracing edges backwards from acceptance leaves the states in the third column. Those states form a directed acyclic graph in every case, so counting paths is exact. Python uses a topological sort and lists the words. C++ uses Cartesian vector turns, a base-19 board index and a recursive cycle check. They agree on every number in the table. This is a finite external calculation. Arbitrary connections through the exterior can overestimate what is physically possible from blank.

### A return can recover after the first cutoff

For E′, nine initial west contacts cause the original 12-move return to exit after eight moves at $U_7$. Two more west contacts, now taking one and five moves respectively, finish at $U_5$. A final $D_4$ gives the required $B_4$ and transfers to O. The corresponding initial west count for E is ten. Thus strict failure of the original script need not spoil the gate. [Repair.lean](Repair.lean) checks these two additional local witnesses separately from the 40 scripts of the conditional theorem. Both appear in the larger census. Their physical realisation from blank is open.
