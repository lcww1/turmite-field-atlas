# Earlier crossings must keep supplying the final one

**A translating LRL tail with a late radius cap of seven needs at least 82 moves per column of advance.** At each sufficiently distant cut the final entrance needs a history of at least 27 earlier nonzero reads linking completed excursions. At least 23 such reads lie in the cut's first column. The walk would have to keep meeting these constraints on successive overlapping cuts. Whether it can do so remains open.

Take east as an axis of positive drift. A cut separates columns j−1 and j. Consider j beyond all paint and head positions at the start of the quiet tail. An excursion begins on crossing east and ends on the next westward exit. A link is a nonzero read whose preceding departure occurred in another excursion across that cut.

* [Twenty returns](entries20/) are forced before the walk can advance twenty columns from the cut while staying quiet. In a translating tail this gives P ≥ 82D for period P and advance D > 0. The same calculation quantifies the cost of violations on arbitrary segments of a blank walk.
* [The supply calculation](links/) counts the earlier excursions that actually supplied the last one, together with their own suppliers. Even before the last entry they require at least 27 links, at least 23 links in column j and at least 34 nonzero reads there in total. The three lower bounds are separate and their counts overlap. The earlier [fifteen-site requirement](https://github.com/lcww1/turmite-field-atlas/tree/dffa023963f680c54703771746c6813aec3dae0e/data/short-sweep/induction/seven/quota14) applies after the last entry.
* [Counting turns in pairs](links/#a-constraint-on-the-neighbouring-cut) forces at least 54 visits in column j before the last entrance. If cut j has exactly twenty exits, at least 7 exits across the next cut must already occur before that last entrance.
* In each sufficiently late period, at least 24D distinct nonzero reads follow a trip that went west of their site. Including trips that did not go west, at least 35D reads are nonzero. Both conclusions follow by [accounting for shared reads](links/#accounting-across-adjacent-cuts) across different cuts.

The calculations use two C++17 implementations per search. Their agreement is computational evidence outside the Lean kernel. For the checks below, the worker count applies to the final two levels of the twenty-entry search. The remaining searches run sequentially to limit memory. The full run needs several GB of memory.

    python3 -B verify.py
    python3 -B verify.py --full --jobs 3
