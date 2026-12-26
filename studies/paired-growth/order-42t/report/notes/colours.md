# Which switches matter?

For a [closed pair](order.md), once eligibility is known the order on the upper **home path alone** determines readiness. The second path is still needed to check eligibility and to measure the protected arc for length preservation.

Record only the upper secondary switches, leaving out the last upper departure A. Separate them into X (the same turn as A) and Y (the other turn). Since a switch is a read of 0 or 4, this sorts the switches by the two digits. Use both incoming headings at a switching site to locate its two endpoints. An internal switch has two positions on the upper home path. A link to the other circuit has just one.

1. **Check the counts.** Unequal numbers of 0 and 4 rule out preparation immediately.
2. **Check the order.** Each Y switch has two positions on the home path. Make one column per Y and one row per X. In each entry put 1 if exactly one of that X switch's positions is strictly inside the Y interval. Otherwise put 0. Call the matrix B.
3. **Check independence.** For equal counts the pair is ready exactly when B has full rank using arithmetic modulo two. Equivalently, the only selection of columns with even sum in every row is the empty selection.

With six switches in total, a balanced case has one row and one column. The test simply asks whether the single entry is 1. The [matched examples](../examples/README42.md) include a failure despite balanced counts.

## Why the order on one path suffices

Round off every corner of the two old upper paths in a small disk around each lattice vertex, using disjoint quarter circles when both passages are present. This yields two embedded, disjoint arcs from the seam back to it. Edges between disks are distinct because of heading parity. At a switch, join the midpoints of the two rounded corners across the gap in that disk. These short joining segments are disjoint, and meet the paths only at their ends. For a right turn the segment is on the left of the oriented path, and for a left turn it is on the right. This applies at both ends.

The home arc cuts a sufficiently large upper half-disk into two disks. The second arc lies entirely on one side. At the middle site the passage at a is on that second arc. The short segment between A and a therefore identifies the side containing it. It follows that every link is of type X.

- Internal segments on the same side of the home path cannot alternate endpoints. Otherwise two joining segments in a disk would intersect.
- A type X internal segment also cannot enclose the home endpoint of a link. The pocket cut off between its endpoints does not meet the seam, so cannot contain the second arc. The link would have to cross the segment.
- Along the two oriented paths the links occur in reverse order. Both paths bound the common region on the same oriented side, as witnessed by the segment at the middle site. In a disk the disjoint segments between two boundary intervals have opposite orders in the boundary orientation. The common region here is a disk obtained by cutting along the two proper arcs.

Thus the order of the endpoints on the other path contributes no additional decision once membership of every tail has been checked.

## Binary equations

Write u for the column on X that equals 1 for links and 0 otherwise. In the [prefix equations](order.md) an internal diagonal vanishes. The entry between two internals records alternation, and an internal and a link give the strict containment test. The link block is all ones, by reverse order. Grouping by X and Y therefore gives the full system matrix

    M = [ u uᵀ   B ]
        [ Bᵀ     0 ].

Let x and y be the two vectors of jumps. Start the upper paths with different labels to identify their exits. In this case the inhomogeneous right hand side is (u,0), since just the links have tails on different paths. The change of label along the original home path is uᵀx. Internal jumps occur twice. A labelling with unchanged home exit exists exactly when B y = u has a solution. In one direction substitute uᵀx = 0 in the equations. In the other take x = 0. This is a test for keeping home even when other loops survive.

Set both input labels to zero to count extra loops. If u is in the column space of B, every x with Bᵀx = 0 satisfies uᵀx = 0. Hence the homogeneous solutions are exactly the two independent kernels of B and Bᵀ. There are no extra loops exactly when both kernels are trivial. For a finite matrix this is equivalent to B being square and invertible. Such a B automatically has u in its column space. This proves the three-step test.

More generally let r be the rank of B, k the total number of upper secondary switches, and δ the increase in rank on appending u as a column. If δ = 1, the homogeneous equations still force uᵀx = 0, since otherwise B y = u. This is one additional independent constraint on the kernel of Bᵀ. The number of upper loops is therefore k − 2r − δ. Home loses its original exit exactly when δ = 1.

[Colour42.lean](../lean/Colour42.lean) proves the equivalence for the grouped equations with the zero and adjoint hypotheses supplied. The planar argument and the identification of the matrix are on this page. The [instrumented upper replay](../code/colour42.hpp) checks the endpoint restrictions and reversed order, and compares the compressed prediction of both loop count and home placement with the two-path calculation, trip by trip. [Counts](../data/colour42.csv) give X and Y sizes, link count, rank, δ, and outcomes. This is an exploratory refinement made after inspecting the first samples.
