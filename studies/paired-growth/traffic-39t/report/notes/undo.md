# Which altered histories break on their own?

The earlier turn questions and the three absolute counts use observations of the blank walk. This test has a different aim. Starting at home at 34 trillion moves, decrement the proposed counts and undo the **candidate's own** turns. Charge each directed transition to the total for that candidate. Negative remaining traffic excludes the candidate, even if the altered trajectory has departed from the measured one. The proof of the traffic identities is in [Incidence38](../lean/Incidence38.lean).

## Three ways to check the calculation

1. [Direct stepping](../code/deeper39.py) starts at the home closing each edit's first changed trip in reverse. The earlier study checked that every later read in the measured suffix gives the same turn with the edit. The direct test checks up to ten billion individual inverse moves for each of the 103 candidates.
2. [The boundary method](../code/shell39.cpp) starts at 34 trillion itself. Use the recorded reverse excursions outside radius 27. If two walks have identical interior counts and identical poses when entering the interior in reverse, their next interior leg is identical, up to a shift of clock. The next exterior leg must be calculated with the edited counts. It can change length or route. Reuse the next interior leg only after comparing the full pose. The calculation explicitly stops at any failure to align. [Shell39](../lean/Shell39.lean) proves the interior substitution rule, clock accounting and a budget inequality. The compiled replay and the measured data are outside the kernel proof.
3. [The smaller square](../code/inner39.cpp) regenerates 127 blocks from home 32,738,252,714,860 to home 34,000,000,000,000. These span one short initial block and 126 nominal ten-billion-move intervals, with each endpoint taken at the most recent home. It uses the upper half of each trip and its time-reversed reflection. Every block checks its trip count, all endpoint digits and the full counts outside the smaller cut. The contact encoder independently reverses the excursions, checks both endpoints of each leg and verifies the outer counts. The original reference path always returns to its exact earlier counts.

Radius is max(|x|, y, −1−y). An exterior departure is one at or beyond the indicated radius. The compressed data contain a label for the exit and an elapsed interior gap for each excursion, plus endpoint counts and block digests. Given the actual upper endpoint in time, these determine the other crossing pose and the duration. Decode with [contacts39.py](../code/contacts39.py). The input stream comes from the actual walk. Reusing an interior segment relies on matching the state variables on which the inverse step depends, never on requiring the edited past to follow the earlier observed turns.

## The distinction matters

At radius 27, **91 of 103** histories spend a transition they do not have. There are two clusters, with 88 failures in the excursion ending at reference clock 32,738,252,715,943 and three in the one ending at 31,797,232,740,675. These are the reference exit times. Individual edited failure clocks differ.

Take edit 9. At the decisive excursion its clock is eight ahead. At 32,738,252,715,474 the reverse walk would need one more south-facing right turn at (−43,−1), reading 5. This is reverse move 2,618,948,946 from its changed-trip endpoint. A billion moves missed it. The boundary replay, the uninterrupted inverse and the portable Python example all agree.

The remaining 12 lose alignment. A larger replayed region advances both groups, without finding a negative budget.

| Edits | First mismatch at radius 27, reference exit | At radius 18 | Additional reference moves |
|---|---:|---:|---:|
| 65–69, 74, 76, 79 | 33,248,188,359,054 | 33,234,579,148,228 | 13,609,210,826 |
| 70, 72, 78, 80 | 33,618,294,004,686 | 33,615,939,207,516 | 2,354,797,170 |

Each reference exit in the table starts the first excursion that fails the pose comparison in reverse. An unaligned result is inconclusive. One earlier north-to-east departure at (−42,−2) excludes all twelve under the separate [prefix test](traffic.md). A negative budget within a candidate's own undo sequence remains a stronger kind of witness.

The [comparison table](../data/compare39.csv) separates the three searches. The [reduced observation table](../data/reduced39.csv) repeats the turn-only calculation on the smaller populations.
