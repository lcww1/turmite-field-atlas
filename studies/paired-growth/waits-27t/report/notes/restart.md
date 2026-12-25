# When two passages begin on the same circuit

Liam Welsh · 25 December 2026 · Exploratory analysis after scoring

The largest timing error of the new interval was trial 87. Its placement has A at (−5,27), with local north rotated to east. Both passages started on the same 116-pose circuit. The forecast allowed 1,761,221 trips. The first split took 32,284,206, a factor of 18.33 longer.

On trip 355,579 the walker used both passages. Both digits advanced and remained equal. On returning home at move 26,960,135,471,404 the two passages now lay on different circuits. The two passages had to be separated before one could be used alone. The wait from separation to the first unequal trip lasted 31,928,627 trips. Recomputing the traffic score on that board gave about 18.06 million additional trips. It also selected A correctly. The original side forecast had abstained.

## Check on all six intervals

We revisited the 27 switched placements whose passages initially shared one circuit. In 24 we observed the first return home with two distinct circuits. Two of these reached the end of observation before a digit split, leaving 22 completed cases. In 20 of the 22, both upward passages were used during the separating trip. Separation can also occur without either passage being used.

The [calculation](../code/restart.py) extracts the board at the first such separation, using the original trial clocks. It reuses exactly the earlier traffic, score definition and constant. [Individual forecasts](../data/restart.csv) retain the original and revised forecast of the total gap.

* The revised total was closer in 22 of 22. The median factor error fell from 6.31 to 1.06. The clock already ran for part of the gap, so this comparison favours updating.
* For a fairer comparison, start both clocks at separation and estimate **only the remaining gap**. Use the initial score for one forecast and the new score for the other. Recomputing improved 20 of 22 estimates. Median factor error fell from 5.65 to 1.70. Fifteen revised estimates were within a factor of two. Side calls were correct in 21 of 22 cases.
* In the 26–27 trillion interval alone, all four completed cases improved in total time, three improved for the remaining gap and all four side calls were correct.

The follow-up was prompted by the worst miss. These are small, selected, correlated samples. This is a candidate mechanism for a future test and does not amend the frozen results.

## Proposed next test

Use the same placement rule and one-billion-move exposure in the next interval. Limit the primary comparison to placements first seen in that interval, excluding all orientations and positions already sampled together during 21–27 trillion. For initially shared circuits, keep the original forecast. At the first home where the passages lie on distinct circuits, record the elapsed gap and both estimates of the remaining gap before examining later arrivals. Use counts from 26–27 trillion for both estimates, including any ties and zero scores. Record coverage, unfinished cases, absolute factor errors and side calls. Also record whether the separating trip used both passages. Report all placements separately to show how much the exclusions cost. Do not pool the new scores with this exploratory set.
