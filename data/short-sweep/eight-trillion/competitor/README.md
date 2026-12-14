# How many routes can a rule carry?

Exploratory analysis of the first billion moves. No later exits entered this library. All coordinates are east and north. A turn order records chronological L/R choices, allowing cyclic phase and global reflection. Time runs forward. An edge drawing discards multiplicity and order.

## A long detour

Trial 21-3, `LLRLRRLRLLLLRRRRRRLLLLRLRRLLRRRRLRR`, leaves the blank-start search on a highway of **197,076** moves with drift **(−192,192)**. See the separate entry study for blank ancestry, onset, minimality and the forward-read proof. Its [one-period trace](period-197076.csv.gz) gives 25,632 distinct classes of sites and 50,496 distinct undirected edges modulo this translation. The edge set itself repeats every (−4,4) with just 1,052 edge classes per drawing repeat. A single ordered period spans 48 of those repeats. Winding is −3,269 with R positive.

[The trace check](route.py) reconstructs all visits to each site from translated periods. It checks every turn, displacement, phase index and read count. No site receives more than sixteen departures. Exactly 64 site classes require all sixteen. They force the prefix **LLRLRRLRLLLLRRRR** on a virgin substrate. No shorter cyclic repetition has this prefix. Thus a 16-letter rule can already carry the entire order from a finite seed. A minimum of **1,936** nonzero cells suffices for immediate launch at a favourable phase, for both the 16- and 35-letter rules. This minimisation fixes the infinite order and allows no preliminary moves.

The same sixteen-letter word on a blank board instead takes [a 1,392-move route](period-1392.csv), with drift (−6,6) and translated positions from move 6,428,691. Heading and read join at 6,428,692. [blank.py](blank.py) independently replays the literal word, checks the previous mismatches and compares the translated colours along every future ray. The period is primitive. Rule 61620 is an existing [Langton’s Ant Project](https://langtonsant.es/downloads.php) control. Credit to the project and its volunteers for the archive. A check of two retained project descriptor tables found no positive row with a period and absolute drift proportional by a positive integer multiple to this 197,076 route. [Hashes, row counts and comparison](descriptor-check.txt) cover the two specific snapshots only. Descriptor searches cannot establish priority.

## Transferring a prescribed order

Build a library from 197 exits by the one-billion landmark, the assigned target and the 16-letter control, then add any distinct orders among the [40,724 earlier 272-turn replays](https://github.com/lcww1/turmite-field-atlas/tree/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion/archive). This gives **166** distinct orders. This library is selected on outcomes. Its counts describe constructions, never entry rates.

| Rule | Admitted orders | Different least periods | Of period 272 |
| --- | ---: | ---: | ---: |
| LLRLRRLR | 59 | 26 | 16 |
| LLRLRRLRL | 101 | 55 | 16 |
| LLRLRRLRLL | 101 | 55 | 16 |
| LLRLRRLRLLL | 112 | 64 | 16 |
| LLRLRRLRLLLL | 113 | 64 | 16 |
| LLRLRRLRLLLLRRRR | 104 | 58 | 16 |
| trial 21-3 | 105 | 59 | 16 |

The separate Lean construction establishes infinitely many periods for the first rule, beyond this finite sample.

For a primitive order of length p and displacement D, partition departure sites into classes modulo D. An event at site z + qD and phase i reaches z at time i − qp in the doubly infinite extension. Sort by this clock. Arbitrarily far ahead of any finite initial markings, the complete sequence of turns in each class must be a prefix of the cyclically repeated rule. All library orders pass this nesting check for their source word. We orient reflections with the first fresh turn L.

At an immediate start each actual site sees a suffix of its complete sequence. Colour zero is free if that suffix agrees with a fresh site. Otherwise the site needs one mark, and some phase of the repeated rule supplies it. The cost is additive because the entire path is prescribed. Only finitely many sites lie between the first and last levels of each class. Sliding the start forward by one move removes the first required turn from just the departure site, so we can minimise the count across all phases with a single scan. Rotation or translation of the whole grid leaves this minimum unchanged. We minimise the initial number of marked cells for the turn order, without imposing a particular transient read sequence. Every sufficiently far translate sees the full virgin sequence.

## Files and verification

- [transfer.csv](transfer.csv) gives source, period, drift from north, site classes, required prefix, order hash and minimum counts for each rule length. Empty means incompatible. Route indices are one-based in [orders.csv.gz](orders.csv.gz). A digit after a trial’s hyphen selects its suffix.
- [seeds.json.gz](seeds.json.gz) maps rule and route to a left rotation, starting heading (N,E,S,W = 0,1,2,3) and triples of x, y, colour. The head is at (0,0). The phase and heading together preserve the stated displacement.
- [transfer.py](transfer.py) checks the whole future for every construction by finite ray comparisons. [independent.py](independent.py) checks distinctness and replays all **695** launches beyond their initial support and complete overlap depth. [golly.csv](golly.csv) records all 354 matched Golly 5.0 and CPU states for the 59 eight-letter starts at 1, p−1, p, p+1, 2p and 4p. These hashes cover finite coloured states and head poses. They do not encode visited history.
- Run `python3 -B verify.py` from this directory using Python 3.11 or later. It regenerates all minima and launch plans, replays the examples, verifies the two order extracts and recomputes every recorded state digest. To rerun the native comparison, set BRIDGE to a fresh copy of the Turmite Golly bridge and run `python3 -B bridge_seeds.py NEW_DIRECTORY`.
- [collect.py](collect.py) documents the original extraction from a live trial directory and the earlier atlas archive. It expects the unpacked raw traces. The self-contained check starts from the retained order strings. To repeat the optional descriptor query, supply the pinned volunteer downloads as `python3 -B route.py period-197076.csv.gz FOLDER` with both highways.csv.gz and highways_hist.csv.gz in FOLDER.

