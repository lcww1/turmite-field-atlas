# Counting exits from a fresh half-plane

**For LRL, each of the first 19 entries across a fresh cut must return or force a nonzero read after a trip of radius at least eight.** In the latter case the read can occur on a previous entry. The calculation allows arbitrary re-entry heights of the required parity.

Here a fresh cut is a line between lattice columns. The initial head and all initial nonzero colours must lie strictly on the near side. Rotate by a multiple of a quarter turn so the far side is x ≥ 0. An entry crosses from x = −1 to x = 0, heading east. The excursion ends on reaching x = −1 again. A trip joins consecutive departures from a single cell. Its radius is the largest displacement from the cell in the maximum norm during that trip.

The [complete counts](counts.csv) give a second formulation. Let hᵢ be the running maximum of the depth column through row i. Before first reaching x = hᵢ+1 there must have been at least i westward exits or a nonzero read of radius at least eight based in 0 ≤ x ≤ hᵢ. Both departures of that trip are in those columns, though its intervening positions need not be. For i = 19 the depth bound is **19**. The latest query clock recorded is **839**, with entry clock zero. The search includes positions where a violating read can stop an excursion. These are upper bounds obtained from an enlarged set of histories.

## Consequences for translation

If a trajectory from finite paint has a translating tail of period P and displacement with maximum coordinate magnitude D > 0, and all sufficiently late nonzero first returns have radius at most seven, then

    P ≥ 78 D.

This is a conditional improvement over the [unrestricted factor 66](../../../excursions/returns/). No claim of translation or an all-time radius bound is made. Literal positive powers inherit these conclusions by reducing colours modulo three.

Choose the time origin late enough for the radius assumption. Take the current head as spatial origin. Let an integer B ≥ 0 bound the current paint in the direction of positive maximum drift, now east. For a later position with x = R after T moves, count westward exits over all cuts to the right of B. For each i from 1 to 19, every cut x ≥ j with B < j < R−hᵢ must already have an ith exit. The number W of west steps therefore satisfies

    W ≥ Σᵢ max(0, R−B−hᵢ−1).

By alternation of axes, R+2W ≤ (T+1)/2. Consequently 78 R ≤ T + 801 + 78 B. Substitute R = mD and T = mP in the translating tail, then let m grow.

### A test for any segment of a blank walk

Let S and C denote the period factor and offset above. In any segment of T moves let R be the maximum norm of its net displacement and V the number of **distinct cells** with a nonzero first return of radius at least eight read during that segment. The preceding departure may predate the segment. Then

    S R ≤ T + C + 7 S + (C−1) V.

Rotate towards the displacement and restart at the segment's first position. For a cut j ≥ 8 in these coordinates and an i with j+hᵢ < R, the absence of a qualifying read in columns j through j+hᵢ implies at least i exits. To see this, clear all initial paint at and beyond j when restarting. Up to first arrival at j+hᵢ+1 this changes no moves. An initial nonzero read at a site in those columns would already be a qualifying read, since its preceding departure exists on the original blank walk and the segment begins at least eight from that site. The new cut is fresh, so the entrance argument applies.

A missing ith exit can therefore be charged to such a site in the hᵢ+1 columns. One site covers at most hᵢ+1 charges at that index. Hence W ≥ Σᵢ max(0, R−7−hᵢ−1) − V Σᵢ (hᵢ+1). Combining this with R+2W ≤ (T+1)/2 gives the stated estimate. This variant also holds for a finite seed after the last first read of an initially painted cell that is ever read.

### A lower bound on the number of large returns

Drop the radius assumption. Keep the same starting convention in a translating tail. Let Vₘ count distinct cells with a nonzero first return of radius at least eight with both departures in the next m complete periods. Then

    liminf Vₘ/m ≥ max(0, (78 D−P)/220).

Indeed consider the cuts with B < j ≤ R−93. By the [unrestricted first 16 entrances](../../../excursions/returns/) all have at least 16 exits since their earlier depths are at most 92. For any missing ith exit, 17 ≤ i ≤ 19, charge one deficit to a witnessing read in columns j through j+hᵢ. The same base cell can cover at most hᵢ+1 cuts for that i. Thus

    W ≥ 19 max(0, R−93−B) − Vₘ Σ_{i=17}^{19} (hᵢ+1).

With R = mD and T = mP, use R+2W ≤ (T+1)/2 again. Subtract the upper bound for W from the first term on the right, divide by m, and let m grow. The [density divisor](bounds.csv) is four times the sum in the last display. This counts distinct base cells over the whole time interval, allowing a cell to be used in several of the charging arguments. In particular a translating tail faster than the conditional bound would need a positive density of radius-eight witnesses.

## How the finite search works

The [unrestricted entrance proof](../../../excursions/returns/) joins earlier components at their first contact with the current excursion. The radius assumption permits smaller components. Represent one by a set of nonzero colours and a positive integer cost. There is no requirement that different excursions have disjoint footprints. It is only the components' currently stored sets that must be disjoint. Initially the collection is empty.

At the end of each completed excursion maintain these properties for every history without a violating read in the far half-plane.

1. The stored sets are disjoint. Every stored colour is its actual physical value.
2. Every far-side nonzero colour still within seven of every position since it was written is stored. An omitted nonzero can never be read again without a violation. The same holds if it is already too far from the head by the time the next entry starts.
3. The sum of the component costs is at most the number of past entries.

Some stored colours may already be too old. This causes no problem. While the head is on the near side it cannot change a far-side colour. Ignoring near-side movements in tests of staleness can only let additional histories through.

### First contact

Translate the new entry to y = 0. All eastward entries are on the same checkerboard class because the movement axes alternate. Therefore earlier configurations are translated by even vertical shifts only. At the first query of a site not already assigned in this excursion, either leave it blank or place one entire earlier component, aligned to give a nonzero colour there. A potential placement must be disjoint from all previously queried sites and other components already selected. No placement is needed if a nonzero would already violate the radius test.

For a physical history up to its first violation, select a component exactly at the first query of one of its sites. Such a site actually holds a nonzero value. Any other site in that component must be unqueried, or the component would have been selected earlier. Omitted nonzero sites cannot be read before the violation. The branch thus reproduces every departure before the violation, and reaches the position of a violating read even if its colour had been omitted. This last observation is why all reached positions are counted, including those in unfinished branches.

During the excursion, a nonzero read is checked against the positions since its previous departure or, on first contact, since the pre-entry position (−1,0). Track writes on the real lattice until exit or a failed test. The guard terminates the program with an error.

### Updating the collection

At an exit, combine all selected components and the current excursion into one new set. Keep each final nonzero on these sites unless its distance from the head exceeded seven since its last write. For an unchanged entry colour test the whole excursion including the pre-entry position and the exit. All kept sites lie in 0 ≤ x ≤ 6 and within seven rows of the exit. Normalize the lowest occupied row to 0 or 1 by an even translation. Discard the empty set.

The unselected components need no changes. They have no overlap with the current excursion's queries or with selected components. The new set stores physical values and covers every colour still capable of a quiet read. Its cost is one plus the sum of the selected costs. Replacing it by an identical translated set of lower cost is safe because only those colours and the upper bound on cost are used later. This proves the three properties by induction. It does not presume that omitted paint is physically erased, that every assembly is attainable or that parity is preserved after discarding colours.

### Exhaustion and the last two levels

At level i, try the current entry with i−1 units of earlier components available. Every sequence of first contacts is covered at the level given by one plus its actual total selected cost. To see this for an infinite excursion, note that the number of components available at its start is finite. Its first contacts would therefore have stabilized after finite time. Such a branch would have reached the guard. Saving only exits that spend the full budget suffices since an exit spending less is covered at a lower level.

The last two levels need no retained library. A component of cost 18 can be the only selected component in a level-19 entry. Blank first and second reads would immediately send the head west. Thus this component must meet (0,0) or (0,1). Replay each such placement immediately on generating the component. Each aligned adjacent pair is considered once, even if both are occupied. Components may repeat at this level. The remaining final trials use only components of cost at most 17.

## Audit

[blocks.cpp](blocks.cpp) continues the walk in place, using timestamps of visits to the four offset lines and undoing writes on return. [recompute.cpp](recompute.cpp) restarts from the entry at each attachment and compares positions directly. It permits the next attachment only later in the replay. The two programs use distinct key layouts and check full key equality when coalescing. They agree on each field of each level. These are external computations.

In [counts.csv](counts.csv), calls count search invocations, exits count completed full-budget trials, and stops count radius violations seen by the simulator, including those on branches with unspent budget. These counts describe the work performed. Multiple branches can represent the same trajectory. The next two columns count newly retained normalized sets and their total number of sites. Both are zero in the streamed and final levels. The remaining columns bound the latest query clock, x coordinate and absolute lateral offset. Take running maxima over levels.

Run with Python 3 and a C++17 compiler. The quick check streams a smaller pair of terminal levels and compares the two implementations. The full check uses several GB of RAM and recomputes all levels sequentially, once per implementation.

```sh
python3 -B verify.py
python3 -B verify.py --full
```
