# Does a growing loop get harder to reach?

Liam Welsh (lcww1) · RLLLLRRRRR · 44 to 45 trillion physical moves · 26 December 2026

**The number of alternative turns cannot rise under the paired test. The cost of making those turns can.** On 85 matched boards that cost rose 46 times. It still gave little guidance about how long the ant would wait for another connection.

[Study page](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/loop-access-45t/) · [Methods and proof](report/notes/price.md) · [Small replays](report/examples/README45.md) · [Previous study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/loop-growth-44t/)

## Predicting exactly which loops detach

A frozen board shows the circuit an ant would follow from home if the colours stayed fixed. A write can join a separate loop to that circuit. We called a two-move loss when every original pose remained connected for one more departure, then all were gone on the second. Each pose includes its heading.

The [formula from 44 trillion](report/lean/Growth44.lean) predicted all **104 of 104** such losses. All 728 other eligible openings received negative calls. Every predicted length and cyclic order matched. The four-cell test identified exactly the 63 gains of four poses. Twelve positive cases incorporated a third circuit. The largest gain was 120 poses, from 4 to 124, at 44,302,020,045,245.

| Outcome | First 500 billion | Second 500 billion | Total |
|---|---:|---:|---:|
| Openings | 404 | 428 | 832 |
| Two-move detachments | 50 | 54 | 104 |
| Other openings | 354 | 374 | 728 |
| Two-move gains of four | 33 | 30 | 63 |
| False alarms or misses | 0 | 0 | 0 |

All 100 files of positive and negative forecasts were registered on the Ryzen before their respective 10-billion-move blocks. Each file was generated on the M5 from the 44-trillion starting state. The protocol groups openings by the clock of the preceding home. This is a forward test on one deterministic trajectory. The exact cyclic order is implied by the registered rule and checked from the pre-opening board. It was not separately stored in each JSON file.

The physical ledger recorded 1,115,750 outer departures on 50,178 trips. Of 1,623 upper-region turn changes, 832 inserted loops on 390 trips. Across these openings, 62 retained every original pose continuously to home, 16 kept a proper nonempty prefix and 754 kept none. Twelve openings regained at least one lost pose by home. The 9,936 original pose occurrences include 787 uninterrupted survivors and 126 recovered by home.

[Protocol](report/input/protocol.md) · [Receiving log](report/raw/block-receipts.csv) · [Digests](report/data/receipts45.csv) · [All calls](report/data/calls45.csv) · [Scores](report/data/test45.csv) · [Survival](report/data/span45.csv)

## How the ant got to column 45

At 44,461,426,133,233 a read of 0 at (43,8,E) opened the eight-pose loop containing (45,8,E). A cut four moves later left 28 poses. Another opening and cut on that same trip left 36. Only five further departures touched any of their 25 sites before the eventual opening trip. Two of those reads, 8 then 9 at (39,8,E), left that site ready to switch.

| Departure clock | Read | Effect on the 36 poses |
|---:|---|---|
| 44,841,265,011,917 | 0 at (39,8,E) | All connected |
| 44,841,265,011,929 | 4 at (37,4,W) | All detached in a 60-pose loop |
| 44,841,265,011,931 | 0 at (38,3,E) | All reconnected and retained to home |
| 44,841,265,012,401 | 5 at (45,8,E) | Ant physically arrived on the next trip |

The final arrival was 484 moves after the opening at (39,8). Looking only at the closing home board would have missed the temporary loss. The separate 32-pose loop through (48,7,E) remained detached.

[Seven switches](report/data/column45.csv) · [Intervening reads](report/examples/column45.csv) · [Replay](report/examples/column45.py) · [Physical comparison](report/code/column_check45.py)

## What growth changes

At home after each two-move loss, compare the actual board with a copy restoring just the opening and cutting sites. Keep the original poses as targets. In 19 of 104 cases the enlarged circuit had already changed by home. The other 85 pairs, spanning 81 trips, passed both order checks.

| Minimum route cost after growth | Lower | Same | Higher |
|---|---:|---:|---:|
| Alternative turns to any original pose | 10 | 75 | 0 |
| Visit cost to any original pose | 21 | 18 | 46 |
| Alternative turns to any rectangle exit | 0 | 79 | 6 |
| Visit cost to any rectangle exit | 0 | 70 | 15 |

An alternative turn costs one in the first metric. In the second it costs the visits its digit needs to switch. Costs are independent on each departure. [Barrier45](report/lean/Barrier45.lean) proves the unit bound under the stated graph conditions. [Price45](report/lean/Price45.lean) shows how to split the price into two possibilities. Use the paid entrance opposite the cut or take the cheapest route that avoids that edge. Of 46 increases, the avoiding route was cheaper 37 times, tied seven times and cost more twice. Changing only that entrance price to one erased all increases. The exit rows are exploratory. A route to any edge need not extend the actual square.

[Pairs and exclusions](report/data/eligibility45.csv) · [Costs](report/data/paired45.csv) · [Trip totals](report/data/costs45.csv) · [Entrance prices](report/data/entrances45.csv) · [Replay boards](report/examples/price45.csv)

## Repeated growth and waiting times

Of 85 pairs, 83 enlarged loops lay entirely inside the logged outer band. Before 45 trillion, 75 of those reconnected and 72 saw an actual departure from an original pose. The others are censored. Six next connections produced another qualifying enlargement. Two chains grew three times, **4 → 8 → 12 → 16** and **8 → 16 → 24 → 28**.

For the first chain, the last two enlargements each added five to the visit cost. On the two closing boards, restored and actual prices were 9 → 14 and 1 → 6. The intervening change of −13 outweighed both increases. The two openings were 36,776,934,601 moves apart.

Pooling 40–45 trillion for context gave 30 consecutive pairs in 27 chains. Their summed paired effects raised visit cost in 25, left it unchanged in three and lowered it in two. The corresponding turn counts stayed level in 25 and fell in five. This retrospective analysis includes the earlier four trillion moves only as context. Links can share an opening.

For an exploratory check, allow 100 billion moves from each closing home. Of 77 tracked cases with that much follow-up in the new interval, 61 reconnected and 53 reached an original pose. Compare disjoint windows with equal turn counts and different visit prices. The lower-price loop reconnected sooner in 73 comparisons and the higher-price loop in 82. Seven pairs had neither return within the window. The earlier interval gave 1,965 versus 1,868, with 245 unresolved. The direction did not persist. Comparisons reuse observations, so these counts are descriptive. There is no reliable clock here for side 153.

[Follow-up](report/data/followups45.csv) · [Chains](report/data/chains45.csv) · [Repeated costs](report/data/links45.csv) · [Windows](report/data/windows45.csv) · [Comparisons](report/data/direction45.csv) · [Historical sources](report/data/sources45.csv)

## The walk at 45 trillion

The Ryzen stopped at home facing north after 73,252,361,502 complete trips since 44 trillion. The side is still 152. There were no departures on the 352 gates or reverse path. On all 101 checkpoint copies, imposing the approach led to the required entry after 152 moves and then the predicted 570 moves from side 153 to 154. The natural interval remains untested.

None of the five monitored poses became connected or was read. The leading candidate for a first opening of the (48,7,E) loop is still (46,6,S), needing reads 9 then 0. Its conditional lower bound rose from 31 to 37 complete trips. This bound starts afresh from each board and applies until a competing switch changes the protected circuits. Recompute after any such switch. It gives no expected arrival date.

[Physical checkpoints](report/data/checks.csv) · [Imposed tests](report/data/conditional.csv) · [Eastern candidates](report/data/eastNext45.csv) · [Restart](report/resume/forty-five-trillion.head)

## Downloads

[Short Python replays and Lean proofs](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-loop-access-45t-20261226/loop-access-45T.zip) · [All examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-loop-access-45t-20261226/history-examples.zip) · [Full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-loop-access-45t-20261226/ryzen-forty-five-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

The compact pack contains six paired comparisons, the column 45 sequence and both new Lean proofs. Use the full archive for the complete ledger, restart and verification inputs.

## Timing and verification of the full archive

The three older forecast streams share a reduction. They held one primary record, three site records and one five-pose record at dispatch. Later physical samples were still behind 8 of 100 primary calls, 30 of 342 site calls and 8 of 100 five-pose calls. These are weaker timing checks. Treat the rest as retrospective. None enters the 100-block registration score above.

[Primary timing](report/data/timing45.csv) · [Site timing](report/data/readtiming45.csv) · [Five-pose timing](report/data/connectionTiming45.csv)

From the parent of report, use Python 3.10 or later, a C++20 compiler and shasum. The optional Lean check uses Lean 4.35.0. The archive contains 129 proof modules. The new proofs concern finite graphs under explicit hypotheses. The writing walk, the conversion to graphs and all empirical conclusions have separate computational checks.

```sh
sh report/verify.sh
sh report/verify.sh --lean
sh report/verify.sh --reverse --context
```

The reverse check starts from later physical checkpoints and reconstructs all eight example boards using full visit counters. The context check recalculates the 325 historical costs. The forecast, ledger and vector options run longer computations. See the [verification script](report/verify.sh).

Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch) that motivated this work.

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/loop-access-45t/) · [Attribution and reuse](../../../REUSE.md)
