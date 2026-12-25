# How to read the experiment

Liam Welsh (lcww1) · RLLLLRRRRR · 25 December 2026

## One walk, several questions

The ant turns right on digits 0 and 5 through 9, left on 1 through 4. Increment the departure digit modulo ten and move one unit. North is positive y. Headings 0, 1, 2, 3 are north, east, south, west. Read times are numbers of moves already completed. A switch means a departure from digit 0 or 4. It changes the turn available to the next reader, even though the ant uses the old turn on this step. A home is an arrival at (0,0,N). A trip goes from one such pose to the next.

At home hold the digits fixed and trace the permutation of positions with incoming headings. For an oriented pair at A with direction e, take B = A − e. Passage P is at A + e facing e. Passage Q is at B facing e. The two tracked digits at A and B agree during the wait. A solo trip uses just one of the two passages. Winning side +1 denotes P and −1 denotes Q. A link means membership in the frozen circuit through home. The real walk can make and lose several links before reaching home.

## Samples and clocks

The [protocol](../input/protocol.md) and [forecast files](../reference/locked.sha256) were fixed before the continuation. The main search uses the preceding or exact home at ten-billion-move checkpoints. Search in four rotations, taking the first instance per placement and direction. The primary sample excludes all corresponding keys seen during 21–29 trillion. Inclusive main contains primary. Supplementary cases come from intervening billion checkpoints after excluding past and all main keys. Cases may share homes or stretches of trajectory. Treat fractions as descriptive. The three samples cannot be added.

The opening, O, is the first home following the opening switch. If the passages share a circuit at O, wait until the first separate home S. In the control group they are already separate at O. C is the first subsequent home with a change in ordered circuit poses before the solo trip, while the digits still agree. A change on the solo trip provides no earlier C forecast. A shared or home-connected circuit at a proposed forecast time is ineligible for this particular cell test. Observation ends at the first solo trip or the fixed deadline from the sampled home. No clock restarts after a change or a visit.

The primary cell comparison uses C after an observed separation. The same test at S and the separate-at-opening controls at O and C are retained throughout. The [opening results](../data/forecast.csv) and [side tests](../data/stats.csv) concern the passage that will be used alone. The cell test concerns what happens next to the circuits. A side can win even if the other circuit changed first.

## Choosing one cell

[The replay](../code/pause.cpp) pauses at forecast homes to save the board and the [rankings](../code/plan30.py) before following the continuation. Physical moves may already have been recorded. These are prospective predictions within replay. The only historical traffic table counts departures from 26 to 27 trillion. We compare all exposed cells, with one heading present in the union of the two circuits. The matching approach is the opposite heading at that site.

* Traffic predicts the most visited site. To forecast the switch, divide traffic by the number of visits needed for its digit to change turn. For example, 9 needs two visits, first 9 and then 0.
* The route score uses a shortest path from home to each exposed heading within the observed rectangle. A step using the frozen turn is free. The opposite turn costs the visits needed to change the stored turn. Add the target cell's own cost when forecasting the switch. This scores accessibility. Writes interact, so the sum has no asserted bound on physical time.
* Route ties use the corresponding traffic score. Remaining ties favour the southernmost site then the westernmost. The [site table](../data/site-summary.csv) also gives alternative rankings, the number within the top three, and expected hits for a uniform choice summed across cases.
* After case 44 a [second rule](order.md) was [recorded](../reference/order-time.txt) at 29.46 trillion. It breaks equal cost by fewer steps, then traffic. We evaluated it only on checkpoints at or beyond 29.5 trillion. Its [comparisons](../data/order-summary.csv) use the same forecast boards.

A cut counts the first loss of the switching side's home link within the trip. It can reconnect before the closing home. Retained measures membership at that home independently. A sole link there predicts the next solo when the trip is observed. Missing outcomes stay out of accuracy denominators. The two earlier controls in [site-cases](../data/site-cases.csv) never enter the new scores. Longer follow-up is separate.

## A check that can abstain

We developed the [frozen circuit diagnostic](../code/prefix30.py) after seeing the data. Suppose a cell's digit needs d departures to switch. Its first d departures follow the original frozen turn. Its next departure uses the opposite turn. List the offsets of that cell in one frozen home circuit of length L, counting every heading. If its offsets are a₀,…,aₘ₋₁, its occurrence numbered k starting at one is at offset

    L × floor((k − 1) / m) + a[(k − 1) mod m].

Take the earliest (d + 1)st occurrence over all visited cells. Up to and including that read, actual positions and headings are exact. The following position is different. We can therefore name an exposed site's first visit or first switch whenever the earliest corresponding occurrence falls within that prefix and the observation window. Otherwise this diagnostic abstains. It never adds an answer to the frozen forecasts. [Every predicted clock and the first differing position](../data/prefix.csv) are checked by replay.

[Lean](../lean/Frozen30.lean) proves the prefix and first different position under the visit-count conditions. [Read30](../lean/Read30.lean) separately proves the exact first possible difference for two boards differing at one legal digit with the same initial turn. With digits 5 and 9 for example, two departures agree and the third, if reached, sends the walkers to different positions. These generic lemmas do not assume a particular cell will ever be visited. The search, path rankings and numerical results are computational checks.

## Evidence

The [raw physical continuation](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-outer-cells-30t-20261225) includes 100 intervals of ten billion moves. The [Cartesian replay](../code/independent.cpp) turns an integer direction vector, checking both the ledger of cumulative counts and last-write stamps, the ending pose and selected home boards. The [Python examples](../examples/) check five saved forecasts and the reunion trip and require only the standard library. They use the supplied historical counts. The [verification script](../verify.sh) also checks the manifests for the protocol, the original calls and the supplementary rule.

This study follows Tim McNamara’s [slow-grower census](https://github.com/timClicks/turmite-autoresearch). The analysis of these continuations, forecasts and proofs is Liam Welsh’s.
