# The thirteenth contact takes at least nineteen trips

**Liam Welsh (lcww1) · 24 December 2026 · RLLLLRRRRR**

This is a computer-assisted result for the specified strip crossings. The geometry and numerical certificates below are separate parts of the argument. The two finite refutations do not depend on limiting how far the walker may travel sideways.

## Statement and scope

Consider the blank-start walk at a return to (0, 0, N). Number its subsequent home-to-home trips from 1. A contact here means one excursion into y ≥ 4, starting at a northbound arrival at y = 4 and ending just before the southbound arrival back at y = 3. Use the following pattern. The first twelve contacts occur on **consecutive** trips with no extra excursion on any of them. Trips between 12 and the thirteenth contact have no excursions into this strip.

| Contact | Up at x | Down at x on y = 3 |
|---|---:|---:|
| 1–5 | −2 | −3 |
| 6 | −2 | −3 or −5 |
| 7–11 | 0 | −5 |
| 12 | 0 | −5 or −7 |
| 13 | +2 | −7 |

Assume that contacts 12 and 13 both use the pose (1, 5, N). All 37 translated examples satisfy these conditions. The thirteenth contact must be on **trip 19 or later**. No edit budget, bound on horizontal displacement or time cutoff appears in the statement.

There are explicit finite starting boards for each of the three templates that attain 19 and pass the new column test. That makes the bound sharp in the class of tested constructions satisfying the necessary conditions. Attainment from the blank board remains open. This result does not bound arbitrary thirteenth excursions, sequences with earlier gaps, or windows with other inlets, landings or no shared pose.

## 1. Why only 15 and 17 need checking

The [Lean argument](../lean/Contact26.lean) combines [return spacing](../lean/Spacing24.lean), [recovery](../lean/Recovery25.lean) and [the visit bound](../lean/Traffic25.lean). Write n for the number of complete intervening trips and m for total departures at (0, 0) and (1, 0) in the first twelve trips.

* The shared pose has no intervening visits. Between consecutive uses of any fixed pose the number of missed trips is even. Thus the new trip number 13 + n is odd.
* The two central digits h and e after the twelve long trips force d = 11 − max(h, e) four-move squares. The actual intervening trips must include these d squares. In particular n ≥ d ≥ 2.
* Since m + d ≥ 24, any m ≤ 19 forces at least six skipped trips after rounding to an even number. Trip 15 would need m ≥ 22. Trip 17 would need m ≥ 20.

These facts hold for reachable home boards. In particular the first argument about a fixed pose uses both location and incoming heading. A common cell alone would be insufficient.

## 2. Why a 24-cell window is enough

[The generator](../code/right.py) retains x from −3 through 2 and y from 0 through 3. Both sides are open. Every genuine trip satisfying the hypotheses gives an assignment to the following variables. This direction of the implication is essential. An alleged satisfying assignment need not be a real walk.

1. **Visits and digits.** There are two legal headings at each cell. A vertical arrival is legal when x + y is even. Each of the 48 poses appears at most once per trip. Use the digit at the start of the trip to determine the turn. The frozen-step theorem in [Excursion](../lean/Excursion.lean) justifies this even for a second arrival at the same cell. At the next home, advance the digit by the number of used headings modulo ten. A completed trip crosses from y ≥ 0 to y < 0 once. Its only crossing back is at home, by [Axis.onlyHome](../lean/Axis.lean).
2. **Alignment.** Mark each legal pose by whether its edge label agrees with that of home. A visit requires agreement. The two labels at one cell are equal exactly for odd digits. The frozen successor has the same label. After a trip both home and visited labels toggle. Hence an unvisited pose reverses its relative mark. These are consequences of [Paint](../lean/Paint.lean) and ReturnSpacing.labelsAtEnd. The optional equal-axis-mark filter is disabled in both certificates.
3. **Internal connections.** For a selected turn within the window, the departure is present exactly when its successor is present. The converse follows from injectivity of the frozen step and the existence of a predecessor for each noninitial visit. H is the sole northbound start on y = 0. There is at most one downward exit from that row.
4. **Order.** Index the actual retained poses of each trip from zero in their original order. For a retained predecessor p before q, the Boolean implication “p has index at least k ⇒ q has index at least k+1” holds for 0 ≤ k < 48. Every pose has the zero bit and no pose has bit 48. Unused poses can be assigned rank zero. This rules out disconnected cycles even if their local turns would fit.
5. **The exterior.** A return across the left edge must have a distinct earlier exit on the left. A return across the right edge must have a distinct earlier exit on the right. The known strip excursion is the sole route over the top. When it lands at x = −3 it directly supplies the southbound pose there. When it lands farther west the top departure may supply an arbitrary later left-edge return. At the ambiguous sixth contact the generator even allows an extra possible connection. This enlarges the permitted set. There is no matching rule for outside digits or time spent outside. A real walk assigns each return its immediately preceding retained departure, so no predecessor has to serve twice.
6. **Central digits.** Before trip t, for t = 1 through 13, the pair has age t − 1 and budget 13 − t. These are the lower bounds from the completed prefix and remaining suffix, with their sum capped at 12 by [TwoCells](../lean/TwoCells.lean). The starting pair after twelve trips must also permit enough time for recovery before the proposed next contact. The checker compares the Python tables with all 100 entries of the Lean tables.

A real earlier trajectory would therefore satisfy one of the two finite systems. Each system leads to a contradiction. The exterior can be arbitrarily wide. We first tested closed rectangles, then removed the side walls. Simply allowing arbitrary entries from outside produced false positives from cycles disconnected from home. Ordering each return after its supplying departure is important.

## 3. Checkable evidence

| Candidate trip | Boolean variables | Original clauses | Verified inferences | Result |
|---|---:|---:|---:|---|
| 15 | 41,042 | 120,557 | 175 | Impossible |
| 17 | 46,510 | 136,316 | 58,403 | Impossible |
| 19 | 51,978 | 152,075 | Direct assignment | Feasible |

CaDiCaL 2.1.2 produced text LRAT proofs. The supplied files retain just the dependencies of the final empty clause. The independent standard-library [checker](../code/certificates.py) regenerates the clauses, assumes the opposite of each proposed new clause, follows the listed unit implications and demands a contradiction. The last verified clause must be empty. All retained inferences use reverse unit propagation. [Glucose 4.2](../data/second.log) agreed independently.

[Positive controls](../code/positive.py) assign **every variable** in the trip-19 system directly from each of six physical replays. All 152,075 clauses hold in each assignment. The earlier three constructions fail the even-column invariant. Three new boards satisfy it, mirror symmetry, full row and column checks, local edge parity and return spacing. They reproduce all 13 strip traces. [All 74 replays](../data/positive.csv) cover 37 translations twice. The templates are controls, not 74 independent discoveries.

The Lean kernel checks the spacing and visit arguments. The reduction in section 2 is a mathematical argument with executable code, not a Lean formalisation of the encoding. The proof verifier checks the two Boolean contradictions. To review the result, start by auditing the mapping in section 2 against the generator, then run the checks below from the directory containing report.

```sh
python3 -B report/code/certificates.py
python3 -B report/code/positive.py --all
sh report/lean/check.sh
```

To regenerate the solver input use `python3 -B report/code/right.py trial.cnf 17 2 1 0 -3`. Run `cadical --lrat --no-binary trial.cnf trial.lrat`. Exit code 20 means unsatisfiable. Change 17 to 15 for the other case. The [exploratory search](../code/lanes.py) and [completion script](../code/complete26.py) used python-sat 1.9.dev27. They are unnecessary for checking either the refutations or the physical examples.
