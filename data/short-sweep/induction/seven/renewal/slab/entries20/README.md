# Twenty returns across a fresh cut

For LRL, take a vertical cut between x = −1 and x = 0, initially with the head and all nonzero colours to its west. An excursion begins when the head crosses east and ends on the next crossing west. For a nonzero read, the radius is the greatest maximum-norm distance from its site since the previous departure from that site.

**Before the first arrival at x = 20, there must be twenty completed excursions or a nonzero read of radius at least eight based in columns 0 through 19.** In an infinite walk staying quiet at seven, none of the first twenty excursions can remain east of the cut forever. The previous calculation covered [nineteen entries](https://github.com/lcww1/turmite-field-atlas/tree/dffa023963f680c54703771746c6813aec3dae0e/data/short-sweep/induction/seven/entries). These are external exhaustive calculations. They leave the general radius-seven question open.

## Calculation

Write hᵢ for the largest depth in the first i rows of [counts.csv](counts.csv). For each i through 20, replace 20 in the arrival and exit counts above with hᵢ+1 and i respectively, and take the read in columns 0 through hᵢ. The latest queried clock over all rows is 839, with zero on arrival. All reached positions count, even a position where a violating read stops the trial. An earlier omission of a stale colour can change the result of that read, so the position itself is the endpoint used in the proof.

We use the same excursion construction as in the nineteen-entry calculation. At exit, represent the previous excursions by components storing disjoint sets of sites with their true nonzero colours. A component costs at most the number of excursions it represents. Keep every nonzero site still within seven of all positions since it was written. Older colours can be omitted, since reading one would itself violate the cap. A dormant component may retain stale sites.

In a new excursion, branch at the first query of an unassigned site. Try zero and each compatible placement of an earlier component giving a nonzero there. Require disjointness from earlier placements and all previous queries. All entry heights agree modulo two by axis alternation, so only even vertical translations are needed. The actual path makes exactly such choices up to its first violation, selecting a component on first contact. At exit, combine all selected components with this excursion. Keep final nonzeros passing the radius test since their latest write, or since the pre-entry position for unchanged earlier colours. Include the exit in this test. Deduplicate the resulting sets up to even vertical translation, retaining the least cost. Unselected components are unchanged. The sum of costs is bounded by the number of excursions already completed.

Each level i allows i−1 units of prior components. Save only exits spending the full allowance since cheaper exits occur at an earlier level. An infinite excursion would eventually have selected all the components it ever uses and would hit the step guard. Hitting a guard aborts the run.

### Indexing and parallel checks

For a run through level N, store whole sets but omit some first-contact index entries. Before selecting a component of cost g, the total cost h already selected satisfies h+1 ≤ N−g. The prefix to that query is covered at level h+1, including the query position. Thus when g > N−g we can index just the sites no farther than the running depth already computed through level N−g. This only restricts first contact. The rest of the component remains available once placed.

The final two levels stream the same cases as the earlier calculation. A component of cost N−1 must be the sole supplier. It must touch (0,0) or (0,1) after alignment, since two blank turns exit west. Try each such alignment when the component is generated. Other level-N cases draw from the ordinary library.

The last two levels can use several workers. The [in-place search](blocks.cpp) divides branches by the identifier of the first component bringing selected cost to at least six. The [restarting search](recompute.cpp) does this at five. The component identifier modulo the worker count chooses one owner. A single worker counts shared prefixes. One implementation tracks visits to lines eight units away, the other scans the route since the write. Full keys are compared on collisions.

Calls count search invocations, exits count full-budget returns and stops include violations even with unspent allowance. Sets and anchors count new normalized sets and indexed sites, respectively. The streamed and final levels retain neither. Branches need not correspond to distinct physical trajectories. The two searches agree on all fields.

## Consequences

Let R be the advance along the chosen positive axis in T moves after restarting with head at the origin. Let B ≥ 0 bound the initial paint in this direction. Under the radius cap the westward step count W satisfies

    W ≥ Σᵢ max(0, R−B−hᵢ−1).

Each term counts cuts beyond B where an ith exit was required. Since moves alternate axes, R+2W ≤ (T+1)/2. With Σᵢ (hᵢ+1) = 220 this gives 82R ≤ T+881+82B. In a translating tail of period P advancing D > 0 columns, choose the origin late enough for the cap, use whole periods and let their number tend to infinity. Thus **P ≥ 82D**. Rotation permits D to be the maximum norm of the drift.

In any T-move segment of a blank walk let R be the maximum norm of net displacement and V count distinct sites with a radius-eight-or-larger nonzero read in the segment, including trips beginning earlier. Then

    82R ≤ T + 1,455 + 880V.

Restart at the beginning of the segment and consider cuts j ≥ 8 in the advance direction. For j+hᵢ < R, an absent ith exit requires a charged read in columns j through j+hᵢ. Indeed, clearing paint at and beyond j would reproduce the path until the first use of a cleared colour. Such a use already qualifies by distance from the restart point. If none occurs before arrival at j+hᵢ+1, apply the fresh-cut result there. A site can absorb at most hᵢ+1 charges for i. Thus replace B above with 7 and subtract at most 220V from the lower bound for W.

Even without a cap, let Vₘ count distinct such sites with both departures within m complete periods of a translating tail. Then

    liminf Vₘ/m ≥ max(0, (82D−P)/300).

Use the [unrestricted sixteen entries](https://github.com/lcww1/turmite-field-atlas/tree/dffa023963f680c54703771746c6813aec3dae0e/data/short-sweep/excursions/returns) on B < j ≤ R−93. Only indices 17 through 20 can give deficits there. The sum of hᵢ+1 for these four is 75. Hence W ≥ 20 max(0,R−93−B) − 75Vₘ. Set T = mP and R = mD and apply axis alternation as before. All bounds extend to positive powers of LRL by reducing colours modulo three.

## Reproduction

Use Python 3 and a C++17 compiler with threads. The default compares both programs through eleven levels and checks the saved bounds. The full recomputation needs several GB of memory. The programs run one at a time.

    python3 -B verify.py
    python3 -B verify.py --full --jobs 3
