# When the middle pair can exchange two circuits

An additional switch can take home away from the place where an exchange will happen. It can also create loops that contain neither of the two middle poses. Both possibilities can be decided from the order of the switch endpoints on the original paths. No traversal of an intermediate board is needed to make that prediction.

## Domain of the result

A pose includes the incoming heading. H is (0,0,N). At a home cut the digit field is reflected about y = −½, and we freeze the turns. In the heading parity reached from H the successor map is a permutation. The two incoming headings at one cell are opposite. A change of turn swaps their two successors.

Let P be the old home circuit of length n. Its last upper pose A leads down across the seam to B. Let a and b be their respective opposites. Require a and b to lie on one other circuit Q of length m. Measure y by following Q from b to a, counting edges.

We use trips that follow the original pose sequence of P and change turns at both A and B. Read 0 or 4 changes the turn on the next visit to that site. The physical reads determine the switch sites. Record them before doing any rearrangement. Require the switch sites to be distinct and the changes to occur in reflected pairs. Every opposite tail must be in P or Q. Call this last property **closure**. The census concentrates on s > 2 switches, including A and B.

Hold A and B back and apply all the other switches to the frozen map. This is an intermediate permutation, generally never observed during the physical walk. Distinct site exchanges act on disjoint tails. Reordering these exchanges in the calculation leaves the final map unchanged. The physical walk itself is never reordered.

The pair is **ready** when exactly two circuits cover the original union, H is with A and a is on the other circuit. On the [protected arc](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/arc-41t/) from b to a no internal site belongs to P. Holding back the two middle switches therefore preserves this entire path. In the ready case the new home length is n + m − 1 − y and the detached length is 1 + y. The two lengths trade places exactly when y = n − 1. This additional comparison is essential.

## Two upper paths and the parity test

Represent a pose by the directed lattice edge on which it enters its site. Reflect a path about the seam and reverse its direction. This takes allowed passages to allowed passages, since both reflection and reversal interchange left and right. An edge fixed by the operation is a vertical seam crossing. A circuit containing a fixed edge is carried to itself in reverse order. Numbering its edges modulo its even length N, the reversing involution acts by j ↦ d − j. Once 2j = d has one solution modulo N it has exactly two. There is one entrance and one exit, since the circuit is closed.

P and Q both cross the seam. P crosses at home and at A → B. On Q the arc from b below to a above contains the upward crossing U, and the complement contains the downward crossing. The union in the upper half therefore starts as two open paths with no other loops. Indexing the upper Q path from U at zero, let u be the position of a. The lower part of the arc is the reversed reflection of its upper part, so y = 2u + 1.

After the other switches, the set of directed edges in the union is unchanged. Its upper part consists of two paths between the same entrances and exits, plus p closed loops. Each open path closes with its own reversed reflection in the lower half. Each upper loop has a distinct lower mate. There are c = 2 + 2p intermediate circuits. The protected path from U to a places a on the circuit from U, never on the circuit from H. A is on one of the two open paths since A still leads to B.

There are k = (s − 2)/2 upper secondary switches. Close the upper exits artificially back to their **original** inputs. One can append an exit terminal to each outgoing edge before making the closure, so a swap of the last outgoing edge is also covered. Initially the artificial closure has two cycles. Every exchange of two successors splits a cycle or joins two cycles, changing the parity of their number. If H still reaches A the artificial closure has p + 2 cycles. Otherwise it has p + 1. Consequently

- H reaches A exactly when k + p is even, equivalently when s and c agree modulo four.
- Preparation succeeds exactly when p = 0 and k is even.
- In particular two intermediate circuits alone do not suffice. Four switches can never prepare a pair under these hypotheses.

This proves the conditional rule. It still leaves p to be predicted.

## Predicting the extra loops from the old order

Give each upper secondary switch i a binary variable dᵢ. It represents the change of label at either of its two tails when walking the **old** paths. Give both inputs label zero. Label a tail by the exclusive-or of the variables for endpoints strictly before it on its own path. After the last tail, keep an exit terminal so that every outgoing edge has an endpoint.

For each pair i with tails v and w impose the equation

    dᵢ = label(v) XOR label(w).

The old successor of v then has label equal to the label of w, and conversely. All other edges preserve labels. These equations are therefore equivalent to labels constant along the rewired open paths and loops. Conversely any such labelling yields exactly these jumps and is recovered by the two prefix scans. The open paths have label zero. Each closed upper loop can independently take either label. The dimension of the solution space is exactly p.

Equivalently form a k by k matrix over the two-element field. Begin with the identity. In row i, toggle column j for each endpoint of j strictly before each endpoint of i on the same old path. Its nullity is p. **Full rank and even k are necessary and sufficient for preparation.** This test uses the old paths and the list of switches. It makes no forecast of when the next qualifying home trip will occur.

## Six switches

There are just two upper pairs. A pair is internal if both endpoints are on P. A link has one endpoint on P and one on Q. The sample column external counts links on both halves.

| Upper pairs | Full rank exactly when |
|---|---|
| Two internal | Their endpoints alternate along P. |
| One internal and one link | The P endpoint of the link lies strictly between the internal endpoints. |
| Two links | The order of the links is the same on both original paths. |

For example, in the mixed case the matrix in internal-first order has rows (0,t) and (t,1) where t is the betweenness bit. In the internal case the rows are (0,t) and (t,0) with t the alternation bit. For two links the diagonal is one and the off-diagonal records reversal of order. These statements are algebraic. The lattice may exclude some orders.

[Five short replays](../examples/README42.md) distinguish loss of the home connection, extra circuits, preparation and actual preservation.

The [two-colour argument](colours.md) shows why the same-order case for two links cannot occur on this lattice and gives a smaller general test.

## What was checked

The [protocol](../input/protocol.md) specifies the two-circuit sample and full-board label method. The [parity refinement](../forecasts/parity42.txt) was recorded after the pilot, before scoring the ten samples. The pilot overlaps the beginning of the first sample. The upper-path method was developed during the run. These are deterministic checks of a conditional result, not independent trials of a random model.

- [Full board](../code/placement42.cpp) uses one variable per secondary exchange on the whole board and a label at a, with A fixed to zero. It imposes cyclic closure. Nullity plus one gives the component count. It predicts which of H, A and a can have different labels. It then traverses every intermediate component and compares these predictions for each eligible trip. It also checks the arc interior for paired trips and both final lengths for ready trips.
- [Upper half](../code/upper42.cpp) enumerates trips separately. It uses the original upper paths and calculates p without tracing the intermediate circuits. It compares the grouped counts, including first clocks in each category, with the full-board results. The two calculations check endpoint digit fields at the respective home cuts. They share the physical checkpoints. The upper comparison is aggregated.
- Both programs stop on exceeding their binary matrix capacity of 1,024 unknowns. There is no truncation or silent exclusion at that limit.
- [Labels42](../lean/Labels42.lean) checks the jump equations and the criterion using two labels. [Order42](../lean/Order42.lean) checks the parity inference under explicit split and join hypotheses, the zero-label criterion and the two small matrix tests. The geometric decomposition, general dimension argument and correspondence of the C++ implementation to the proof are mathematical arguments and computational checks outside these Lean modules.

## What changes with more circuits

The [opening at (41,0)](opening.md) involves 26 original circuits. It fails closure. Its analysis uses a different test that follows all the admissible connections. It is excluded from the two-circuit result.
