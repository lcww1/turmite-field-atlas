# How long does a newly opened route last?

Liam Welsh (lcww1) · RLLLLRRRRR

This note uses physical departure clocks. A write at clock t changes the frozen board at t + 1. A frozen route is the path a fresh start at home would follow if the colours were held fixed. A physical walk turns on the colour **before** writing. It takes a new home trip to benefit from a connection to a detached loop.

## The first loss of an entire loop

A switch exchanges the outgoing edges of the two legal incoming poses at one site. When the other pose lies on a different circuit, the update inserts that circuit into the home orbit. List its poses in the new order starting just after the switch. For each pose, ask how many further writes it takes to lose the connection for the first time.

1. On the board just after opening, start at the ant's actual new pose and follow the frozen route back to home. This is the physical suffix in the home-trip regime. In the test we count earlier visits in that suffix and stop with an error if a site recurs after its turn change.
2. Label each site by the first remaining departure there that will change the turn, numbered from 1. Use the remaining length plus one for no change.
3. Start at home on the same frozen board. Keep the minimum label seen so far. At each inserted pose, **report the minimum before including the pose's own site**. An edge leaving the target does not affect arrival at that target.

Why this works follows from the [earlier first-cut theorem](../lean/Forward.lean). Until a turn changes on the prefix from home to the chosen target, every successor on that prefix is unchanged. A hit exchanges the exit with the physical departure's exit. That exit continues along the remaining physical trip to home, avoiding the target. The first hit therefore disconnects the target. The prefix of each successive target contains the earlier prefix, so the first-loss times can only stay constant or decrease. At every time the poses that have **never** lost contact form an initial segment. A later reunion can increase the number connected at the end.

[Span44.lean](../lean/Span44.lean) proves the scan, timing and initial-segment statements. [PhysicalSpan44.lean](../lean/PhysicalSpan44.lean) derives the edge and redirection conditions from physical steps, disjointness and the first-hit labels. The bridge uses the previously proved return-tail result. The checked hypotheses include the initial path, legal headings, the remaining physical suffix and the correctness of its labels. Python connects those statements to the recorded digits and checks the labels by replay. In [span44.csv](../data/span44.csv) zero encodes no loss before home. Ordered profiles are per opening. The same pose can participate more than once.

## Why the two eastern openings lasted exactly two moves

Write B, X, P, Y, B′ for five successive **frozen** departure poses along the home orbit, with B and B′ opposite headings at the same site. Let P′ be the opposite heading at P, on a detached circuit. Call the rest of that circuit D in travel order after P′. The first write swaps P with P′, the next write at Y leaves the turn unchanged and the third swaps B′ with B.

| Board | Part of the home orbit | Detached circuit |
|---|---|---|
| Just before opening | B X P Y B′ | P′ D |
| After P and after Y | B X P D P′ Y B′ | Joined |
| After B′ | B | P′ Y B′ X P D |

The rest of the home orbit is unchanged. The original circuit is fully attached for two moves. The cut takes four additional poses out of the home orbit. [Corner44.lean](../lean/Corner44.lean) proves these path identities, loss of access and lengths for the stated exchanges and untouched arcs. Simplicity and disjointness are checked on each concrete board. [corner44.py](../examples/corner44.py) tests the local digits in the four cells, also for rotations and reflected turns, and compares the entire ordered orbits across three physical writes. This is a sufficient test. Other mechanisms can give a two-move connection.

| Opening clock | Heading | Digits B X P Y before opening | Frozen home sizes | Detached sizes |
|---|---|---|---|---|
| 42,384,074,791,213 | (45,4,E) | 4 5 0 7 | 600 → 624 → 596 | 24 → 28 |
| 43,168,028,516,851 | (46,3,E) | 4 9 0 8 | 444 → 472 → 440 | 28 → 32 |

On the first occasion the ant had just turned on 4 at (44,4,S), writing 5. The frozen approach through (44,4,N) had just become available. On the second occasion the ant actually followed the frozen approach, reading 3 on its first pass through (45,2,E), then 4 on returning to (45,2,W). The two openings share the same final six frozen moves from (45,4,E) to (48,7,E). The later one first takes six extra moves to reach (45,4,E). Neither trip visits the destination.

## How the route through (46,3) became available

The earlier list of four southbound approaches to the eastern loop applies **only while the entire guard family is intact**. At 43 trillion (46,3,E) is inside the protected twelve-pose circuit, and (43,0,E) in turn lies on a protected twenty-pose circuit. The stored bounds say how soon a switch could occur. They do not rank its probability.

* At 43,130,053,068,795 the eastbound read of 0 at (40,1) joins the twenty-pose circuit. The reflected turn changes five moves later. All twenty poses lose contact before home. The two new turns persist.
* At 43,168,028,516,437 the eastbound read of 0 at (43,0) connects the twelve-pose circuit. All twelve remain connected. The new trip starts at 43,168,028,516,660.
* At offset 191 it reaches (46,3,E). The ant reads 0, turns south and visits (46,2,S). A fresh start at the same gate after the write would go north. The westbound read of 4 at (45,2) cuts the new connection at offset 193. At offset 196 the actual ant reaches (44,0,S).

The two openings are 414 moves apart. The earlier preparation at column 40 precedes the column-43 opening by 37,975,447,642 moves. Replaying these local turns explains how the opportunity works once the ant returns. It does not predict the length of that wait.

## An intervention on four turns

On the board at 43,168,028,516,660 keep or undo the left turns at (40,1), (40,−2), (43,0), (43,−1). Undo means imposing 0 on a copy. A route to (46,3,E) requires the upper turn at column 43 and **either** turn at column 40. The upper turn at 40 gives offset 191. If only the lower one at 40 remains, the detour takes 20 extra moves. If both at 40 are undone, the route misses column 43. The lower turn at 43 controls the lower counterpart.

[Access44.lean](../lean/Access44.lean) checks the eleven-vertex graph. The [short example](../examples/east44.py) walks every contracted edge on the starting board and compares all [sixteen settings](../data/fourSwitches44.csv) with full uncompressed orbits. Asymmetric edits are frozen controls. We make no claim that all edited boards occur in the physical walk.

## Why the other two-move cuts add more than four poses

We worked this out **after** the two-half comparison. The four-cell case has a longer version. Given the pre-opening home orbit, look two steps beyond the opening P to the physical cutting pose B′. Find its opposite B on the home prefix before P. Count the frozen distance from B to P in moves, not in cells. Denote it by d.

The intervening departure Y can itself join a disjoint circuit. Let m be the length of that circuit, or zero if Y leaves the turn unchanged. Under the exchange and disjointness conditions below the detached loop gains **d + 2 + m** poses. In the square case d is 2 and m is zero.

Write X for the departures strictly between B and P, and T for any extra circuit inserted after Y. At the cut the new loop, starting from P′, is P′ Y T B′ X P D. It contains the original P′ D together with Y, the circuit T, B′, the arc X and P. Since X has d − 1 poses, this gives the formula. The [general path proof](../lean/Growth44.lean) checks the ordering of the two circuits and the size identity. The [physical comparison](../code/lengths44.py) checks that P joins a separate circuit, B falls strictly before P, B′ changes turn, and Y either keeps its turn or splices in a third circuit. It then checks the entire new orbit, including the sequence of inserted poses.

These conditions found all 104 complete two-move losses among the 782 insertions in the sample. The [measured lengths](../data/lengths44.csv) matched the formula in all 104 cases. There were 88 without a second insertion and 16 with one. The gains ranged from 4 to 44 poses. Two different ways to gain eight occurred at 43,118,649,605,060 (d = 2, m = 4) and 43,123,224,244,754 (d = 6, m = 0). The 44-pose gain at 43,037,002,299,631 used d = 42 and m = 0. This agreement does not establish a converse for unobserved cases.

## What to watch next

At 44 trillion the new loop still has 32 poses. The two openings lie one step apart on a diagonal, but (47,2,W) is outside this loop. A switch at (47,2,E) cannot directly join the current loop. Of the ten approaches in the [recomputed guard](../data/eastNext44.csv), two are ruled out as first switches by the order of compulsory visits. Of the remaining eight, (46,6,S) has the smallest lower bound, 31 complete trips. The site still needs reads 9 then 0. If this switch comes first, it gives a three-move frozen path to (48,7,E) while the physical ant turns west.

No approach meets the four-cell condition just by advancing its own digit to its next turn change on a copy of the final board. Other cells can change first. Track the order of visits and repeat the guard search after any earlier switch in the family.

## Scope

The three transcripts were started before the physical run. The loop-wide scan and the four-cell test were developed in the first half and fixed for the second half. The sixteen interventions and the general length comparison are retrospective. The fixed clocks, example comparisons and the clock differences were checked against the physical walk. No bound on the next side increase follows from them.
