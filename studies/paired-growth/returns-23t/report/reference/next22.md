# Next tests from the 22-trillion checkpoint

The run stops at **22,000,000,000,000** with pose (6,2,N), 28 moves into the trip that began at **21,999,999,999,972**. This departure is rank zero in the [fresh approach table](nested-ports.csv). The [restart ledger](../input/twenty-two-trillion.bin), [header](../input/twenty-two-trillion.head) and [checksums](../input/SHA256SUMS) retain the physical state.

## Watch side 153

Use the unmodified walk. Keep all 352 gates, the reverse path, the edge and both strips under observation. Only a natural first landing at (−56,76,N) starts the test. Check the increment of (−55,75) from 1 to 2 and all 570 read digits and turns through the first landing on side 154 at (77,−77,S). An altered approach is informative even if the time difference agrees.

## Test the enlarged protection around the centre

Freeze the [six circuits](nested-circuits.csv) as one family for this test. It has 856 poses on 806 sites and 186 possible upper approaches. Neither heading at (43,0) or (43,1) is available to make the first change although both digits are 0. No direct centre-loop approach remains. The relaxed searches in the 22-trillion report identify routes allowed when a component is omitted. They permit either turn at every unprotected cell and are necessary-condition tests only.

The [new lower bounds](nested-bounds.csv) are measured in completed home trips. Across the whole family the previous calculation gives 28, the credit method gives 32, and direct propagation of the two-cell possibilities gives **34**. Only **(42,2,S)** and **(42,6,S)** attain 34 in the last calculation. Each starts at 9, needs two visits and would change on a read of 0 from phase 4 modulo 8. A lower bound does not predict the first site or the waiting time. It can be overtaken very early in an extension.

| Local approach outside the large marker loop | Starting digit | Visits to change | Lower bound | Switch phase |
|---|---:|---:|---:|---:|
| (42,0,S) | 7 | 4 | 40 | 4 |
| (42,1,E) | 5 | 6 | 42 | 4 |
| (42,2,S) | 9 | 2 | 34 | 4 |

Rebuild after the first change. For any temporary route to (48,10,N), measure the write that opens it, the write that cuts it, and whether it lasts to an actual departure. Check (44,0,S) independently for digit 6 from phase 4. Report its offset, including any difference from 172.

## Search for a natural shifted sequence

Log the position of **every** silent trip between contacts. At height two a single silent trip can only follow contact three or six if the seventh contact first enters at x = 2. Look for a reachable example, with particular attention to the parity tests on the interior. Retain the two-gap example after contact four as a comparison. At height three preserve the distinction between consecutive trips and the thirteenth strip contact. A useful formal extension is to certify the three nested window exclusions in Lean. The next controlled experiment would test whether more room below the strip permits a shorter delay, keeping the same strip reads.
