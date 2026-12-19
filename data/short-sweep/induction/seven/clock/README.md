# At least ten earlier writes at every late clock

Suppose a finite LRL start eventually keeps every nonzero return within radius seven. At **every sufficiently late clock t**, the next 832 departures (including t) must use at least ten distinct cells whose first reads in this window are nonzero. These cells were already painted at t. This is a constraint between last entrances as well as at them. No direction of future travel is prescribed.

More locally, take any window of 832 moves quiet at seven. Assume the head at its start is more than 54 cells in maximum distance from the initial head and each initially painted cell. Then the same ten-cell conclusion holds. The remoteness assumption is automatic sufficiently late under the proposed cap. Indeed the cap implies a translating tail with nonzero drift by the [memory criterion](https://github.com/lcww1/turmite-lean/tree/2857473da3ec147cc7ac5dfd15cba69a73f9355a/studies/radius-induction/). First reads of initially painted cells that will ever be seen have passed by then. Powers use the colour reduced modulo three.

## Removing the current parity defect

Rotate and translate the starting head to (0,0) facing east. Unlike the half-plane test, the path can cross to the west. The [conserved right-face charge](../../six/) gives even corner sum on each right face in the search panel **except** the one with lower left corner (−1,−1). Its corner sum is odd. Initial paint and the starting head of the full walk are too far away to contribute. Every queried coordinate has absolute value at most 51. The programs abort if this guard or the time guard is reached.

Flip the occupancy bit of every site (x,0) for x < 0. Along this ray, consecutive sites are diagonal edges of the right-face graph meeting at the alternating faces above and below the line. Every interior face on the ray has two flips, and the marked face has just one. Thus all interior right faces now have even corner sum. Equally, one may flip x ≥ 0 instead, starting at the same marked face. This correction is **only** for the parity equation. First-read costs and motion always use the physical colours.

Connect the two opposite left faces through each queried site. Any simple cycle of those edges encloses only right faces of the panel. Adding their equations cancels internal edges in pairs, so the corrected bits have zero sum around the cycle. Hence a simultaneous XOR potential exists, by choosing an arbitrary bit in each connected component and extending it along edges. The two choices of ray impose equivalent constraints, since their difference flips an entire horizontal line.

## Search and consequence

At a first query try all three colours unless too far from an earlier position, or the allowance of nonzero first reads is exhausted. In those cases only zero remains. Keep ordinary LRL dynamics at later contacts. End a branch at a parity conflict or a known nonzero read after exceeding seven. There is no exit boundary. Each three-way branch contributes two to the excess branch count.

[ray.cpp](ray.cpp) uses the west ray, counts outward line crossings and stores potential differences in a forest. [opencheck.cpp](opencheck.cpp) uses the east ray, the last clock at each offset line and explicit classes of potentials. The two implementations agreed on the entire [allowance table](totals.csv). At allowance nine, 611,582,928 excess branches yield 596,113,185 parity conflicts and 15,469,744 distance stops. The latest attempted query is at clock 831. Thus 832 completed quiet reads force at least ten old sites. The finite computation is external to Lean.

At any such t, the preceding write at each of the ten sites must have survived in the moving square until its read. Each site gives a distinct interval (previous departure, next read] containing t. In a translating period of P moves, summing these overlap counts gives a total nonzero return age of at least 10P. The count includes returns crossing a period boundary. In fact no more than the final 832 clocks of each interval need be counted, so the same lower bound holds for the sum of ages truncated to 832. Each read at j can contribute only when j−831 ≤ t ≤ j and t is strictly after its previous departure. Count over many periods and divide by the period count to remove endpoint effects.

Run `python3 -B verify.py` for controls or `python3 -B verify.py --full` for both complete calculations.
