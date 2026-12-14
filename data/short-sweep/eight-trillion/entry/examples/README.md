# A near match and a change of route

These four examples were selected after the walks finished. The first uses the original one-billion observation, the other three use the last available failure summaries. They ask how a physical intervention changes a particular future. The [registered comparison](../REGISTRATION.md) uses only unchanged blank-start outcomes.

## One site can be enough

Trial **07-5** uses `LLRLRRLRLRLRLLLRRRRLLLLLRRLRLLRRRLR`. Start at the origin facing north on a blank square lattice. At clock 890,121,977 the last 145 turns agree with the target. The ant is at (−725, 412), facing east. It reads colour 4. The next turn of the target, zero-based phase 194, is L. The fifth rule letter would send it right.

Change just this site's colour from 4 to 0 before the next turn. Leave everything else untouched. The walk now follows the target forever, moving (−2, +2) every 272 moves. With no change, 07-5 remained without a certified exit through ten billion. The later longest failure for that walk was a different attempt.

Trial **41-5** supplies another single-site example after a match of 175 turns. At clock 6,184,869,189 it is at (−1,373, −266), facing east. Changing 4 to 0 again suffices. Translate the incoming strip for 07-5 by (−648, −678) and it matches 41-5 on **every future site of the prescribed route**, including 45 nonzero sites before intervention. The board outside the strip can differ. In both cases the new first read is 0 where the settled target uses 6. Both colours turn left. From the next move on, even the read indices agree with the settled target. Both are selected examples among the longest completed failures for their respective words. Other, shorter attempts may also admit small repairs.

| Trial | Clock before the failure | Matching turns | Sites needed | Result of changing the current site alone |
|---|---:|---:|---:|---|
| 07-5 | 890,121,977 | 145 | 1 | Permanent target |
| 41-5 | 6,184,869,189 | 175 | 1 | Permanent target |
| 10-3 | 3,213,179,586 | 251 | 2 | Fails on the sixth turn |
| 15-3 | 5,566,177,837 | 251 | 7 | Fails on the second turn |

[Every changed site](changes.csv) · [Blank replays](blank-replay.csv) · [Independent strip certificates](certificates.csv)

For **10-3**, change (−947, −697) from 4 to 0 and its western neighbour from 3 to 0. With these two simultaneous changes every turn and read index agrees with the target from the intervention onward.

For **15-3**, making just the first six changes in the table gives two complete periods of apparently correct turns. The first turn of the third period, number 545, fails at (747, −1,238). Including the seventh change there from 2 to 0 at the original intervention clock makes the target permanent. Two matching periods alone would give a false positive.

## The two longest attempts converge on one rival

Trials [10-3](../traces/10-3.csv) and [15-3](../traces/15-3.csv) tie for longest match among the 187 follow-up records. Both ultimately follow **the same rival 272-turn cycle**, with their full traces offset by 18 phases. In the best alignment with the target this order differs in 14 turns, clustered in a 22-turn interval. The longest agreement of the two settled cycles is 250 turns.

Why did both attempts reach 251? They include transient behaviour. For 10-3 the 251 turns start at the first permanently translating position, one move before the incoming heading also translates. The failed turn lies inside the permanent competing pose cycle. For 15-3 the failure occurs 580 moves before the permanent position onset. Each intervention fixes a specific prescribed continuation from a specific pose and board. Equal observed match lengths can leave quite different work to do.

![An overlay of the two observed drawings and a comparison of the 22-turn interval where the two orders differ](two-drawings.png)

The [39 periods](orders.csv) reduce to 15 orders up to rotation and global L/R reflection. Nineteen have the target drawing and twenty the rival drawing. The table gives the first trial identifier in each order group, its phase relation to the corresponding full trace, the closest target alignment by turn mismatches and the longest contiguous agreement at any alignment. [Turn by turn](turns.csv) compares the cycle of 10-3 to the target beginning at phase 198.

Each drawing has 81 [edge classes](edge-classes.csv) per repeat. For an undirected unit edge choose its lesser endpoint (x, y) in lexicographic order. Its horizontal or vertical axis, y − x and x modulo 2 identify its orbit under translation by (2, 2). A repeat of (1, 1) fails in both drawings. To compare them, allow all square lattice isometries taking the rival's axis to the target's diagonal. Try both longitudinal phases and every transverse offset that could align even a single edge. At most 78 edges agree. Two alignments attain this count. The figure shows the one with the rival's x parity shifted by one and y − x shifted by −14, starting both turn lists facing north.

## What the checks establish

[interventions.py](../src/interventions.py) reads the measured colours on future rays and lists the chronological turns required of each site. One change is necessary at every incompatible site. For each of those it chooses the smallest colour satisfying all visits. The program then executes the repaired configuration and proves that incoming colours on every future read translate after a whole period. The finite horizon needed for this test follows from the last nonzero colour and the extent of a period's support.

[intervene.cpp](../src/intervene.cpp) separately replays the full physical prefix from a blank plane for each example, including each single-site variant and the six-change test for 15-3. It checks the matching turns, pose, failed read and complete incoming strip, applies the listed changes without moving the ant, then tests the resulting walk. For a partial repair it checks the first disagreement. For a complete one it checks all translated future rays until both boards are zero beyond their support. The two checks can reach closure at different copies because one tests a conservative bound and the other tests after each period.

In certificates.csv, aligned_from_offset counts the initial moves before every read index agrees with the corresponding reference phase, with 0 meaning the very first move. The columns first_wrong_without_this_change and first_failure are one-based offsets from the intervention clock. Only the original onsets and the frozen scores enter the main analysis. The example code adapts [the earlier 188 and 252 intervention replay](https://github.com/lcww1/turmite-field-atlas/tree/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion/entry/src). The [reproduction steps](../README.md) give the standalone commands.
