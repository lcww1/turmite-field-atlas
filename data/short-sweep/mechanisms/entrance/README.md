# When does a change at G require exterior paint?

[Research overview](../README.md) · [New starts](prepared.json) · [Physical checks](checked.csv) · [Local Lean proof](Volley.lean)

The [completed period-732 catalogue](https://github.com/lcww1/turmite-highway-atlas/blob/f669e120368bd1ae0215663f9f342ac2ad85b03b/CENTRAL732.md) asks whether a blank approach can supply two more entries at G. We can exclude the earlier *prescribed histories* under a local condition, and construct **56 different approaches** that leave the crucial four exterior sites unpainted. The global blank question remains open.

## A return to F that cannot be postponed

Use the [short-target notation](https://github.com/lcww1/turmite-highway-atlas/blob/f669e120368bd1ae0215663f9f342ac2ad85b03b/PERIOD732.md). Put $m=n-2$. In the local east-facing frame let $G=(0,-4)$, $U=(0,-5)$, $B=(1,-5)$, $V=(1,-4)$ and $K=(2,-4)$. The exterior site called B in our code is J in the [period-812 notation](https://github.com/lcww1/turmite-highway-atlas/blob/613461e3253d3339e61221ae3bad522451c945c9/PERIOD812.md), distinct from the protected inlet called B in the catalogue. A step west from U enters F. A step west from V enters G.

Before the first entry to G, assume no visits to G or V, no southbound contact at U or V, and only the two free arrival directions into the initially blank exterior cells, north at U or west at B. If $1\le f<m$ west entries to F have already occurred, then U has been used $f$ times and B at most $m$ times. Each early north arrival at U goes west. Each early west arrival at B goes south. The first trigger is the right turn on B's zero-based rank $m$, which sends the head north to V.

From that trigger there must be **exactly $m-f+1$ consecutive G visits followed immediately by F**. Until the last one the head loops through G, U, B and V. At U's rank $m$ its right turn sends it west to F. [Volley.volley](Volley.lean) proves this for the local transition system for arbitrary $m$ using only the first two runs of turns. The [kernel receipt](volley.log) lists the axioms. Mapping a proposed physical itinerary into the hypotheses is a separate step.

Both published high-G preparations begin their relevant part with one F visit and $m$ G visits. The required next inlet is B in the protected list, so those particular instructions cannot be used unchanged from the stated local start. The result does not rule out other high-G orders of entry. Indeed, the new constructions avoid the obstruction by removing that early F.

## Exact checks of the exterior contacts

[filter.py](filter.py) tracks the count at U, B and V in chronological order. It grants arbitrary travel once outside these three cells and the protected region. It explicitly processes every south arrival from the protected region at U or V, every F/G return and the possibility of returning via another inlet. The forced prefix has $6n-3$ letters. At its end the counter saturates and *both* turns are permitted. Therefore rejection rules out a realisation under these hypotheses. Acceptance alone gives no physical exterior path.

Across all short splits at references 5 through 10, **none of the 3,024 published prescribed schedules passed** from three untouched exterior sites and a free outside arrival. All 194 [actual blank histories](real.csv) passed, including the two changed-F controls and the K=22 example. A head starting directly at V facing south could first leave these cells with a count of one at V. Allowing this state admits 112 ordinary-G schedules of type 10. It still admits none of the 1,512 high-G schedules. [Case table](prescribed.csv) · [Census](tally.log)

A separate [four-cell count search](loop.cpp) retains G and grants free incoming contacts to the square. This relaxation permits high G. Its [minimum B counts](loop.csv) distinguish demands that would look identical from G alone. In particular, at ten with F=9, U=17, V=20, it needs at least 29 departures at B. With U=20 the minimum falls to 19. These are relaxed counts, excluding a start internal to the square.

### New check at reference eleven

The [period-812 release](https://github.com/lcww1/turmite-highway-atlas/blob/613461e3253d3339e61221ae3bad522451c945c9/PERIOD812.md) became available during this study. I applied the unchanged filter to its observed entry strings. All 280 selected orders and two additional examples passed, including a 12-entry F case. The 282 traces all have ten G entries. [Results](eleven.csv) · [Filter digest](extension.log)

## Constructive repair

At split $(0,0,0)$, remove one F or G call and reinsert it elsewhere. Keep the same target. Across the two high-G schedules at each reference from five through ten, no single relocation passed. Search a second relocation from each target-preserving first relocation at five and ten. At ten, 11 and one surviving contact strings respectively pass. [Search ledger](repairs.csv)

[construct.py](construct.py) extracts an insertion pattern, tests it for each reference from five through 32 and restores K to the required blank sites. [east.py](east.py) finds legal visits using the actual forced letters throughout U, B, V and K. The remaining connections use shortest exterior paths found by breadth-first search, avoiding both protected rays and these four cells. Disjoint letter intervals implement the paths on **36 painted cells** elsewhere, following the [original compiler](https://github.com/lcww1/turmite-highway-atlas/blob/f669e120368bd1ae0215663f9f342ac2ad85b03b/data/family-24/period-732/returns.py). Each reference has one primitive rule and two finite starts, realising F counts $m+1$ and $m+3$ with G at $m+3$ in both. At ten they use 22 departures from V and 49 from K.

[Independent replay](check_prepared.py) takes only the saved literal words, head poses, cells and clocks. It follows the actual walker through the short pose and three periods of length $80n-68$. It compares the full first and translated second colour fields restricted to the union of all future departure rays. This set is closed under the drift, so the comparison propagates by induction. The primitive turn sequence rules out any smaller translating period. These integer checks cover 56 records. No extrapolation beyond 32 is needed.

## The blank search

The [frozen neighbourhood protocol](protocol.md) tested 18,308 primitive words at reference nine and 44,928 at ten, with an exclusive deadline of 120,000 moves and no grid escapes. The paired detector recovered all ten separate controls. Independent literal replay checked full protected counts on each hit. It saw 876 and 11 hits respectively. There were no changes at G and no newly filled length-88 orders. [Inputs and hashes](search.log) · [Approaches](approaches.csv)

Each of the 17 longer reference-ten histories already has a [specific conflict](conflicts.csv) at length 88. A cell's departure rank fixes its required turn modulo 88. The first disagreement between two such ranks prevents this *same history* at that length. This places a deadline on when a shorter approach must diverge. It says nothing about other histories.

Next add the southern site $(2,-5)$ and the western supply to K to the four blank sites. Generate candidate histories that pass the local tests first, then seek the exterior through blank-compatible turns. The new seeds supply positive controls at each stage.

## Reproduction

Use Python 3.11 or later, clang++ with C++17 and Lean 4.34.1. Set `H` to [Highway Atlas 613461e](https://github.com/lcww1/turmite-highway-atlas/tree/613461e3253d3339e61221ae3bad522451c945c9) checkout root. Run in a fresh copy of this directory with `tmp` set to a fresh scratch directory. The search writes the two small target tables and raw hits into that directory.

~~~sh
python3 -B search.py "$H" "$tmp" >search.log
python3 -B histories.py "$H" "$tmp"
python3 -B tally.py "$H" >tally.log
python3 -B extension.py "$H"
python3 -B repair.py "$H"
python3 -B construct.py "$H" >build.log
python3 -B check_prepared.py
clang++ -std=c++17 -O3 loop.cpp -o "$tmp/loop"
echo n,F,U,V,B_min,external >loop.csv
for i in 5 6 7 8 9 10
do
    "$tmp/loop" "$i" >>loop.csv
done
lean -o Volley.olean Volley.lean
LEAN_PATH="$PWD" leanchecker -v Volley
~~~
