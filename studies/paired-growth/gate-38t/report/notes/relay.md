# How the gate circuit reached home

## What was forecast

At 37 trillion moves both incoming directions at each of (45,1) and (45,−2) belonged to one [44-pose circuit](../reference/ring44.csv) through 38 sites. Home lay outside it. A physical departure can first alter its routing where the circuit uses only one heading. The opposite heading must be read with colour 0 or 4, since these are the only increments that switch turns. The [sixteen northern candidates](../reference/gate44.csv) include two tied lower bounds of 44 trips. The bound is a minimum possible trip number. It gives no useful upper bound on the wait.

At trip 2,505,308,565 since the 37-trillion home, (43,2,E) read 9 and advanced to 0, still right. On trip 2,505,308,566 at clock 37,034,201,191,348, (42,4,S) read 0 and advanced to 1. The switch joined the entire old circuit to the frozen home circuit. Thirteen moves later (43,2,E) switched too. More changes on that trip separated the two relevant gate headings from the opposite pair. A departure at (34,−3,W) then cut the link to home. The frozen connection lasted 71 states. The actual trip still followed its 436-move departure circuit, so neither gate was read on it.

The [site forecast](../forecasts/reads38.jsonl) recorded the opening trip at 00:45:03.642 UTC and the successful gate trip at 00:45:11.583 UTC. The next remote samples after each still showed the checkpoint at 37.02 trillion and a last sparse departure at 37,020,747,424,227. These are log-order checks. Analysis of the exact sequence of joins and cuts was retrospective.

## Track the incoming headings

Follow the frozen circuit of (45,1,S) and (45,−2,W), the actual headings of the two later reads. These stay together throughout the gap. The two opposite gate poses need not stay with them. [The native stepper](../code/bridge38.cpp) replays 2,763,385,744 moves from 37,034,201,190,776 to the home at 37,036,964,576,520. It compares the full start and end count ledgers, tracks the two circuits, and recomputes each whenever a switch affects a site on it. It checks that neither gate is physically read in the gap. The compact [independent replay](../examples/chain38.py) uses exact trip-start counts, checks unchanged routing in every gap, and checks every relevant turn change on the selected trips.

We found 112 circuit changes on 14 trips. The first 26 [intervals of home membership](../data/spans38.csv) each ended before the next departure. Their durations ranged from 1 to 71 states. The [trip summary](../data/relay38.csv) shows how the location of the first effective switch came progressively nearer home. The progression is uneven. There is no assertion of a monotone law. Relative ranks start from the 372-move approach trip. Absolute ranks start with the first trip after the 37-trillion cut.

## Why the last connection held

The final preparation trip began at 37,036,964,576,516. Its four digits were 8, 0, 0, 8. The two zeroes at (1,0,E) and (1,−1,S) wrote left turns for the next trip. After the first switch the combined circuit contained 392 poses. After the second, it split into a small detached square and a 388-pose home circuit. The gates were on the large one. The remaining read of 8 could not undo the join.

The large circuit had 388 poses both before and after preparation. It lost (2,−1,E), (2,0,N), (1,0,W) and gained (0,0,N), (1,0,E), (0,−1,W). A 384-pose path starting at (1,1,N) led back to (1,−1,N) without any change of successor along it. Including that endpoint, 385 poses stayed. The [local transfer theorem](../lean/Relay38.lean) uses these successor and path hypotheses plus reachability at the new home. It then identifies the next physical trip. The compact script checks its hypotheses and the actual pose list. [Suppressing either switch](../data/square38.csv) tests a frozen routing change only. The actual two-switch sequence is the observed one.

On the next trip, offsets 190 and 197 were the two gate reads. The [next positions](../data/first38.csv) resolved the historical question. A 570-move side-growth test concerns different sites and a different event.

## A later control

The independent [late trip replay](../data/late38.csv) starts at 37,967,481,737,756. It confirms four predicted switches in the watched area. The two sites (42,3) and (42,−4) read 0 and the two sites (43,2) and (43,−3) read 4. The full 468-move trip contained 96 turn switches in total. The frozen home length fell from 468 at departure to 92 at return. That change includes the other 92 switches. At every state the two relevant gate headings were on separate four-pose circuits away from home. A nearby turn switch need not reopen access.
