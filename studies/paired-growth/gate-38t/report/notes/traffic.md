# Can the edited counts be a home?

A colour is a count reduced modulo ten. The following tests concern a proposed *full count ledger* of departures from blank, with the ant back at home. A field with the same digits and different multiples of ten would require its own test.

## Counts determine directed traffic

At a legal pose on an even site the ant enters vertically and departs horizontally. On an odd site it enters horizontally and departs vertically. In a closed walk each cell therefore has exactly as many incident traversals on each axis as it has departures. There is no pending edge at the cut. Denote the count at a cell by n, and the numbers of traversals across its four incident edges by w, e, s and u. Then

```
w + e = n = s + u
```

From zero on the exterior, sweep each row and column. On each line the next edge count is the current departure count minus the previous edge count. Edge counts must be nonnegative and close at zero. At an even x other than zero, the edge from (x,−1) to (x,0) is unusable. Its only possible direction is north, and [Axis.onlyHome](../lean/Axis.lean) prohibits that crossing. Thus even columns other than the origin have an additional alternating half-column sum equal to zero.

At a site call the two incoming headings A and B. Choose A = N for even parity, E for odd. Let i be arrivals along A and o be departures in its clockwise direction. For an even site use i = s and o = e. For an odd site use i = w and o = s. From blank the number of left turns is

```
l = 4 floor(n/10) + min(4, max(0, n mod 10 − 1)).
```

Writing AL, AR, BL and BR for the four transition counts, we have i = AL + AR, o = AR + BL and l = AL + BL. These equations and n determine all four entries.

```
2 AR = i + o − l      2 AL = i + l − o
2 BL = o + l − i      2 BR = 2 n − i − o − l
```

All entries must be nonnegative integers. In particular, changing only even counts leaves the parity of every edge unchanged. The parity of l is therefore unchanged too. The closed-walk identity, line uniqueness and local algebra are formalised in [Incidence38](../lean/Incidence38.lean). The executable sweep checks the concrete values.

## Two instructive failures

* **Eight edits from the earlier study.** The [original control](../examples/balanced37.csv) passed total mass, full-line balances, symmetry, parity and turn agreement. At (44,0) it requires 48 northern edge traversals with 46 departures. The southern edge would carry −2. This excludes that ledger immediately.
* **Four edits.** Subtract two at each of (45,1) and (45,−2). Add two at (−43,1) and (−43,−2). This keeps every observed turn from 34 through 37 trillion, and it still gives C alone at the six disputed states. Every transition budget at the 34-trillion cut is nonnegative. At (−43,0), i = 2, o = 2 and l = 4 require AR = 0. Yet the earlier trip beginning at 32,738,252,714,860 includes a forced east-to-south turn there at offset 605. All edited-site turns match from that earlier home up to 34 trillion. A legal successor has a unique predecessor by [Back38.backward](../lean/Back38.lean). Thus the measured suffix with the same count differences is forced backwards, and its single use of that transition is already impossible.

## Scope of the search

Start at the measured 34-trillion home. Change at most eight cells, each by −4, −2, +2 or +4 full departures, symmetrically across y = −½. Keep the total, nonnegativity and each alternating row sum. Restrict edits to sites used between 34 and 37 trillion. Require every observed turn in that interval, the local left-count parity and an alternative right turn at both gates at the disputed states. The changes at the gates are therefore either −2 or −4. No constraints from the recent physical gate reads or the old depth-four turns are included in this screen.

Each occupied upper row needs at least two edited cells for its alternating sum to vanish. With at most four upper sites, either all edits lie on row 1, or two lie there and two on one other row. This gives the exhaustive enumeration in [sparse38.py](../code/sparse38.py). Reflection supplies the other rows and automatically cancels full-column alternating sums.

| Edited cells | Base filters | Axis | Nonnegative traffic | After the earlier home test |
|---:|---:|---:|---:|---:|
| 4 | 2 | 2 | 1 | 0 |
| 6 | 1 | 1 | 0 | 0 |
| 8 | 8,440 | 1,366 | 251 | 111 |

The earlier home test uses the same 32,738,252,714,860 field as the four-cell example. If the edited turns agree across the entire intervening suffix, compute the traffic there too. An earlier disagreement requires a different backward path, so this test leaves that case open.

## Following an altered past

For each of the 111 remaining ledgers, [the retained snapshots](../reference/prior38.gz) contain a trip where an edited turn differs, but every later turn up to 34 trillion agrees. The code verifies the latter statement using successive counts at the edited sites. It requires exactly one such trip among the supplied snapshots. The post-trip ledger with the edit applied is forced by reversibility. This skips a long known suffix without presuming that the earlier past must be the measured one.

[The reverse stepper](../code/peel38.cpp) starts at that return home. Move back one edge, decrement the count at its source, then undo the indicated turn. Charge the transition actually used against that cell's directional budget. A negative budget, exhausted site or illegal upward crossing excludes the proposed ledger. The search stops on failure or after one billion reverse moves from that return. [Results by edit](../data/inverse38.csv) use upper changes in x/y/delta order, with the reflected partner implicit. A row labelled open has passed only this finite test. The clock prior_turn is the latest differing backward turn on the original itinerary. The prior_position clock is one less. Neither is necessarily a contradiction.

These are necessary conditions. The remaining ledgers are not evidence of a second reachable history. For an unconditional conclusion inside the measured five-digit gate domain, include the extra indexed observation described in [the inference note](inference.md).
