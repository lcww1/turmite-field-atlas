# Why the other switches cannot touch the arc

Consider a turn-only square-lattice rule on one of the two reachable heading parities. The initial north-facing pose at the origin fixes that parity. The incoming heading is vertical at an even site (x + y even) and horizontal at an odd site. This is preserved because each move both turns and changes the parity of the position.

On a frozen board the successor map is invertible. Within this parity class a site has two complementary incoming headings. Each determines a right-angle passage, and the two passages together use the four incident edges exactly once. Each undirected edge has only one possible direction in this class. Two disjoint simple pose cycles cannot share an edge.

## Construct the boundary

Let A and B be consecutive poses of the home circuit P and let a, b be their opposite headings on a single other circuit Q. Take A above B. A is horizontal on arrival and moves south to B. By the opposite heading rule, a moves north. The pose b enters the lower site from the south. At the upper site the incoming edges for A and a lie on opposite sides, east and west.

Split Q into the directed arc from b to a of length y, and its complement from a to b. Close the complement by the undirected A–B edge. The result C has even degree at every vertex, including any vertex encountered twice. A simple polygon assumption is unnecessary.

There are two remaining chains. The first follows P from B back to A without the A–B edge. The second follows Q from b to a. Both use only edges off C. At A one ends on the west edge, the other on the east. Their interiors consist solely of right-angle turns.

## Colour the faces

Translate the finite drawing into the positive quadrant. Colour each unit face by the parity of the number of vertical edges of C crossed by a horizontal ray from its centre to the left. Neighbouring faces across a vertical edge differ exactly when the edge belongs to C. Even degree gives the same rule across horizontal edges by summing the vertex equations from the left. [Barrier41](../lean/Barrier41.lean) formalises this induction.

An edge off C has a unique colour shared by its two faces. Two consecutive off-boundary edges making a turn have a face in common, so they have equal colour. At A the north edge belongs to C and the east and west edges have different colours. The two chains therefore have different colours throughout.

At a site visited by both chains internally each uses a horizontal and a vertical edge. If the north edge is off C the two horizontal edges have the same colour. If the north edge belongs to C both chains would have to use the south edge. Either case contradicts the different colours. Also the interior of the b-to-a arc cannot revisit the A or B site, since both possible headings there are already occupied by P and Q.

This proves that the interior of the b-to-a arc cannot visit any site of P. As long as the physical trip follows P, all its secondary switches occur on P. Holding back the middle pair leaves the departure at b unchanged. Consequently no departure of the arc is changed. The outgoing edge at a is immaterial. [Arc41](../lean/Arc41.lean) proves that equality of these successors preserves the complete ordered path.

The arc can thus be measured **before** the trip. For the [length criterion](exchange.md) one still needs the two intermediate circuits, the same combined size, and the home pose on the retained part of the correct circuit. Other switches can move home elsewhere or split off extra circuits. An intact arc alone cannot guarantee a transfer.

## Scope of the checks

The Lean proofs start with the stated edge, reachability and path hypotheses. The construction from the physical rule above is a mathematical argument. The code does not derive every hypothesis from arbitrary turmite runs in Lean. [barrier41.py](../examples/barrier41.py) constructs C on eight measured boards, checks degrees, disjoint edges, turns and opposite colours, and checks the actual order after preparation.

In a separate [second pass](../data/arc41.csv) through two ten-billion-move samples, 48,768,923 multi-switch trips had both opposite headings on one separate circuit. No other switch touched an internal departure of the arc in those cases. Among the 491,899 also meeting the intermediate conditions, the full ordered arc was checked directly and never changed. The program counts failure modes in order, first loss of the middle pair from home, then a join, a split of the opposite headings, or extra components. The sample was selected to check the mechanism, with no claim to estimate its prevalence over the whole walk.
