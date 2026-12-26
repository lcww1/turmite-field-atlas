# Thirty-six recent turns or one older turn

## Which question does this answer?

Use the 103 edited count ledgers left open after the [backward checks](traffic.md). Each differs from the measured home at 34 trillion moves and changes the disputed history from W to C. Compare a turn at a specified site and visit ordinal before that cut. A question costs one turn, irrespective of where it occurred or how long a lookup takes. We ask how many answers from the actual walk are sufficient to exclude all 103 edits by **direct disagreement**.

The window begins at the home at 32,738,252,714,860 and ends just before 34 trillion. Its starting point is the earlier home used for the four-cell contradiction. This window is a retrospective choice. The result is conditional on the stated set of edits and questions. A timestamp, heading, colour, whole path fragment or interval with no visits would be a different observation model. Using a different earlier cut may change the answer.

## Reduction to 66 questions

Write n for the measured departure count at the cut. At depth k from the cut, the measured answer is the turn for (n−k) mod 10. For an edit by m at that site the answer uses (n+m−k) mod 10. The question is indexed relative to the cut. It does not require the control to make that visit at the measured timestamp. We use the actual count differences to select which ordinal questions are in the recent archive. All proposed counts have sufficient prior visits for the questions tested.

A site unchanged by every candidate cannot help. The reflected site gives identical exclusions since the edits, the counts at both homes and the indexed answers are symmetric. The [upper-half records](../reference/turns38.csv) contain 105 departures at the possible changed sites during this window. Only 66 give different answers under at least one edit. The [question list](../data/questions38.csv) records the clock, heading, depth, measured turn, number excluded and whether a question was selected. Blank owner means no assignment is needed for the lower bound.

## Why the minimum is exactly 36

* **Upper bound.** The 36 selected questions jointly exclude every one of the 103 edits. The search branches on an uncovered edit and tries every question that would exclude it.
* **Lower bound.** We exhibited 36 edits with pairwise disjoint sets of possible excluding questions. A single comparison can exclude at most one of those 36. The [incidence list](../data/packing38.csv) marks those edits. Their identifiers refer to [the inverse tests](../data/inverse38.csv).

[The Python check](../code/cover38.py) rebuilds the incidence list from counts, tests the proposed answers and compares the literal table with the Lean input. [Cover38.lean](../lean/Cover38.lean) checks the upper bound and proves that any covering list must be at least that long. Its conclusion concerns the supplied finite table. It does not depend on trusting a search algorithm's assertion of optimality.

## Why older turns help

All 103 open candidates have gate digit 7 at the cut, compared to 9 on the recorded board. The depth-three right turn at (45,1) at 31,797,232,741,026 already excludes them all. Digit 7 would require a left turn at that visit. The depth-four right turn at 31,797,232,740,538 gives a stronger result. It selects 9 across the entire five-digit domain, even allowing 8. That last step is independent of the sparse search and uses [the gate argument](inference.md). With no home symmetry assumption, use the corresponding depth-four turn at each gate.

For a compact archive it is useful to keep each gate's earlier indexed turns, together with visit counts at the cuts. A recent time window alone drops the turn that is most informative here.
