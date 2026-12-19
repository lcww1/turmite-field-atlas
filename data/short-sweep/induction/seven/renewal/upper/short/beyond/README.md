# One or two entrances in every adjacent pair of gaps

Assume the [late radius-seven condition and gap conventions](../). The active count may vary. **A gap reaching offset six must consume a useful write at offset five or six in that very gap.** This strengthens the [offset-four test](../geometry/), which allowed a third-entrance source. A nonzero first visit after the starting entrance comes from a prior gap because the cut is beyond the finite seed.

## Where the paint can come from

Let the gap index be i and the read column i+f. If the preceding departure at that site is in gap j < i, put q = i+f−j. The write lasts i−j = q−f entrances. The intervening path visits column j, so q ≤ 7. For f ≥ 5 the options are as follows.

| Write offset q | Read offset f | Source gap | Entrances |
|---|---|---|---|
| 6 | 5 | i−1 | 1 |
| 7 | 6 | i−1 | 1 |
| 7 | 5 | i−2 | 2 |

Call a gap high if its maximum offset Hᵢ is at least six. Let A and B count just these deep reads of lifetimes one and two per period advancing D columns. The [two-gap peak condition](../../../pressure/) says Hᵢ ≥ 7 or Hᵢ₊₁ ≥ 6. Every adjacent pair therefore contains one of the three reads in the table.

* Each high gap consumes a distinct read counted by A or B.
* Every low gap is followed by a high gap. That high gap cannot use either one-entrance option because the low gap fell short of offset six. Its required read must come from a write at offset seven in the gap **before** the low gap. Each low gap therefore forces a distinct read counted by B.

Adding gives **A + 2B ≥ D**, hence L₁ + 2L₂ ≥ D and L₁ + L₂ ≥ ⌈D/2⌉. These inequalities do not require constant stock or minimum consumption. If no two-entrance writes occur, every gap must be high and use one of the one-entrance options. If no one-entrance writes occur, each high gap needs a gap reaching seven two places earlier. Periodicity then forces the set of high gaps to equal its shift by two, with each reaching seven. Either all gaps reach seven or they alternate with low gaps. Neither pattern is certified attainable.

## The finite search

Translate the last east arrival to (0,0) at clock zero. Test the contrary case Hᵢ ≥ 6 with all nonzero first reads of the gap at offsets at most four. The [earlier five-column test](../../../../columns/) by itself would be insufficient. It prevents any later use of untouched nonzero paint at offsets five and six, even after the gap ends. The present test **allows that later use**.

Each branch stays in x ≥ 0. Keep the first-entry [parity constraints](../../../../../six/) and the radius-seven test. A first query outside 0 ≤ x ≤ 6, |y| ≤ 7 must be zero because the prior path includes (−1,0). A first query elsewhere can use old nonzero paint only if every point since entry stayed within seven of it. A later nonzero read requires the same bound from the preceding departure. On first reading a left turn the initial colour can be either 0 or 2. Until the next visit these choices move identically. At that visit the new colour is 1 or 0 respectively, so an intervening radius violation leaves only the latter.

At any **first** query in column five or six, use this additional rule.

1. Until the path has reached column six and subsequently returned to zero, allow only an initial zero there.
2. After this return, also try both initial nonzero colours if still eligible. Either nonzero choice commits the remainder to x ≥ 1 and permits all further eligible first queries. A zero choice leaves the decision open.
3. Once committed do not require another peak or return.

To see completeness, consider the first nonzero first query in columns five or six. By the contrary hypothesis it is after the next last entrance, which was immediately preceded by a visit to column zero. The required peak occurred before that visit. The walk stays in x ≥ 1 thereafter. Thus its true choices are included, even though the test can also admit prefixes not realised by a last entrance. If no such query occurs the initial restrictions already include the walk. Every leaf ends at a forbidden westward exit, a stale nonzero read or a parity contradiction. Exhausting a time or board guard aborts the calculation.

## Verification

The [line checker](lines.cpp) records the most recent visits to the four lines at distance eight and keeps a forest of parity constraints. The [epoch checker](epochs.cpp) counts outward crossings and uses explicit parity classes. Both are adaptations of the [mask checks](../../../../). The two independent executions agreed on every one of the [16,384 partitions](jobs.csv). In total they each counted 5,142,834,413,627 queries and 436,281,957,598 additional branches. The maximum column was 19 and the latest query clock was 1,062. The [Lean file](https://github.com/lcww1/turmite-lean/blob/c04afa13fc5f8e907878cbaa4b2f49c402aeba80/studies/radius-induction/ShortLife.lean) checks the implications `deep_short`, `after_low` and `weighted_short`. The search is external.

The 14 low-to-high job bits select successive binary decisions. The exceptional three-colour branch does not consume a bit and adds two children beyond the default one. A count before all 14 decisions belongs to the job with remaining bits zero. For job 15357 in the line run and jobs 16381 and 16374 in the epoch run we pooled [sixteen subjobs per job](subjobs.csv) from four extra binary decisions, with indices job + k·16384 for 0 ≤ k < 16 at split depth 18. Summing the counts and taking maximum depth and clock gives the same job as at depth 14. Depth and clock are maxima, including shared prefixes. The sum of exits, stale reads and conflicts must be one more than the number of additional branches.

    python3 -B verify.py
    python3 -B verify.py --program epochs --range 0 256 --jobs 4
    python3 -B verify.py --full --jobs 8

Both programs also passed address and undefined behaviour sanitizer checks on the small control and job 358. The default checks the archived counts, a smaller control with and without partitions, and one job with both programs. Ranges are half-open. Full mode is CPU intensive. The standalone C++17 arguments are radius, workers, split depth, first job, exclusive end, number of columns allowed before commitment and required peak. The published run uses `7 WORKERS 14 FIRST END 5 6`.
