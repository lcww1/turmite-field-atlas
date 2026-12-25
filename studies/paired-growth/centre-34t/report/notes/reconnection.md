# Why the last cut was followed by a surviving join

Liam Welsh (lcww1) · RLLLLRRRRR · Pre-read clocks

## A circuit can reach the origin while remaining detached

At 33 trillion the centre (44, 0, S) sat on a 28-pose frozen circuit. Its nearest point was at radius 40. The first twelve trips that temporarily attached it to the home orbit all ended detached. The successive minimum radii were **37, 35, 35, 27, 22, 6, 5, 4, 3, 2, 1, 0**. Those trips contained 25 joins and 25 cuts. Progress was uneven. Between the first two attempts there were 2,637,891,522 trip starts of separation. Between the last failed attempt and the successful one there were six.

## Twenty-eight moves on two squares

The final failed attempt starts at **33,351,939,859,876**. Four left turns around the western square read 4,4,4,4. The second write joins the centre and the fourth cuts it. At home the centre circuit now passes through the home cell with the *opposite* heading. The home pose itself remains on a four-cycle.

The next five trips all follow the eastern square. Each trip reads the same digit at every corner, successively 5, 6, 7, 8 and 9. No turn changes until the next read of 0. At **33,351,939,859,900**, the first write on the next trip connects the centre. The ant uses the old turn and still completes the four-move square. Its **following** trip starts at 33,351,939,859,904. It reaches the centre after 260 moves and reads 5. At 33,351,939,860,166 a read of 4 at (43, 1, N) cuts the connection. The ant completes that 532-move trip with the centre detached at radius 43.

## Which switches matter?

Call the four departures A, B, C, D in physical order, with A at home. For each trip compare all 16 combinations of allowing or suppressing each individual digit increment on copies. Only five of these fields are the actual successive prefixes. The rest isolate the effects of the switches.

| Writes in order | Failed trip, length of home circuit | Centre offset | Successful trip, length of home circuit | Centre offset |
|---|---:|---:|---:|---:|
| None | 4 | — | 4 | — |
| A | 48 | — | 576 | 260 |
| AB | 580 | 304 | 580 | 260 |
| ABC | 576 | 304 | 584 | 260 |
| ABCD | 4 | — | 532 | 260 |

On the failed trip **B or C** is required, and applying **both A and D** disconnects the centre even when B and C have been applied. The final cut therefore depends on the first write as well as the last one. On the successful trip **A or D** suffices. A fixes the 260-move offset whatever B, C and D do. A and D together fix the 532-move circuit length, independently of B and C. The intermediate 304-move route is a frozen possibility. No physical arrival occurred on that trip.

The proof uses nine retained poses. Keep the four departures, their four opposite headings, and the centre. Replace each intervening path by a single edge carrying its length. A turn switch exchanges the two outgoing edges at one cell. In the successful layout the opposite heading at home already points to the centre along an uninterrupted 260-move path. The other three switches cannot touch its interior. In the failed layout both home-column opposite headings were on a separate circuit. The first and fourth swaps together isolate a four-cycle again.

The [small example](../examples/squares.py) reconstructs all seven four-move trips and compares 32 direct orbit calculations to the two compressed graphs. [Lean](../lean/Square34.lean) verifies the Boolean conditions, closure and fixed distances for these two weighted graphs. [The mask table](../data/masks34.csv) uses bit 0 for A through bit 3 for D. Zero in its offset column means detached. [Earlier cases](../data/squares34.csv) show which pattern each four-move centre opening had in the ranked records since 25 trillion. Extending the classification to arbitrary four-step trips needs a description of the possible exterior connections. The two layouts alone do not give a universal rule.

## What four observations can identify

On a detached four-cycle with a distinct target, retain the same nine poses. Ignoring distances, the four home edges are fixed. The five remaining poses must permute among themselves since the frozen graph is a permutation. Consider all 120 possible permutations, allowing even layouts the lattice may forbid. These give 79 different tables of membership across the 16 switch subsets. The four observed prefixes alone leave four layouts in the failed case and 24 in the successful one.

To identify the **whole membership table** in this abstract class, the failed case needs just two more tests on copies, C alone and D alone. The successful case needs three, B alone, C alone and D alone. Exhaustive subset search shows these counts are minimal with the observed prefixes supplied. Two layouts still give exactly the successful membership table. Distances and the physical realization require separate information. See [the graph enumeration](../data/layouts34.csv) and [the minimal tests](../examples/layouts.py).
