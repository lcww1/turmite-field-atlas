# Ten identical squares, two distant returns

Liam Welsh · 24 December 2026 · RLLLLRRRRR

Run `python3 twin.py` in this directory. The only input is twins.bin, two boards in chronological order. Each has 152 rows from y = −76 to 75, with 132 single-byte digits per row from x = −55 to 76. Start at home (0, 0, north). Each read turns left for 1–4 and right otherwise, increments the digit modulo ten, then moves one cell. The clocks below count moves already made before a read. The fields are measured extracts from the long blank-start walk. This small replay checks their consequences without repeating the full walk.

| Case | Home clock | Target | Trip 11 | First target read | Second target read |
|---|---:|---|---:|---:|---:|
| Centre | 19,169,271,985,008 | (44, 0, S) | 348 | 19,169,271,985,220 | 19,169,271,985,628 |
| Marker | 23,613,960,091,848 | (48, 10, N) | 1,300 | 23,613,960,092,172 | 23,613,960,093,424 |

## A shared local cause

Check the three cells of row zero at x = −1, 0, 1. The digits 1, 3, 5 and their reflected copies in row −1 force the next 40 moves, including every read. The walk makes two west squares, six east squares and two west squares. Here are the digits at successive homes, ending just before the first long trip.

```text
135  245  355  366  377  388  399  300  311  421  531
```

The two targets are on distinct circuits in their respective experiments. Both display the following access changes. Offsets are zero based. The projection after the listed write temporarily freezes the new board to ask whether the target now flows to home.

| Offset | Departure | Read | Effect in both examples |
|---:|---|---:|---|
| 29 | (1, 0, E) | 0 | Link opens |
| 31 | (0, −1, W) | 0 | Link is cut |
| 37 | (−1, 0, W) | 4 | Link reopens and lasts to home |

At offset 32, trace the frozen route from (−1, 0, E) to (−1, −1, N). Save the interior, excluding the endpoints. It avoids the two sites in column −1 at rows 0 and −1, and avoids the home pose. Two more squares change digits at the central sites from 1 to 3, preserving the turns there. Trip 11 begins at home, goes to (−1, 0, W), follows the saved interior, then departs (−1, −1, N) and (0, −1, E) before returning home. This predicts all 348 and 1,300 departure poses from the earlier fields.

## Where the paths part

The first different read occurs at offset 42 at (−1, 1, N). Digits 9 and 5 both turn right. At offset 46 at (1, 1, N), the centre example reads 3 and turns left. The marker example reads 9 and turns right. The first different positions occur at offset 47, at (0, 1) and (2, 1). Those are offsets 2, 6 and 7 within trip 11.

The three initial digits guarantee the local trace only. They cannot specify the distant target or the length of trip 11. Three other sampled boards with the same three digits at 6.94, 9.52 and 23.99 trillion moves give trips of 44, 20 and 12 moves respectively. Even the time of the first projected opening can differ. Proofs in the companion report are Six.common, Twin.triple and Twin.launch. Tim McNamara's slow-grower census motivated the investigation of this rule.
