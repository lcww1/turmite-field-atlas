# How many pairs does it take to reconnect home?

At move 42,000,000,128,148 a 20-move trip changes the connections among five old circuits. Hold the two middle changes fixed. Home can no longer reach the original upper middle pose (3,0,E). Restoring either the pair at offset 1 or the pair at offset 6 suffices. Each pair can be avoided. **Zero pairs are individually indispensable, yet one restoration is necessary.**

This is the distinction the [26-circuit example](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/order-42t/) could not resolve. There, all 13 pairs in the unique shortest solution were indispensable. Here we can compute the true minimum even when several routes work.

## The decision problem

A pose includes its incoming heading. Freeze the digits and trace the resulting successors without writing. For RLLLLRRRRR, a physical departure changes a site's turn precisely when it reads 0 or 4. In the reachable parity there are two possible incoming headings at each cell. Changing the turn exchanges the successors of those two poses.

Take the home trip starting at H = (0,0,N). Call the sequence of departing poses P and its length n. The path on the initial frozen board agrees with the physical trip in the cases examined. Its two middle departures are A = P[n/2 − 1] above the seam and B = P[n/2] below it. Fix the final turns at both of those cells. Starting from the **end** board, allow each other pair of reflected turn changes to be restored to its original setting at unit cost. Ask for the minimum total cost to make the frozen orbit from H visit A. All such trials use copies. The recorded physical trajectory is unchanged.

## A shortest path gives an exact answer

Let f be any successor map. Let m pair disjoint vertices and fix every other vertex, so m(m(v)) = v. Selecting a pair exchanges its successors once and for all. In a second graph a walker may freely choose at every departure between v → f(v) at cost zero and v → f(m(v)) at cost one.

**Budget theorem.** For a single source and target and any nonnegative integer b, there is a fixed selection of at most b pairs reaching the target exactly when the second graph has a walk to it costing at most b. There is no restriction on the number of original circuits.

One way to see the result is to take a least-cost walk and remove cycles. If it uses the ordinary departure at one member and the exchanged departure at the other, both lead to the same next vertex. This contradicts simplicity. If it uses both exchanged departures, the ordinary departure at the first member leads directly to the successor taken at the second. Taking that shortcut saves two. Thus the least-cost walk can be implemented by a consistent fixed selection. Conversely, take a minimum fixed selection and stop on the first visit to the target. There can be no unused selected pair. If both members of a selected pair are used, undoing it makes the same shortcut and preserves the remaining path. This contradicts minimality. So each selected pair is charged once.

[Route43.budget](../lean/Route43.lean) proves the budget equivalence in Lean by following the surviving suffix of a path after changing a pair. The proof works without a finite vertex set. The ability to exchange exactly two successors and the single target matter. The result gives no joint guarantee for two targets.

## Why only the upper half is needed

At a reflected home cut, changing a reflected pair apparently exchanges four successors. Regard a pose as its incoming edge. Reflect that edge in y = −½ and reverse it. This fixes the seam crossings. A frozen path from H that crosses down follows the reflected reverse of its upper path back to H. An upper target is reachable precisely when it occurs before that crossing. Keeping only the upper half now leaves one exchange per choice.

[Fold43.foldedBudget](../lean/Fold43.lean) proves this reduction given the stated reflection identities and agreement of the upper successors. The [program](../examples/routes43.py) checks the fields, the physical trip, the changes in reflected pairs and the chosen solution on the uncompressed full board. Segments that have no choice are contracted for the search. A downward crossing is a dead end for a new upper target.

## Counting solutions and diagnosing bottlenecks

Compute minimum remaining costs by 0–1 breadth-first search backwards from the target. On a shortest route an ordinary departure preserves the distance and a paid departure lowers it by one. Follow the unique ordinary continuation at each distance, stopping on a repeat or when it ceases to be optimal. Sum the numbers of continuations after each possible optimal paid departure, caching shared results. At distance zero exactly one empty continuation is needed.

The two members of a switch cannot both offer optimal paid departures. Each one's paid successor is the other's ordinary successor, so this would force each member's distance to be strictly greater than the other's. Each useful label therefore belongs to a single distance level. Two different optimal routes that first separate on a choice use different sets of switches. The first switches one member and the second cannot pay for its mate later. This lets us count **sets**. The product of the numbers of options at the levels would overcount when earlier choices constrain later ones.

* A level with just one possible paid label forces that label in every minimum set.
* For each such label forbid both paid departures and solve again. If home loses every route, the label is indispensable in every feasible set. Otherwise avoiding it just costs more.
* At 42,000,002,229,508 the two minimum sets are {5,19} and {18,19}. A longer solution avoids 19. At 42,000,000,324,012 the three minima share {0,2,12} and add either {4,7}, {4,9} or {9,10}.

## The opposite heading

Write a and b for the opposite incoming headings at A and B. Test a separately. When a and b lie on the same old circuit, the [protected arc](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/arc-41t/) from b to a starts at a different upward entrance. None of the internal departure sites lies on P. The predecessor of each pose is unique, so even arbitrarily many of the allowed changes cannot connect H to that entrance or the protected chain ending at a.

When the old circuit through a stays entirely above the seam, restore every optional pair. The original prefix reaches A, whose changed departure now goes to the old successor of a. Following the rest of that circuit reaches a. [Opposite43](../lean/Opposite43.lean) proves these two implications with the path hypotheses supplied. For each eligible trip we checked which hypothesis holds and compared with a second shortest-path search. The circuit test is specific to this setting.

## Evidence and reproducibility

The [ten-million-move control](../data/pilot43.csv) starts at 42 trillion. It contains 732,093 complete home trips. Of these, 46,227 had both middle changes and one to nine optional pairs. For each we enumerated every subset and checked both target headings, covering 728,996 settings. In 33,814 cases at least three old circuits were involved. There were 274 cases with multiple minima and 372 where the indispensable count underestimated the minimum, including 104 with a positive minimum and no indispensable pair. The endpoint agreed with the separate Ryzen pilot. This control uses a different selection from the outer-region census and must not be added to it.

The [small examples](../examples/README43.md) need only Python. The [full table](../data/routes43.csv) records the initial clock and rank, the original trip length n, the number k of optional pairs, the number of old circuits touched and the number of poses on them. The fields home and after give frozen home lengths before and after one optimal repair on the final board. The fields distance, ways, forced and critical give the minimum, number of minimum sets, number shared by every minimum and number indispensable in all solutions. Alternatives counts all distinct labels used by any minimum. A value of −1 in opp_distance means unreachable. The feasible counts are measured only where tested is positive. Totals in [the block table](../data/routeBlocks43.csv) distinguish complete trips, repeated frames and boundary exclusions.

Lean proves the graph results under the indicated hypotheses. Enumeration, witness construction, the counts and the link to the physical trajectory are computational checks. A small repair distance on a frozen board does not predict when the evolving ant will supply those changes.
