# Measuring the wait for a connection

Liam Welsh (lcww1) · RLLLLRRRRR · 45–46 trillion moves

## Three different observations

At a departure clock t the ant has already moved t times. It reads a digit, turns left on 1–4 and right otherwise, increments the digit modulo ten and moves. Only a read of 0 or 4 changes the turn for a later visitor. Headings N, E, S and W are encoded as 0, 1, 2 and 3. A pose includes its incoming heading. A trip starts and ends at (0,0,N).

* **Touch.** The ant reads a cell of the detached loop. It approaches with the other heading allowed at that site.
* **Connection.** The write changes the prescribed turn. This exchanges the successors of the two headings at that cell. The home circuit now includes the previously detached loop. We use the switching departure clock t throughout, although the changed board first exists at t+1.
* **Arrival.** The ant physically departs from an original pose. A later cut can prevent this, even on a trip that contains a connection.

Circuits are computed with the digits held fixed. The physical walk writes on every move. The [23-trip example](../examples/README46.md) and [interactive map](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/eastern-return-46t/eastern.html) show why these observations can be far apart.

## Two distinct selections

**Two-move losses.** The [protocol](../input/protocol.md) fixes the upper region at y ≥ 0 and max(|x|, y) ≥ 35. Score every turn change there that inserts a detached circuit into the home circuit. A positive case keeps all the inserted poses connected after one further move and loses them all after two. From the pre-opening board the rule gives the gain as the backward distance to the partner of the cut, plus two, plus the size of a third circuit if one is spliced in between. The [registered program](../code/growth46.py) stores the decision and lengths. The [checker](../code/test46.py) also reconstructs the cyclic order from the formula and compares it to the writing walk.

The reduced solver starts from the 45-trillion state and uses no later measurements. The physical process records a digest at the start of each ten-billion-move block. The two processes ran on the same Ryzen. This orders their results but cannot measure relative speed. We group by trip start, include negative calls, and require a [matching digest](../data/receipts46.csv) for advance credit. The three older forecast streams use samples of the physical progress after a call and receipt times. Those checks are weaker. The streams share a reduction, so we do not count them as independent replications.

**Five named poses.** The eastern example revealed a problem in the original validator at block 23. It looked for candidate trips in the outer departures. Once a loop runs into the interior, an entire trip can change its membership without a single outer departure. We retained that ledger for the upper-region test and replaced the separate membership check with [a scan at all radii](../code/five46.cpp). No forecast file, selection rule, deadline or physical observation was changed to make the scores agree.

Between the home boards associated with consecutive checkpoints, visit counts give the number of switching writes at each original loop cell. If there are none, the target starts detached and there are no target reads, that interval is clear. Otherwise the scanner follows the individual moves and updates the monitored circuits. It recovers the start board of each candidate trip by reversing the steps. [Python](../code/inner46.py) checks the screen, order of trips, boards, visible outer reads and membership after every switch. The small witness shows the affected trips. The full scan is needed to exclude additional events in the gaps.

## Following an enlarged circuit

At the closing home compare two boards. One is the physical field. In the other, restore just the opening and cutting cells to their pre-opening values. Require the new ordered circuit to persist on the first board and the old ordered circuit to persist on the second, with every old pose retained by the new circuit. [All exclusion reasons](../data/eligibility46.csv) are recorded. Continuous follow-up also requires every enlarged pose to be in the outer band, max(|x|, y, −1−y) ≥ 27. This is a stricter coverage requirement than the five-pose scan. The [follow-up table](../data/followups46.csv) retains the untracked rows.

For a tracked loop start at its closing home. Stop at the first switching departure on any loop cell or censor at 46 trillion. Record the first actual departure from an original pose separately. A missing value means no observation by the cutoff. Exposure varies, so the rate tables allow a common 100 billion moves and use half-open windows. For the ten-billion landmark, exclude every case that has already connected before that point. Trips can be shared. Pair comparisons reuse loops.

## What is fixed by the digits?

The visits required to switch are 1, 4, 3, 2, 1, 6, 5, 4, 3, 2 for starting digits 0 through 9. A non-switching write reduces the site's remaining visits by exactly one. Until a switch, the loop's prescribed turns are invariant. The [proof](../lean/Contact46.lean) allows arbitrary marked sites and an arbitrary deterministic move from a pose and a turn.

* `shadow` compares a walk suppressing writes on the marks with a writing walk that has the same turns there and the same digits elsewhere. If all marked counts remain below quota, their departure sites and final poses agree.
* `firstSwitch` includes the next physical move when a count first reaches quota. The move agrees and the write leaves the opposite turn for the next visit.

Thus an earlier switch in an edited field can be read directly from the natural visit stream up to its first switch. The [edited boards](../data/edits46.csv) either advance each unready digit one step towards a switch or set every digit on the loop ready. Both edits preserve the initial turns. The second makes the switch time equal to the first touch. Changing digits this way cannot bring forward the first touch. If the stream ends with no switch for an edit, that clock is unknown. The theorem does not extend this shared route beyond the first switch. It also does not derive the future visit stream.

## What changes outside the loop?

For each [exposed heading](../data/offers46.csv) compute the cheapest approach from home that avoids entering the loop. Following a prescribed turn costs zero. Taking an alternative costs its current visit quota. Add the final cell's quota for the price of entry. A route cost treats alternatives independently and has no units of elapsed physical time. Tied minima are all credited in the inclusive score. The sole-minimum score demands a unique winner.

For [each sampled board](../data/repriced46.csv), take the last completed home before the checkpoint or the start of the successful trip. Restore only loop digits to their closing values. Check that the outside approach prices are unchanged by this restoration. Then separate the difference in minimum price into

* **Outside change** = restored minimum minus closing minimum.
* **Local change** = actual minimum minus restored minimum.

The two minima can select different entrances. At the start of a successful trip the eventual winning site is on the free route and ready, so the minimum must already be one. This is a retrospective check. The [prefix differences](../data/changedRoute46.csv) list departures along that successful approach where the prescribed turn differs from the closing board. They do not establish that each difference is individually necessary.

The [additional comparison](radius-plan.md) was specified while the physical walk, growth calls and all three other generators were short of 45.60 trillion. See the [record at registration](radius-start.txt). It tests a pattern noticed after the eastern episode. For the earlier five intervals, [radius_sources46.py](../code/radius_sources46.py) rebuilds [the reference data](../reference/radius-45.csv) from the [45-trillion release](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-loop-access-45t-20261226). Compare windows only within each interval. Count a switch within the window before a censored observation, and exclude overlapping windows, double censoring and exact time ties. Pairs tied on one predictor are excluded from the head-to-head comparison.

These results describe one deterministic trajectory. The proof covers the local conditional statement. It does not certify the simulator, establish a general law of return times or predict when side 153 will occur.
