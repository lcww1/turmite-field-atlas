# Prospective check for RLLLLRRRRR

Continue from the full verified state at 100,000,000,000 through 1,000,000,000,000. Use Tim’s literal word and east/north positive coordinates. The previous run ended on side 148. Use the original first landing T(148), not the restart clock, when measuring the next waiting interval.

For every subsequent odd arrival s = 2n+1 test the following separately, including after any failure.

* Fixed return pose (10*2−n, n) north from the preceding even corner (n, −n) south, with displacement (−1,+1) from the previous odd entry.
* First expansion after 4s−42 moves. Fixed turn string (RRLL)^(n−10) RRRL (LRRL)^(n−1) LR, and pre-read colours 0021 (0011)^(n−11) 0002 (1001)^(n−1) 10.
* Exactly two departure writes on the future crossing sites during [T(s−1),T(s)). Count all writes even if the colour wraps, test two distinct changed sites and require clocks T(s−1) and T(s)−2.
* Check the fixed route even when the ant deviates. Separately derive the observed leg lengths and inset from the actual turn word, without assuming the original pattern survives. Record any change in inset, any loss of shape, and departures from the two-write condition as different outcomes. Never infer persistence from a waiting interval.
* Record actual landing states at every new side and the first 8s+64 reads following each odd entry, capped by the physical horizon. A long or open gap is a failed timing prediction once it exceeds the predicted clock. Unexposed predictions are undecided.
* At side 149 the fixed prediction is (−54,74) north, then 554 moves to (75,−75) south, conditional on the return. No prediction is made for the waiting time, or that another expansion must occur.
