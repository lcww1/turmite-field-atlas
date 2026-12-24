# The centre at 22,930,523,354,404

[Original predictions](../input/protocol.md) · [Local words](prediction.md) · [Prefix](centre-prefix.md) · [Three approaches](three-ports.md) · [Every read](../data/centre-comparison.csv)

The lower candidate (42,2,S) and upper candidate (42,6,S) both had a lower bound of 34 trips from the 22-trillion reference home. The first actual change was the lower candidate after **29,242,311,168** trips. The visit count of two, phase 4 and digit 0 all agreed. The bound gives no useful date. Each candidate first became inaccessible by the same local pattern, a 3, three right turns and a 4 on the second read of the same site. The enclosed circuits had four and twelve poses. The lower enclosure opened at (41,2,E) at 22,399,200,308,161. The new route held through 24 more turn changes. The next trip read 0 at (42,2,S) at 22,399,200,308,468. Its own opening lasted only three moves.

At 22,409,279,148,164 the next southbound arrival at (42,2) gave the nine predicted reads **117782052**. Offset 6 opened a route to the centre and offset 9 cut it. On the real subsequent trip the centre was absent. Of the 1,541 possible omissions of up to two of the 55 remaining turn changes, only suppressing the ones at (41,2,W) and (25,5,N) restored access at the next home. Continuous access cost seven. An evolving edited comparison preserved all 468 first-trip poses. The pair of edits together produced a read of 6 at offset 176 of the next trip. Neither single did.

At 22,731,432,764,226 the third visit to (41,3,S) opened a route to the centre. The next move at (40,3,W) cut it. Changing the starting 3 at (40,3) to 1, with reflection and balancing, kept all 300 first-trip poses. The next trip took 692 moves and read 6 at 324, ten steps after the entry at 314. The unedited 644-move trip missed. These controls pass necessary conservation tests. Their reachability is open.

## The natural hit

At 22,930,523,354,046 a 0 at (37,3,S) opened the 44-pose centre loop. It stayed connected through all 37 remaining turn changes. The next trip left at 22,930,523,354,260, phase 4. It passed (41,3,S) at offset 134, (42,2,S) at 136 and (44,0,S) at **144**, reading **6**. The earlier read of 5 from phase 0 was at offset 172. The new home offset is 28 moves shorter.

| From (42,2,S) | Reads | First different read | Different turns |
|---|---|---|---|
| Conditional prediction | 3388941760264 | — | — |
| Measured | 3398941760204 | 2 | 0 of 13 |

The read at offset 2 is 9 because (43,3) had read 8 at 22,875,576,724,386. At offset 11 the digit at (42,1) is 0 after four further reads of 6, 7, 8 and 9. Both substitutions preserve right turns. The first nine digits and all thirteen digits therefore differ from their conditional forecasts, while the path and the exit to (41,2,W) agree. The preconditions for those exact strings were absent. The subsequent [Lean generalisation](../lean/CentreTurns.lean) proves the route for any two right-turn digits at those two positions under the other fixed digit assumptions. The ten-move distance from (41,3,S) also agrees. The eligibility column of the [entry table](../data/entry-test.csv) checks the separate single-change condition for the earlier 16-pose circuit.

The centre connection closed four moves after the read at (42,2,N). A later opening in the same trip lasted eleven moves. The following trip missed. The [short replay](../witness/centre_hit.py) checks the actual route and both digit mismatches.
