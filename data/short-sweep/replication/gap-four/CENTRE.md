# The clockwise phase at length 23

The word is `LRLLLLLLLLLLLLLLLLLLLRL`. Its only right turns are at residues 1 and 21. Lengths 22 and 24 use the same prescription, 1 and n−2. All three start from a blank field with a north-facing head at (0,0). Their original K equals n−2. These are a separate exploratory comparison from the gap-four forecasts.

## How the clocks were checked

[centre.cpp](src/centre.cpp) counts right turns in addition to physical moves, recording the **unreduced** number of departures at each cell. If every next turn were left, the walker would cycle around four sites. For each of those four candidates, compute how many visits remain before its next right turn. Take the earliest such right, account for all preceding lefts exactly and step through the right. This is the same compression principle as in the [earlier square study](https://github.com/lcww1/turmite-field-atlas/tree/a2151e358eb8c44a4665e0f94de58a948829fbbe/data/short-sweep/eight-trillion/squares). A virgin terminal head has visited its position even before its first departure.

The archive retains the full positive departure fields at checkpoints. Their sums give the physical clock. Each count c contributes 2⌊c/n⌋ + [c mod n > 1] + [c mod n > n−2] right turns. The heading is 2 × rights − physical moves modulo four. Odd-parity sites account for precisely ⌊moves/2⌋ departures. [centrecheck.py](src/centrecheck.py) verifies these equalities and reconciles the entire support with the discovery log.

A different native walker checks each of the three fields from blank, cell for cell, at ten million rights. The endpoint comparisons at lengths 22 and 24 reverse ordinary steps from the new terminal board to the earlier northern entrance y = 128. The pose, clock, box, visited area and SHA-256 of the complete unreduced field match the [earlier data](data/controls.csv). For length 23 the [prior record](data/n23.csv) contains 180 one-billion-right checkpoints. Every earlier pose, clock, box and area agrees. The prior record does not supply the long-run raw fields for a hash comparison. See [validation](tables/validation.csv) and [checkpoints](tables/checkpoints.csv).

A useful check on conversions is |2t − nR| ≤ (n−4)A for these lengths, with R rights and A visited sites. The complete n-step colour cycles cancel. For residual departure count v, the contribution is 2v for v = 0 or 1, then 2v−n through n−2 and −2 at n−1. This bounds the total regardless of spatial asymmetry.

The [observed waiting intervals](tables/gaps.csv) show why slow growth alone is inconclusive. At length 22 the walk gained no site from its 836th at move 75,564,043 until move 708,417,044. Just 255,768 moves later it reached the previously certified entrance at y = 128. Length 24 waited 18,804,977,339 moves after site 1,088 before another discovery. At length 23 the completed wait after site 1,674 was 1,563,317,825,089 moves.

## A return law and its first failure

At a return to (0,0) facing north consider the central four sites, in order

| Index | Name | Position | Inner arrival |
|---|---|---|---|
| 0 | NE | (0,0) | north |
| 1 | NW | (−1,0) | west |
| 2 | SW | (−1,−1) | south |
| 3 | SE | (0,−1) | east |

Across the grid, the parity of x+y determines the axis of arrival. A visit to a corner therefore has exactly two possible incoming headings, the inner heading in the table and its opposite, called outer. An inner left advances to the next corner and the same is true of an outer right. An inner right leaves the central circuit. Until the next inner arrival, every intermediate central contact is an outer left, except the last which must be an outer right.

Write N = n−3. At the start suppose each corner has residue from 2 through n−2 and put q = residue − 2 independently for each. Consider a finite interval from one recorded return to another. Assume each inner right returns via an outer right **at that same corner** and all intervening contacts are observed. The circuit then advances exactly one corner per inner event. Between departures from the same corner, its residue changes only by the number of departures there. An inner right on n−2 therefore reads, at that corner, exactly n−2, n−1, 0, 1 until the restoring outer right. This contributes four departures instead of one. The associated phase q wraps from N−1 to zero. At every other corner contacted during that excursion the read must be an outer left. This increments its phase once, without wrapping, since an outer right would already have ended the excursion. These observations prove the phase assumptions recur.

For F completed circuits let X count outer-left contacts at a given corner during **other** corners' excursions. Its raw increment is exactly

**F + X + 3⌊(q + F + X)/N⌋.**

This is a conditional identity, requiring the excursion information. It gives no obligation to complete a circuit and no a priori waiting time. In particular if F = N and X = 0 at all four corners then all four gain n counts. The duration need not be 4n+36, the clock in the much earlier 52-site plateau. Outer paths can have different lengths.

[returns.py](src/returns.py) takes 100,000 successive circuits beginning at the first north-facing origin return at or after each specified right count. It compares **all overlapping** N-circuit windows. These are dependent exploratory samples. A branch ending at a different corner is a reroute. The code excludes a window with an out-of-range starting phase first, then a window with a reroute or long branch. It verifies the formula on all remaining windows. The [return tables](tables/returns/summary.csv) separate clean and corrected windows. For each starting field there are detail files for the first 257 origin returns, the first 64 exceptional excursions including their outgoing corner, example windows and complete raw fields at selected returns and during the first contact.


### What the return comparison found

| n | Starting right count | Returns counted | Windows | Four gains equal n | Law applies | Of these, corrected | First failed window |
|---|---|---:|---:|---:|---:|---:|---|
| 22 | 10 million | 100,000 | 99,982 | 79,847 | 96,371 | 16,542 | [38 to 57](tables/returns/n22-10000000-examples.csv) |
| 23 | 10 million | 100,000 | 99,981 | 87,134 | 98,172 | 11,155 | [3 to 23](tables/returns/n23-10000000-examples.csv) |
| 24 | 10 million | 100,000 | 99,980 | 82,121 | 98,932 | 16,880 | [626 to 647](tables/returns/n24-10000000-examples.csv) |
| 23 | 180 billion | 100,000 | 99,981 | 81,493 | 96,032 | 14,686 | [100 to 120](tables/returns/n23-180000000000-examples.csv) |

The window numbers index consecutive origin returns starting at zero. A failed window here means an unequal increment in the simple all-n prediction. Some excluded windows happen to have the same four gains. The conditional law neither predicts nor counts those as clean.

At ten million rights the first n = 23 discrepancy occurs on the [branch beginning at move 114,999,157](tables/returns/n23-10000000-contacts.csv). The walker leaves NW on residue 21. While outside it reads SW on 4, 5 and 6 before completing the excursion via NW. Over returns 3 to 23 the four gains are 23, 23, **26**, 23. This also rules out unconditional repetition of the earlier plateau update.

At the old stopping field, right turn 180 billion, the head is at (−1,−3) facing south at move 2,069,999,996,442. The first origin return comes 34 moves later. The next 20 circuits take 152 moves and all four counts gain 23. For returns 100 to 120 the [first contact](tables/returns/n23-180000000000-contacts.csv) interrupts a SW excursion. NE and SE receive three outer-left departures each. Their resulting gains are 26, 23, 23, 26 in table order. More fundamentally, in the first excluded interval at returns 445 to 465 one excursion **changes corners**, and even the corrected same-corner formula is inapplicable. This identifies a concrete obstacle to replacing the whole dynamics by independent phase clocks.


## A finite upper bound on the next new site

The following argument applies to any **mixed** cyclic L/R word on this lattice and any finite current visited set S with consistent heading parity. It uses exact current departure residues. The aim is an explicit guarantee. Its conservative value should not be read as a prediction.

Take an arbitrary prefix with no newly visited position. Count uses of directed edges and actual departures at every site. At the initial head add one virtual incoming arrival with the initial heading. At the terminal head exactly one arrival is left unpaired with a departure, possibly that same virtual arrival for an empty prefix. All edges crossing the boundary have count zero. Every site has two possible incoming and two possible outgoing directions, with their axes perpendicular.

At a site choose one incoming leg i and one outgoing leg j with respective upper bounds a and b. Include the virtual arrival in a if appropriate. The turn taking i to j is the same turn taking the other input to the other output. An opposite turn uses exactly one selected leg. Hence at most a+b opposite turns are possible. Starting from this site's current residue, let m be the zero-based position of opposite turn number a+b+1 in its infinite local turn sequence. This is finite because the word contains both turns. The site has at most m departures and, among them, at most m−a−b turns of the selected kind. The latter follows by counting that kind in the first m letters.

A paired arrival on the **other** incoming leg is followed either by a selected-kind turn or by a departure on the selected outgoing leg. Thus at most m−a such arrivals are paired. With e = 1 if the virtual start uses the other leg and zero otherwise, the corresponding actual input edge has count at most m−a−e+δ. Here δ is an upper bound on whether the head ends at this site, initially one. The other outgoing edge likewise has count at most m−b. This argument uses upper bounds throughout. It never assumes every selected edge is saturated.

These inequalities propagate finite bounds from the outside inward. For example, sweep S in increasing x+y. The predecessor to the west and the one to the south supply one incoming and one outgoing edge, determined by parity. Both edges already have finite bounds when a site is reached, with boundary zeros for missing neighbours. The two remaining edges receive finite bounds. Summing the resulting site limits bounds every no-discovery prefix. Therefore a first discovery exists, at latest after one further move. Other sweep directions and any further monotone tightening retain validity.

For a sharper second pass consider only the prefix ending one step **before** that first discovery. Its terminal site must have a parity-compatible outgoing edge to the exterior. Set δ = 0 everywhere else. Repeated sweeps retain all earlier bounds and improve some. [escape.py](src/escape.py) emits a chronological certificate of the bounds and separately replays the recorded updates using a different edge representation and direct symbol counts within a rotated word. [Bounds](tables/bounds/summary.csv) reports both stage limits, counting the discovery move, and the absolute physical deadline after the second stage. The certificate proves one further site must be reached. It makes no assertion of a square entrance or a long-term area exponent.

## Site 1859 and the forced departure

**Move 5,422,266,453,993** reaches (−21,−2) facing west. That arrival is the first new site since move 1,748,579,302,722. The [completed wait](tables/discoveries.csv) is 3,673,687,151,271 moves. The new position lies **inside** the same inclusive box [−21,22] × [−22,21]. A longest-side record alone would have missed it.

This was the stopping event, at 471,501,430,994 right turns. After the historical 180-billion-right checkpoint the run had a guard of 500 billion rights or the first new site, whichever came first. It made no onward search after the discovery. The observation proves this particular plateau ends and leaves the possibility of a later square entrance open.

A five-step argument exposes the actual local mechanism. At move 5,422,266,453,988 the ant is at (−20,−2) heading south. The field in [the neighbourhood](tables/landing-local.csv) forces the following sequence.

| Move begins at | Entering | Previous departures | Residue | Turn |
|---|---|---:|---:|---|
| (−20,−2) | South | 20 | 20 | L |
| (−19,−2) | East | 71 | 2 | L |
| (−19,−1) | North | 91 | 22 | L |
| (−20,−1) | West | 20 | 20 | L |
| (−20,−2) | South | 21 | 21 | R |

The first four turns close a unit square. The first cell has incremented to residue 21, so the fifth departure goes west onto the still untouched neighbour. This condition forces the discovery from the four local counts, the pose and the neighbour's virgin status. It does not explain the entire time needed to assemble them.

A [separate resumption engine](src/continue.cpp), indexing the plane with the axes interchanged in storage, started at 471 billion rights. It stopped at the same first discovery and reproduced the exact endpoint and all 1,858 positive raw counts. The earlier 179-to-180-billion-right interval and the known 1,855th site serve as controls. A clipped restart one million moves before discovery then supplied a separate [individual-step replay](src/landing.py). All million departures were on previously visited cells. The terminal arrival is the first fresh position. Its entire field matches again. See [overlaps](tables/landing-overlaps.csv) and [final 128 departures](tables/landing-trace.csv).

The conservative bound above gives absolute move 205,520,903,533,999,411,107,279,816,703 from the 180-billion-right field. The actual discovery 3,352,266,457,551 steps after that field makes the slack clear. A useful next test would be to predict which approach to the boundary will complete such a four-left loop before seeing the final trace.

