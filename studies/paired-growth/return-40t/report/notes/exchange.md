# How a twelve-move trip transfers a long circuit

A second visit to both targets came on a very different route. At clock 39,117,280,675,316, the home circuit contained twelve poses and a separate circuit contained 868 poses including both targets. The physical trip took twelve moves. It read the sequence 3, 6, 8, 0, 4, 0, 0, 3, 0, 8, 6, 4.

The home circuit lengths after each move were 12, 12, 12, 880, 8, 880, 868, 868, 860, 860, 860 and 868. Both targets joined, broke away for one state and rejoined. At the end of that trip home lay on an 868-pose circuit with 857 poses in common with the old long circuit. The other circuit had length twelve. Only one old home pose remained on the short circuit, (1,−1,S).

The next trip physically followed the whole new 868-pose circuit. It read the upper target at offset 338, clock 39,117,280,675,666, and the lower target at offset 525, clock 39,117,280,675,853. At the end the two targets lay in eight-pose circuits.

## Exact length criterion

Number the original short poses P0 to P11 in order starting at home. Qi is the opposite heading at Pi. Each changed turn exchanges two outgoing arcs. Six pairs change here.

- P0 and P4, P7 and P11
- P3 and Q3, P5 and Q5, P6 and Q6, P8 and Q8

Suppose the long circuit meets the four opposite headings in this cyclic order.

| Directed arc | Length | Measured |
|---|---|---:|
| Q8 to Q6 | x | 6 |
| Q6 to Q5 | y | 11 |
| Q5 to Q3 | z | 6 |
| Q3 to Q8 | w | 845 |

Count steps on an arc by excluding its start and including its end. On the new home route, P0 goes to P5, then through the z arc to Q3. From there the route takes P4, P1, P2, P3 and the w arc to Q8. It continues through P9, P10, P11, P8, the x arc to Q6 and P7, which returns to P0. The detached route consists of P6 and the y arc. All untouched portions keep their order.

The new lengths are x + z + w + 11 and y + 1. **The original lengths are preserved exactly when y = 11.** A target transfers if it lies in one of the retained arcs. In the earlier four-move exchange, the detached route contains one old home pose and the corresponding arc. The length condition there is three. These two calculations concern specified switch patterns and cyclic orders. Neither establishes that every short trip behaves this way.

[Lean proof of the conditional criteria](../lean/Exchange40.lean) · [Literal 868-pose example](../examples/exchange40.py) · [Earlier four-move comparison](../examples/swap39.py)

## Scope of the search

The [enumerator](../code/survey40.cpp) checks a single orientation. It requires the opening digit at (0,0) to be 3, the digits at (0,1) and (1,0) to be 0, and the digits at (−1,0) and (−1,1) to be in 5 through 9. The exact-read subset fixes the last two to 6 and 8. Reflection gives the lower half. The test separately requires the four opposite poses to lie on one circuit in the specified order. It follows both resulting circuits to check their predicted lengths. The final count of visits requires both targets on retained arcs, as well as the length 868 and length preservation. [Block counts](../data/survey40.csv) include the first such home clock in each block. These counts concern a family selected after seeing the example.
