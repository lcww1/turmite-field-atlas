# A conditional first-passage theorem in Lean

[PairedGrowth.lean](PairedGrowth.lean) uses the physical [WordWalker step](https://github.com/lcww1/turmite-lean/blob/30f6df454a2486792c827ac919639b26f2efd7bf/TurmiteLean/Highways/WordWalker.lean). The word is `LRR` followed by an arbitrary suffix. Colour 0 turns left, colours 1 and 2 turn right and writes increment modulo the full word length. The proof composes physical steps and proves a bound on every departure, including the revisit at the corner.

## Hypotheses

Fix integers `n ≥ 10` and `1 ≤ d < n`. Set `s = 2n+1` and `x₀ = n−2d`. Work in the chart in which the head is at `(x₀,n)` facing north. The theorem uses these coordinates literally. Relating rotated and translated empirical examples to this chart is a separate check in [fields.py](../code/fields.py).

`Ready` specifies the board at entry. All ranges include both endpoints.

| Where | Range | Required colour |
|---|---|---|
| Top, y = n | −n−1 ≤ x ≤ x₀ | 0 |
| Next row, y = n−1 | −n ≤ x ≤ x₀−1 | 1 except 2 at x₀−1 |
| Outside column, x = −n−1 | −n ≤ y ≤ n−1 | 0 |
| Inner column, x = −n | −n ≤ y ≤ n−2 | 1 |

## Conclusions

* `crossing` proves that the head lands at `(−n−1,−n−1)` facing south in exactly `4s−4d−2` moves. Every earlier position is inside `[−n−1,n−1] × [−n,n]`. The board is unchanged outside that rectangle. `Rim` records the lines of 1s left behind.
* `first_growth` assumes the prior visited set is contained in that rectangle and includes a cell on `y = −n`. Including the entry, the greatest inclusive span stays at `s` up to the last move and is exactly `s+1` on that move.
* `preparation` adds a blank exterior. `transfer` shows that on the next strip, incrementing the landing `(−n−1,−n−1)` and the former entry `(x₀,n)` once each, leaving its other cells unchanged, gives `Ready` at `n+1` with the same `d`.
* `actual_wait` derives those field changes from exact physical departure counts on the next strip. `return_then_cross` combines these counts, the prepared state and a return to `(x₀+1,n+1)` facing north to prove another crossing. No constraint is placed on writes outside the strip. To infer a new first passage the visited bounds must be checked again.
* `focal_crossing` specializes to `LRRRRLLLL` and `d = 4`. `test_127` proves the conditional 490-move result. `test_147` specializes to `LRRRRLLLLL` and `d = 10`, giving 546 moves.

No theorem asserts that a blank orbit will reach the entry, that the return happens or that it happens by any particular time. The readings and clocks of the experimental runs are empirical inputs outside this proof.

## Check

Use Lean 4.34.1 and Lake from this directory. The first build fetches the pinned TurmiteLean dependency.

```sh
lake build
lake env lean Audit.lean
lake env leanchecker PairedGrowth
```

The [axiom report](axioms.txt) lists only standard Lean axioms. The module built successfully and passed kernel replay. [Return to the note](../README.md).
