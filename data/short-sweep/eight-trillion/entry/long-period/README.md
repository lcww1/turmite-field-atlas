# A 197,076-turn diagonal highway

A competing exit in [trial 21-3](../data/panel.csv) starts from one ant, facing north on a blank square lattice. The rule is `LLRLRRLRLLLLRRRRRRLLLLRLRRLLRRRRLRR`. Under the [Langton’s Ant Project numbering convention](https://langtonsant.es/downloads.php) this is **29,851,119,796**. The number encodes the literal word and implies no entry in a volunteer database.

![Blank prefix and first two translated periods, progress within one period, and departures per translated site](route-197076.png)

## Clocks and geometry

| Quantity | Value |
|---|---:|
| First permanently translating positions | 23,377,535 |
| Positions and incoming headings | 23,377,536 |
| Positions, headings and read colours | 23,377,536 |
| Least position period | 197,076 |
| East and north translation | −192, +192 |
| Signed winding, clockwise positive | −3,269 |
| Departure sites in one traced period | 27,928 |
| Distinct site classes modulo the displacement | 25,632 |
| Maximum departures at one site on the settled strip | 16 |

At the first full event the head is at (−138, 192), facing north and reading colour 9. The direction of travel within a period changes substantially. Its projection onto the north-west diagonal reaches 362.5 at phase 196,013 and ends at 192. Adjacent copies overlap. The plot uses a unit of displacement of (−1, +1), with half a unit contributed by a single move north or west. The horizontal coordinate of the lower plot is the integer part of each cell's projected displacement from the entrance, modulo 192. The row records x + y. Each pair of indices identifies a site class. In the map the two highlighted copies take colour precedence over the earlier footprint.

Let A(t) count the distinct sites occupied through arrival at t. For every integer n ≥ 0 the exact count is

    A(23,377,536 + 197,076 n) = 195,407 + 25,632 n.

The proof is a check of both colours and departure flags on future reads. In this trace the head is already on departed territory at both period boundaries. The terminal arrival therefore does not alter the count at these clocks. At arbitrary intermediate phases adding at most one whole period of movement cannot change the limit, so A(t)/t tends to 25,632/197,076.

## Why the detector missed it

The ordinary 65,536-period screen found no permanent candidate before its storage guard stopped this word at 688,375,405 moves. A long repeated tail in the event ledger supplied the clue. Each repeated segment of 1,502 failed attempts covered 197,076 moves and translated by (−192, +192). This repetition motivated a larger search. It was insufficient by itself to establish an infinite highway.

The same literal was rerun from blank with a limit of 262,144 on candidate period. At move 24,250,000 the primary engine accepted translated closure on the entire future read set. The separate forward verifier recovered the onset boundaries and the whole period and performed 893,899 additive checks. The walk is an early competing exit. It contributes no score to the parent-blocked comparison.

## Standalone reproduction

With Python 3.11 or newer, run the following from this directory. The first command requires only the standard library, the script, the [compressed period](period.csv.gz) and [recorded output](verified.json). The second also needs Matplotlib and NumPy.

~~~sh
python3 verify.py
python3 figure.py
~~~

The verifier starts at time zero. It turns on the old colour, increments the current cell modulo 35 and takes one step. Headings 0, 1, 2, 3 stand for north, east, south, west. The byte encoding distinguishes virgin cells from previously departed cells whose colour is zero. A hard margin check excludes wraparound.

At the full clock let B denote the initial field, F the field one period later and D the displacement. For every departure v during this period the verifier checks all z = v + kD with k ≥ 0. At each such site B(z) must equal F(z + D) in both colour and departure flag. Beyond the enclosing rectangle both sides vanish. The transported pose and the field equalities suffice for every subsequent copy by induction. The heading word has no shorter cyclic period, so no smaller permanent position period is possible. Explicit comparisons with positions, headings and reads one period ahead at the onset boundaries give the three clocks above.

This is a computational certificate of one blank-start trajectory. No discovery priority or generalisation to related rules is asserted.
