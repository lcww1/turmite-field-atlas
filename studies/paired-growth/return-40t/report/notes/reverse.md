# Past the first unmatched crossing

The [39-trillion investigation](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/traffic-39t/) began with 103 edited count fields at 34 trillion moves. A comparison with the measured prefix excluded every one. A different test asks whether each edited field's own uniquely determined past consumes more turns of any kind than that field allows. This test contradicted 91 edits and lost alignment on twelve. We continued those twelve separately.

## Restore the full field

Whilst undoing the walk, follow the alternative exterior until it reaches the same boundary pose as the reference. A matched pose permits the same inverse interior segment because its counts and its entering pose agree. The alternative clock may lead or lag. The argument starts from identical inner counts at the 34-trillion home. The [boundary code](../code/rescue40.cpp) records the exterior at the entrance to the interior immediately before undoing the first problematic excursion. The saved pose and the earlier matched interior segments still agree there.

[The recovery code](../code/rescue40.py) decodes the radius-18 excursion blocks and independently recovers the interior counts at the reference clock by reversing literal moves from the next archived home. It joins those counts to the edited exterior. The position and heading must agree exactly. The total count must match the shifted clock. Undoing the resulting full field reproduces the previous failed boundary comparison, and continues to the preceding home with no further matching assumption.

| Edits | Reference clock | First different reverse pose | Reverse moves to the edited home |
|---|---:|---|---:|
| 65–69, 74, 76, 79 | 33,234,579,148,228 | Step 1 at (−10,−19), west instead of east | 284 |
| 70, 72, 78, 80 | 33,615,939,207,516 | Step 6 at (−7,−21), north instead of south | 404 |

[Recovery table](../data/recovery40.csv) · [Previous stopping records](../reference/shell18.csv)

## Independent continuation

At home the recovered counts are symmetric across y = −½. The [reduced reverse walk](../code/halfback40.cpp) decrements the upper count before turning. This reads the last colour used on the reflected lower path in reverse. It checks that no site is visited after a change of turn within that half trip. All visits to a repeated site therefore use the same turn in either ordering. The second half retraces the reflection and the count decrement applies equally to both copies. Every doubled trip must return through the axis with the required heading and phase. At the first home at or beyond ten million reverse moves per edit, the literal inverse agrees on the full count field, position and heading. The full directed-turn checker also agrees through that clock.

The [long check](../code/beyond40.py) stops each block on the first home at or beyond ten billion inverse moves. Two edits share a block only when they agree in the exact initial count of every upper cell that the block uses. By induction they then take exactly the same steps, including all repeat visits. Untouched cells retain their individual counts. Each result gets an independent test of the implied directional budgets at home. Removing a real closed trip subtracts its directional transition counts, all nonnegative. A negative remaining budget cannot become nonnegative by undoing further trips. A failure triggers a literal directed replay of that block.

A passing block supplies a finite necessary check. It cannot demonstrate that the edit is reachable from the blank start. The measured prefix still excludes every edit.

[Eight-case continuation](../data/beyond33234579148228.csv) · [Four-case continuation](../data/beyond33615939207516.csv)

All twelve edited histories passed 20 blocks each. Depending on the home cut, this adds between 200,000,000,220 and 200,000,000,548 reverse moves per candidate. [An independent checker](../code/countercheck40.py) replays the path from each recovered home forward to the boundary, compares the entire count field there, verifies the counts transferred between shared cases and recomputes all 240 sets of directional edge and transition budgets in Python. The default test uses saved block endpoints. The optional deep test also regenerates the reverse walks between them.
