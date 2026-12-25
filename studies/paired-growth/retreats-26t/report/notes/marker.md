# What the blank board rules out

**RLLLLRRRRR · Liam Welsh (lcww1) · 24 December 2026**

The [25-trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/memory-25t/) found a controlled retreat of the circuit through (48, 10, N). At 15,585,995,662,900 the measured walker takes 588 moves to return home. Two edits, each balanced on its own row and reflected across y = −½, preserve all 588 poses and turns. Together they change the return radius from 41 to 46. We wanted to know which parts of this construction the blank walk forbids.

## An unlimited exclusion of the original edit

At every home of the blank walk, for each nonzero even x, the following alternating sum must vanish modulo ten.

```
digit(x,0) − digit(x,1) + digit(x,2) − digit(x,3) + …
```

Consider the number of departures at each site before reducing it to a digit. In an even column, arrivals at even y are vertical and those at odd y are horizontal. An upper-half vertical arrival has a preceding departure in the same column. The only possible exception would be an arrival heading north across the axis. That can occur only at home in column zero. Conversely every horizontal arrival at odd y ≥ 1 produces a vertical step that stays in the upper half. At home those pairs are complete.

[UpperColumn.necessary](../lean/Column26.lean) handles the pending head explicitly. The cutoff need only cover the final nonzero support. There is no restriction on earlier extent, time, trip size or return number. The old whole-column check misses the obstruction because reflection cancels the two halves.

| Original change | Compensation | Violating upper column | Residue |
|---|---|---:|---:|
| A at (47, 10), 7 → 1 | (28, 10), 6 → 0 | 28 | 4 |
| B at (47, 8), 8 → 0 | (50, 8), 2 → 4 | 50 | 2 |

[Edited.impossible](../lean/Edited26.lean) checks the two actual columns. Either full column, including zeros above y = 75, suffices to rule out a reachable home board even if all other cells are changed. This upgrades the earlier time-limited exclusion. The three older constructed height-four examples also violate the new test. Their recorded trip replays are still correct.

## Repairing the example

First put the compensations at (5, 10) and (5, 8), changing 9 → 5 and 7 → 5. Both columns involved now have odd x. The board passes the even-column test and still retreats. A second control keeps the alternating residue of **every** upper column identical to the measured board, including every odd column.

| y | x = 47 | x = 29 |
|---:|---|---|
| 13 | 7 → 5 | 8 → 0 |
| 10 | 7 → 3 | 6 → 0 |
| 8 | 8 → 0 | 8 → 6 |

Reflect every edit. In each row the two changes sum to zero modulo ten. The changes in either upper column cancel with alternating signs. Both repairs preserve the entire path. Only the reads at offsets 269 and 318 differ. The link opens at offset 267 and closes at 269, leaving the same eight-pose circuit. [Code](../witness/columns.py) · [All twelve replays](../data/columns.csv)

This shows why the new invariant alone cannot prove that the marker always keeps its ground. Passing a necessary test does not establish reachability.

## A two-cell test at home

The edited eight-pose circuit requires a left turn at A = (47, 10) and a right turn at B = (47, 9). Its westbound arrival at A steps south to B, and its northbound arrival at B steps east.

In a completed trip every southbound passage from A to B contributes one visit to each cell. The difference in their visit counts is exactly the number of departures from A towards the north minus the number of arrivals at B from the south. These last two indicators are each zero or one. The [Lean proof](../lean/Marker26.lean) uses injectivity of the frozen step, simplicity of the return trip and the digit update rule. Starting at equality, the digits differ at the next home **if and only if** the trip uses just one of those two upward passages.

The [nine trips](../data/paired-sites.csv) that touched the pair each visited both sites. Three passed straight down. Three went north around the square to the west and three around the square to the east. The corresponding departure clocks differ by one or three. The frozen three-edge detour is a sufficient condition in the theorem. The two cells started at zero and have stayed equal at home.

This is a prospective test. Watch the incoming northbound pose at B and whichever arrival at A will depart north. When A reads 9 that arrival is westbound. A first unmatched passage would break the digit equality. It need not immediately break turn equality because both 9 and 0 turn right. A retreat would require further evidence.

## What happens between homes?

The physical counts of seven cells can be checked at every move without storing the full history. If a counter has equal values at both ends of a block, no writes to that cell occurred in between. Replaying all blocks with any increase gives the ordered writes. The earlier archive supplies the padded blank-to-two-trillion ledgers and the consecutive trillion intervals supply the rest. Every repeated seam has matching clock, pose and local counts. Every stored field used for the scan has total count equal to the physical clock.

The [event list](../data/local-events.csv) records clocks before departures. The new digit takes effect at clock t + 1. There are just four clocks with A left and B right, 7,988,598 and 9,388,238,106,279 through 9,388,238,106,281 inclusive. At these times the next cell (47, 8) reads 0 or 5 and would turn right. The edited circuit needs it to turn left.

[All constant intervals](../data/seven-states.csv) · [Count coverage](../data/local-blocks.csv) · [Verifier](../witness/seven.py)

Among the seven required turns, the A/B pair is the unique smallest subset inconsistent with every sampled and intervening home. Over **all** physical clocks, no two of the required turns suffice. Four different triples exclude the loop, including the three cells at x = 47. This finite result covers all completions giving that ordered circuit, independent of the balancing choices. Other retreats and later clocks remain open.

The short verifier checks the exported counters, events, subsets and controls. The archive also contains the paired endpoint ledgers for all active intervals. The expensive replay checks all 20,064 counts, every last-write clock and the ending pose on those intervals. Inactive intervals use the original ledger extraction and the monotonicity argument. The compact archive does not contain all historical full-grid ledgers.
