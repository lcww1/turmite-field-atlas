# Why two western cells count down together

Liam Welsh · RLLLLRRRRR · 25 December 2026

During the 732-move [trip](../data/western-trip.csv) starting at 29,783,697,461,628, the following four reads occurred. The first two exposed sites of interest are the two middle rows.

| Offset | Site | Arrival | Read | Turn |
| ---: | --- | --- | ---: | --- |
| 254 | (45,11) | north | 0 | right |
| 255 | (46,11) | east | 6 | right |
| 256 | (46,10) | south | 6 | right |
| 257 | (45,10) | west | 4 | left |

The read at offset 255 sent the ant straight to the next site. Both middle digits advanced to 7. Provided the exposed headings remain the only way in, the next reads at those two sites come in pairs, 7, 8, 9, 0. It takes four more visits to reach that last pair. If the circuits hold up to then, a read of 0 still turns right. The northern cell switches first and the western square cell switches **one move later**. An earlier disruption elsewhere can invalidate this prediction. There is no assertion that those visits ever occur.

The [saved home board](../witness/west30.bin) is a 132 × 152 row-major byte array with southwest corner (−55,−76). The vector replay checks the board before and after the trip. The short checker walks it and compares all recorded approaches during the trip with the Ryzen log.

## A general exclusion

Take exposed poses U and V on different cells, with the frozen successor of U equal to V. Start away from V's cell. Suppose every arrival at that cell during the prefix is in heading V. Until U changes its stored turn, every arrival at V has just used U. This follows from injectivity of the frozen successor at the board immediately before that arrival. Thus, on the kth read at V, U has already had at least k departures. This also rules out V as the first physical visit among the candidates.

If U needs no more departures to switch than V, V cannot switch first. If the two costs coincide, U still changes before V on their last pass. The same test can look farther up a chain. At each step away from home, the number of visits cannot increase along the arrows. Starting on a candidate needs special treatment, so the calculation excludes arrows into the home cell.

[Forced30.lean](../lean/Forced30.lean) proves the arrival-count inequality and direct exclusion, and checks the two equal-digit arrows at (46,11) and (48,9). The [finite calculation](../code/forced30.py) applies the inequality repeatedly. It assumes the protected arrival headings remain valid until the first switch in that set. It does not assert the permanence of the circuits.

## Application at 29 trillion

The [two registered sets](../data/forced-approaches.csv) are tested separately. Four of 18 local approaches drop out for the first switch. The excluded downstream cells are (46,10), (47,13), (48,10) and (48,8). Among the 191 outer approaches, 87 disappear from a single arrow and one more from two arrows. That leaves **103** for this first switch. Passing this test is a necessary condition, with no guarantee of reachability.

For the two-arrow example, (−44,45,W) → (−44,46,N) → (−43,46,E) has costs 2, 6, 4. The immediate predecessor alone would allow the final cell to switch first. The first cell in the chain will already have switched by the second pass.

This was a retrospective diagnostic prompted by the western trip. [Filtered results](../data/filtered-summary.csv) count how often removing impossible choices from the original rankings would have helped. The original [scores](../data/site-summary.csv) remain unchanged. The columns ending in `_out` count eliminated candidates across boards, `_removed` counts discarded first choices among observed outcomes, and `_fixed` counts correct replacement choices. Tables with the same trials at O, S or C refer to different forecasts.
