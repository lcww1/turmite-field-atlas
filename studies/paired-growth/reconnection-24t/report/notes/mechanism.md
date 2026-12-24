# What decides a reconnection?

Liam Welsh · 24 December 2026 · `RLLLLRRRRR`

A *trip* ends at the first return to (0, 0, N). Freeze a board by continuing to turn at the digits it contains without incrementing them. A target is a pose, including its heading. Call it linked when its frozen path reaches home. On the measured finite cycles this is equivalent to home reaching the target. Even a very brief link can matter. Continuing on the original trip may cut it before the next home.

## The first opening can be detected from the old route

During a trip that completes, the current walker has a frozen path to home along the remaining part of its trip. A read at a site changes the turn only on a 0 or 4. Such a change exchanges the outgoing edges for the two legal headings at the site. The walker takes the old edge. Immediately afterwards the opposite incoming heading points along the remainder of the trip.

Suppose the target is disconnected. The walker cannot itself be on the target's route, since the walker has a path home. The first switch at a site on the detached route therefore gives the target access to home via the opposite heading. Until then, **every pose on the ordered route stays the same**. We can store the route once, watch its sites and ignore changes elsewhere for purposes of detecting this first opening. The physical walker still has to reach a relevant switch.

* [Memory.stable and Memory.retained](../lean/Memory.lean) establish exact route persistence during disconnection and retention of the cutting site.
* [Memory.first](../lean/Opening.lean) proves the two directions of the first-opening test using the retained route.

A cut leaves a pose at the cutting cell on the disconnected route. Its radius bounds the new minimum from above. This guarantees progress if the last cut lies strictly inside the previous minimum radius. When the cut lies farther out, some other pose can still keep the minimum low. Neither rule guarantees monotonic progress. The centre trip beginning at 9,388,238,105,860 actually goes from radius 41 to 42 after the cut at (44, 2, S). This is a counterexample for the centre. The marker is a separate empirical question.

## When reconnection has a deadline

Suppose the stored route contains W = (1, 0, W) and the eastern neighbour currently turns right. If no link occurs at any intervening step, its turn at W cannot change. The digits at home and the eastern neighbour then bound the number of remaining quiet trips.

Let h and e be those two digits. On a right-turn digit define r(0) = 1 and r(d) = 11 − d for d from 5 to 9. This counts increments through the next right-to-left change. Begin with r(e) and add

* 5 − h if home turns left
* 0 if home turns right and r(e) ≤ r(h)
* 4 otherwise.

This integer lies between one and ten. When both cells turn right the walker traces a four-move square and advances both digits by one. When home turns left we use the allowed visit counts from the two-cell analysis. The rank strictly decreases on every completed trip on which disconnection persists. Thus if enough trips complete, a link must occur within the stated bound. The bound concerns a **projection at some physical step**, with no guarantee of survival, a time in moves or eventual growth.

[Reopen.deadline](../lean/Reopen.lean) proves the rank inequality. [Reopen.reconnect](../lean/Deadline.lean) gives the actual step on the physical walk by that deadline. At 23,400,589,264,376 the pair was (7, 5). The tenth trip was needed. This makes ten sharp for these hypotheses. By contrast, the approach at 23,458,561,470,576 lacked W and took twelve trips. A radius of one alone is insufficient.

## Which path survives?

At the end of the opening trip, exchange the two incoming connections at every site with a net change of turn. At all other sites keep the old connection. Starting from home, follow the resulting pieces of old circuits. These pieces give the exact next first-return path. [Bridge.exactTrip](../lean/Splice.lean) proves this on reachable home boards with the stated finite path certificate. The Python routine builds the path from pre-trip circuits and visit counts. It checks the result against literal updating motion. The following trip is withheld from the prediction.

In the [shorter two cases](../lean/Bridge.lean) even less work is necessary. If home ends turning right and the east cell changes from right to left, insert the old stretch strictly between (1, 0, W) and (1, −1, N) after the first two moves. If home itself changes from right to left, use the stretch strictly between (0, 0, S) and (0, −1, E) after the first move. Each case requires an intact intervening path which avoids home. For the miss at 19,169,271,985,036 the western stretch makes a four-move home cycle. The centre is left out, even though a two-move link existed during the previous trip.

The regular grid test samples every ten billion moves at the preceding home. It asks about W's **own** route regardless of whether the distant marker or centre is present. Each eligible checkpoint supplies only the starting board. The simulation advances through the opening trip, then reconstructs the next trip from the old circuits. Independent literal replay checks the opening and the ordered poses. This is a deterministic consistency check. Nearby boards need not be independent, and the short formulas need not cover every case.
