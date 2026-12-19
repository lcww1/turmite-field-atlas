# A finite graph at every excursion radius

For a mixed L/R word of length n, start from any finite paint on the square lattice. Use the colour before increment and turn before moving. At a nonzero read, the radius is the largest distance in the maximum norm from that site since the previous departure there. First reads of seed sites have no predecessor.

Fix r ≥ 1. Three statements are equivalent.

1. Some finite seed has all sufficiently late nonzero reads of radius at most r.
2. The ideal [half-plane test](https://github.com/lcww1/turmite-field-atlas/tree/main/data/short-sweep/excursions/radius) at r has an excursion that neither exits nor reaches a marked nonzero. Here the test has no computational guard.
3. The graph below has a cycle with zero net rotation, nonzero drift and no future query of a discarded nonzero site.

Statement 3 constructs an actual translating trajectory from a finite seed. It need not start blank. The decision procedure works separately for each fixed r. The all-radii question remains open. [Quiet intervals](QUIET.md) give explicit time bounds and examples. The [ring inequality](RINGS.md) gives a separate all-scale obstruction using only distances from a centre.

## The moving square

Use a square of (r+1) by (r+1) cells. Keep the square fixed until the head takes a step out through an edge. Then shift it one unit in the direction of the step, dropping the opposite row or column and introducing a blank one. Simulate the physical rule within it.

This implements the exact lifetime of a retained colour. A just-written cell and the head are initially together in the square. So long as the cell remains, the head is at distance at most r. At the first shift dropping the cell, the head is at distance r+1 along that axis. The cell's nonzero colour, if any, must therefore never be queried again in a path with this radius bound. The artificial simulation treats dropped cells as blank on re-entry. We test for the omitted queries separately.

Consider a real path satisfying statement 1 after clock a. Increase a past every first read of an initially painted cell that will ever be read. At a retain the nonzero writes whose sites have stayed within r of the head since the write. Include the head itself. This set has **pairwise diameter at most r**. Of any two writes the earlier one was live at the time of the later one. Hence the whole set fits in one moving square. Any omitted nonzero can never be queried again, since its first subsequent read would be a forbidden late read or an initial paint exception. By induction the moving square reproduces the real walk, with no future query of any dropped nonzero.

There are infinitely many shifts. Indeed no mixed ant can stay in a finite set. Among sites visited infinitely often choose one maximal in x+y. Eventually only its west and south edges can be used. The incoming axis is fixed at each site by alternation of axes and checkerboard parity. This would force a single turn at every late departure there, contrary to the mixed word. The same argument shows that from any square state the next shift occurs after finitely many moves.

## The graph and its cycles

Immediately after each shift, rotate and translate so the incoming heading is north and the square is [0,r]². The top row y=r is blank. The state consists of the head index on it and the lower r rows. The number of encodings is

    M = (r+1) n^(r(r+1)).

All encodings are allowed, including those whose reachability from blank is unknown. There is one directed edge per state, obtained by simulating to the next shift and normalising again. Therefore a cycle is reached after at most M edges.

Lift one traversal of a cycle back into physical coordinates, preserving headings. A nontrivial net rotation implies bounded motion, since any plane isometry of this form has order two or four. Zero rotation with zero drift is bounded as well. Neither can describe a real mixed path forever. Otherwise the physical path repeats every P moves with nonzero displacement D. Record every dropped nonzero site q and drop clock t in the first block, where the starting head has clock zero. Test for

    q = z(j) + k D,      0 ≤ j < P,    k ≥ 0,    j+kP ≥ t.

For each j one nonzero component of D determines the only possible integer k. A match gives a future query and rejects the cycle. Considering drops in the first block suffices by translation. A cycle reached in the proof of statement 1 therefore passes all tests.

Conversely, seed the square of a passing cycle exactly as encoded and leave the rest of the plane blank. Until the first query of a dropped nonzero, the physical evolution agrees with the moving square. The test prohibits that query forever. Every nonzero read with a previous departure therefore has radius at most r. This proves statements 1 and 3 equivalent.

## One more layer

The larger graph can be generated using the same inner dynamics plus a single layer of memory. Nest an (r+1)² square in an (r+2)² square, both containing the head. The extra cells form one row and one column with a shared corner, 2r+3 colours in total. Two bits say on which sides they lie. Run the real updates in the inner square. At every inner shift update the two squares by the following rule.

* If the leading edges coincide, shift both. Forget the outer trailing line and introduce a blank leading line. The old inner trailing line is now in the extra layer.
* If the leading edges differ, shift only the inner square. Restore the entering line from the extra layer. The opposite line joins that layer. The outer tape is unchanged by this change of representation.

The two cases preserve nesting and implement exactly the larger moving square. After an inner shift the extra line along that axis is always on the trailing side. Thus after the first such shift, a restore happens precisely on a **reversal in that axis's shift sequence**, ignoring intervening shifts on the other axis. The entering line after a restore can contain nonzero colours, so the top-row-blank state count M does not apply to those intermediate inner states.

Suppose r is excluded but r+1 supports a passing cycle. The lifted walk must have arbitrarily late reads with radius exactly r+1. For such a read let p be the site. The inner square dropped p when the head first went r+1 away. The outer square retained p throughout. Before the read, p must re-enter the inner square carrying that nonzero colour. After the drop it lies just beyond the inner square on one axis, within the outer square. While the inner square is displaced along that axis, the only way to bring p back is to reverse on it, possibly after shifts on the other axis. More precisely, take the **last** shift before the read changing p from outside to inside the inner square. The entering line on that shift must be restored. Because p was previously inside at its write, the inner square had shifted away on this same axis since then. Thus this restoring shift is a reversal. Every gain of an admissible radius requires arbitrarily late restorations of this kind. Showing they are incompatible with a drifting cycle for all r remains open.

## Half-plane equivalence and explicit search bounds

In the half-plane test, each excursion starts at (0,0) heading east on the retained list from the previous exit, with vertical recentering. Drop nonzeros that could no longer be live at exit or entry. While inside the half-plane keep dropped nonzeros marked and stop on querying one. An ideal failure must include a single nonreturning excursion. There are only finitely many exit lists, and if every outgoing simulation terminates their maximum depth is finite. An endless sequence of simulated exits does not constitute failure.

A nonreturning excursion gives statement 1. Take just its starting list as an actual finite seed. The earlier synthetic re-entries need never be realised. As long as no marked site is queried, and the path never exits to the west, this is exact physical dynamics. All nonzero reads with a preceding write in the excursion have radius at most r.

Conversely statement 1 gives a translating tail by the graph argument. Rotate so that it drifts east. Choose a vertical cut beyond all initial paint and the finite prefix before this tail. The actual heights of successive entries satisfy the parity restriction of the half-plane test. A discarded nonzero could only be read at radius greater than r. Thus the simulated entries follow the actual path in the half-plane and never stop on a marked cell. There is a last entry since the head tends east. Its simulation never exits, proving statement 2.

The following explicit bounds suffice in principle.

* An exit list and the exit head have diameter at most r. This holds initially, is preserved by filtering at re-entry, and follows within each excursion by the earlier-write argument. At x=−1 the retained support lies in columns 0 through r−1, and in r+1 consecutive rows whose interval contains the exit height. Hence there are at most M lists. At most 2r nontrivial signed odd height offsets need be considered per list, plus the blank entry.
* Including the head index, heading and square contents, there are at most N = 4(r+1)² n^((r+1)²) moving states without rotations, up to translation. From any entry choose one containing square. Run the artificial dynamics without alarms. By time N there are equal states at clocks a and a+P with a+P ≤ N. The positions then repeat by translation D.
* It suffices to examine clocks through T = N(2N+r+3) for an exit or a first query of a dropped nonzero. To see this, continue the artificial simulation on the whole plane. A negative east component of D forces an exit within N+1 further blocks. Otherwise an exit, if possible, occurs by the end of the first repeat block. For a first collision a drop at time u ≥ a+P can be shifted back by one block together with its future query, contradicting firstness. Thus u < a+P. The dropped site lies within N+r of the entry. A later query at z(a+i)+jD, 0 ≤ i < P, has base point within N of the entry. If D is nonzero this gives j ≤ 2N+r. If D is zero, one extra block suffices for any collision. The displayed T covers all these cases. Bounded artificial motion with no alarm would contradict the mixed-word escape argument.

The same argument gives a temporal bound on a real walk when the graph has no passing cycle. From any clock past all first reads of initial paint, retain the actual live set as above. If no qualifying read occurs, the moving square exactly predicts the motions up to that point. An outside nonzero ignored at the start is either never queried, or would already cause a qualifying read. Every first query of a dropped nonzero forces a qualifying read unless one has occurred earlier. If neither event occurs through T, the predicted motion has no future collision by the preceding bound. It cannot be bounded, and it produces a passing cycle, a contradiction. Thus each interval of T+1 sufficiently late reads contains a nonzero read of radius greater than r.

This bound applies to the mathematical search. Resource guards in a program remain explicit failure conditions.

## Evidence

| LRL radius | States | Cycles | Turning | Zero drift | Blocked drift | Passing |
|---:|---:|---:|---:|---:|---:|---:|
| 1 | 18 | 1 | 1 | 0 | 0 | 0 |
| 2 | 2,187 | 2 | 1 | 0 | 1 | 0 |
| 3 | 2,125,764 | 4 | 4 | 0 | 0 | 0 |
| 4 | 17,433,922,005 | 8 | 5 | 2 | 1 | 0 |

A drifting cycle is only a candidate. At radius two, state 1168 appears to drift by (1,−1) in 18 moves. It drops the nonzero site (2,1) at clock 12 and queries that site at clock 18. The candidate fails. At radius four, state 1164370052 appears to drift by (−2,2) over 116 moves but drops (2,0) at clock 45 and queries it at clock 64. In contrast the LLR control passes at radius two with period 18, and LLLR passes at radius three with period 52.

[orbit.cpp](orbit.cpp) marks each graph vertex once. On a path of previously unmarked states the first repeat either joins a completed path or identifies one new cycle. It replays each cycle from its least index. A guard overrun invalidates the computation. [cycles.csv](cycles.csv) has fields word, r, states, cycles, cyclic states, turning cycles, zero-drift cycles, blocked drifting cycles, passing cycles, maximum shifts per cycle, maximum moves per cycle and maximum nonzero drops per cycle.

[drift.txt](drift.txt) gives word, r, state index, shifts, moves, dx, dy and verdict for each drifting candidate. B means blocked and H means passing. The index is the head x plus r+1 times the base-n number whose consecutive digits, least significant first, give rows y=0 through r−1 in increasing x. [replay.py](replay.py) independently checks these candidates using a fixed physical frame, deletion by actual distance and an integer dot-product test.

    python3 -B replay.py
    python3 -B replay.py --small
    python3 -B replay.py --full

The first command checks the recorded candidates. The second rebuilds all graphs through radius three. The third includes the radius-four LRL computation of 17,433,922,005 states, needing over 2 GB of memory. The graph enumerations are external computations without a Lean kernel proof.

## Why the apparent 116-move translation fails

[Replay the two paths](physical.py) with `python3 -B physical.py`. Start with state 1164370052, the head at (2,4) facing north and the rest of the plane blank outside the decoded square. This is a finite test seed. No claim of blank reachability is made.

At clock 45 the head reaches (−3,2), five cells west of the coloured site (2,0). The radius-four model forgets that site's colour 1. At clock 64 the head is there facing south. The physical ant reads 1 and turns right. The model reads 0 and turns left.

| Clock | Physical ant | Moving-square model |
|---:|---|---|
| 64 | (2,0), south | (2,0), south |
| 65 | (1,0), west | (3,0), east |
| 116 | (2,2), south | (0,6), north |

The full physical tape and head agreed with Golly 5.0 RuleLoader and pinned TurmiteCore at twelve clocks including 45, 64, 65 and 116. The independent endpoint checks concern the actual seed. The step-by-step replay checks the first difference. This comparison also illustrates the need for the future-query test even on a cycle with nonzero drift.
