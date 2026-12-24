# Next tests from 23 trillion moves

Use [the exact restart state](../resume/state.sha256). The physical clock is 23,000,000,000,000 at (6,4,N), on side 152. The trip began 36 moves earlier. Use that last home as rank zero for the tables. Preserve the partial trip and its writes.

## Growth

Keep the perimeter, all 352 gates, the upper and eastern strips and the reverse approach. Record the first natural landing on side 153 and continue through the first landing on 154 if the run permits. The forecast is (−56,76,N) to (77,−77,S) in **570** moves. Check the prior write at (−55,75) from 1 to 2 and the full word in [live.py](../code/live.py), including every read and turn. Treat any earlier divergence as evidence even if the gap agrees.

## Two independent routes back to home

The [centre and marker loops](../data/last-circuits.csv) are now 68 and 852 poses long. Both are separate from home. The latest reads left digit 7 at (44,0,S) and 6 at (48,10,N). Watch the full loops after each cut. A specific test motivated by the last episode is whether the marker's minimum radius decreases or stays level across successive opening trips until it reaches home. A single increase before connection would refute that pattern. Measure the radius after the last cut, the complete loop, continuity to the next opening and the waiting time separately. Use adaptive monitoring when a loop comes inside the instrumented region. Log centre and marker contacts independently.

## Widen the monitored region inward

The [band comparison](../data/bands.csv) uses the final home. At radius 34 the construction of the protected region leaves an unresolved immediate switch at (40,24,S). At 33 a different problem remains at (33,21,S). Radius 32 closes this construction with 54 circuits, 1,424 poses, 1,190 sites and 241 possible upper approaches. [The older table](../data/next-bounds.csv) is retained for comparison. The sensitivity table in relaxed.csv tests single-family deletions when there are more than ten other families.

For a continuation, capture at radius **32** and use the [expanded approach table](../data/expanded-ports.csv) and [bounds](../data/expanded-bounds.csv) from the first departure. The sole minimum is **(34,18,S)**. It starts at 8, requires three visits and should first switch on a 0 from phase 4 if it changes the family first. The lower bound is 26 completed trips. A larger protected family adds new possible first changes and can reduce this minimum. It gives no clock prediction. Score all 241 possibilities before rebuilding. The closest direct centre approaches in this calculation are (40,1,E) and (42,6,S) at 38 trips.

## Strip shifts

Investigate why all six shifted single-gap examples came back at +1 despite the intended landing at −3. Five immediately read a left-turn digit at (2,2) and a 4 at (1,2), forcing this landing. The remaining example at 22,645,314,958,816 takes a longer detour. Search for a single gap after contact three and keep the two-gap example from 21 trillion as a positive control. Seek a conservation-compatible construction for groups 65 and 130 at height four before inferring anything about a reachable nineteenth trip.
