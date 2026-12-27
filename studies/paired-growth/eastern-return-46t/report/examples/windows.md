# Four windows, two decisions

The two-gate result at 35 trillion describes a snapshot. On a trip starting at 35,581,028,190,820 it became possible to test what the two gates do when home actually reconnects. Every offset below is relative to that start. The 348 departures give 349 states, including both endpoints.

## Advance and retrospective questions

The model predicted four openings and four closures from the 35 trillion field. After seeing the model call, but before the Ryzen reached that trip, we recorded a conditional prediction for three edited copies in west-prediction.md. These forecasts have different scopes. The wider enumeration in this note was developed after the observation.

| Departure offsets opening and closing | States with a home connection | Opening pose | Closing pose |
|---|---|---|---|
| 168 to 169 | 169 | (42, 2, S) | (41, 2, W) |
| 171 to 173 | 172, 173 | (42, 1, E) | (41, 0, W) |
| 176 to 177 | 177 | (42, −2, S) | (41, −2, W) |
| 179 to 181 | 180, 181 | (42, −3, E) | (41, −4, W) |

Every opening reads 0 and every closure reads 4. The attachment is a property of the field **after** the indicated departure. The animal reaches neither marked heading. At the first opening the frozen route from home to W would have taken 601 moves in the measured field. It closes on the very next move.

## Which target gets the connection?

Let active mean that W shares the home circuit with both gates set to L. The two short cuts exclude home from the LL central and RR western circuits. The four protected paths still hold.

| Upper, lower | When inactive | When active |
|---|---|---|
| LL | Neither | W |
| LR | Neither | C and W |
| RL | Neither | C and W |
| RR | Neither | C |

If inactive, neither exchange touches the home circuit. Otherwise the first exchange joins C and W. The next exchange separates them again. A single exchange splits one loop into at most two. The RR western circuit excludes home, so C retains home. See Transfer36.transfer for the formal implication. The test in west36.py explicitly walks all four copies, including every switch. The two single edits have different distances to the targets despite identical membership.

## What makes it active?

Fix every physical pose from 34 trillion through the 35.59 trillion checkpoint just after the trip. Allow edits only at sites used over the chosen interval, with all other sites as recorded. Each visited site can take any matching initial digit. To decide its frozen turn at a sampled instant, distinguish two cases.

* If another departure there remains in the interval, that next turn is forced by the itinerary.
* After the last departure, the local prefix test determines whether a choice remains. All surviving choices are independent. A pose clock immediately before a last departure still uses its forced turn.

The 804 protected turns are checked against this freedom and the trip. The two gates are kept separate in the following test. With both set to L, look at reachability along all remaining allowed arcs. If H and W are separate, a simple directed path H to W is a witness to an alternative. If together, seek a nonempty return from H to H avoiding W. A shortest witness is simple except for a closing return. At a cell encountered twice, its two departures must have distinct destinations, which forces the same turn choice at both headings. The witness is therefore realisable. The program replays each witness literally, branches on a site of disagreement and stops when no alternative is possible. This decides the whole product without assuming the originally observed connection pattern.

Only 10 state offsets can be active. The following four groups switch independently. The digit edits in the table are at 34 trillion on the recorded background.

| State offsets | Recorded | One way to reverse the group | Number of sites the full decision depends on |
|---|---|---|---:|
| 162, 163 | Off | (44, 4) 7→8 and (45, 2) 8→9 | 11 |
| 169, 172, 173 | On | (43, 1) 6→5 | 1 |
| 177, 180, 181 | On | (43, −2) 6→5 | 1 |
| 187, 188 | Off | (44, −5) 7→8 and (45, −3) 8→9 | 11 |

The two cells in column 43 each read five consecutive R turns. Starting at 6 leaves a 1, while starting at 5 leaves a 0. Each alone determines whether its half of the observed openings survives. The two additional windows require at least two changes on this background. For each group, agreement of its offsets is tested on the whole reduced table. Each of the four decision functions uses a disjoint set of sites. The complete table counts the two additional groups as active on 88,961/8,398,080 of their matching digit choices each. Such fractions describe the edited boards, with no sampling of naturally reachable fields.

Four independent yes/no groups yield 16 possible time patterns. The all-off pattern has one target history. Each of the other 15 has three, giving **1 + 15 × 3 = 46 histories**. A history records only whether C and W share home's frozen circuit at each state. The two single gate edits give identical histories in this sense. They can have different routes and lengths.

The small example walks 64 explicit combinations, retaining every physical pose and every read during this trip. The restrictions before the trip concern the poses, so earlier colour reads can differ. The full check repeats the decision procedure with the end of the observation interval extended to 36 trillion. The catalogue in data/transfer36.json gives exact weights and the active subset masks. A mask bit denotes the opposite final turn from the measured one at the corresponding listed site, in least-significant-bit order.

## Extending the observation through 36 trillion

The 46 histories above are an exact count for agreement **through 35.59 trillion**. The copies are constrained further if we require the same physical path through 36 trillion. Only the first subsequent read of an eligible site can remove freedom at that site on the earlier trip. Sites first visited later must already have had the measured turn on the trip, so they add no new options. In each 11-cell table, discard every mask requiring the opposite of a newly observed turn. Compare the surviving masks against an independent rebuild from the longer endpoint.

* On departure 35,883,143,262,150 at (45, 5) the first extra group has four remaining active masks after the read. At **35,883,143,262,152** at (44, 4) it has none. The number of viable histories falls to 3 × 8 − 2 = **22**.
* At 35,883,143,262,491 at (44, −5) the last extra group has 32 active masks remaining. At **35,883,143,262,493** at (45, −6) it has none. Just two independent time groups remain, so there are 3 × 4 − 2 = **10** histories.
* All four departures read 0. For a record of positions the exclusion takes effect one move after each decisive departure. Of the sites in each table actually revisited, the indicated pair is the unique two-site subset sufficient to rule out that extra window. No single revisited site suffices.

The 10 histories still include the four originally tested gate settings, with the two single edits identical in target membership. Neither gate has been read again. This change in the count reflects a longer observation of the same walk.
