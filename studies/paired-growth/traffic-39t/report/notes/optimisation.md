# Which comparisons buy certainty?

Start with the 103 eight-cell edits in [the 38-trillion search](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/gate-38t/). Each edit changes four upper counts and the corresponding four reflected counts by ±2 or ±4. The edit at (45,1) is always −2. This is a fixed test set. Further eliminations do not change its membership.

## What counts as a question

Let A be the measured count at a cell at 34 trillion. Its nth most recent departure reads (A − n) modulo 10. An edit m gives (A + m − n) modulo 10 at that same ordinal. Compare the two **turns**. A question excludes the edit if they differ. All queried ordinals exist for all alternatives. The clock labels when the reference walk reads the site. The alternate walk need not be there at that clock.

For the union of the edited sites, the three archived outer logs supply 540 departures between 31 and 34 trillion. The [audit](../code/windows39.py) checks count differences, digits, order, previous-departure links and both end stamps over 226 sites. Checkpoint stamps are stored one above the pre-read clock. The archive windows close just before 34 trillion and **include** their left endpoint, even when that cuts a trip. The two halves of a reflected trip have different clocks.

The 540 questions include 244 that distinguish no edit, 292 that distinguish some, and four that distinguish all 103. The four are the third and fourth most recent departures from (45,1) and (45,−2). The later pair read 6 versus 4 and the earlier pair read 5 versus 3. These are right versus left. The first two depths at these sites are uninformative.

## A lower bound and a construction

Require k distinct disagreements against every alternative. This survives k − 1 erasures if the retained comparisons are correct. It compares the measured ledger with each edit separately. It does not distinguish the edits from one another. Reflected observations count as separate ordinal questions. A single failed sensor could lose both.

Among 36 marked edits, each ordinary question excludes at most one. For q chosen questions of which v are universal, total coverage of these marked edits is at most q + 35v. It has to reach 36k. Also q must be at least k. Thus if u universal questions are available, the price is at least **36k − 35 min(k,u)**.

Use up to k universal questions, followed as needed by either or both of the disjoint 36-question lists A and B. List A becomes available at 32,738,252,715,864 and list B at 32,738,252,715,067, searching backwards. Edit 11 has exactly one available disagreement in the intervening 797-clock range and none in the later range. After that, edit 4 has just two ordinary disagreements in the entire archive. This proves feasibility exactly, including the cases where no finite number of questions will do.

See [the seven intervals](../data/windows39.csv), [the individual questions](../data/questions39.csv) and [the 36 marked edits](../data/packing39.csv). [Windows39.lean](../lean/Windows39.lean) proves sufficiency and optimality for any list of distinct questions for each prefix length from 0 to 540 and every natural k. The incidence lists are input to Lean. The Python reconstruction checks that the computed data and the embedded lists agree. The cost model excludes visit counts, heading evidence, simultaneous full-board samples and deductions from assumed reachability.
