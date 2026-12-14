# What failed during the gap-three burst?

This is a retrospective analysis of one event on the blank walk `LLLRLLRLLLL`, at K = 4 of the 11-letter gap-3 family. The direct replay, formula fitted to the read histories and interventions on edited copies are separate kinds of evidence. This word begins LLL. The LRR paired-growth theorem does not apply here.

[Main results](../report.md) · [Burst check](BURST.md) · [Independent arrivals](burst-arrivals.csv) · [Read audit](../src/burst.py) · [Intervention audit](../src/detour.py)

## What the blank walk did

Let T(s) be the first time the larger side of the visited box reaches s, and A(s) the number of sites visited by T(s). Both include the terminal head. The first 196 of the 197 new side arrivals between ten and 100 billion moves were concentrated in a 1,404,266-move interval.

| Side | T(s) | A(s) |
|---:|---:|---:|
| 272 | 8,047,544,516 | 57,024 |
| 273 | 31,375,401,322 | 58,717 |
| 333 | 31,375,687,056 | 82,235 |
| 406 | 31,376,181,822 | 123,959 |
| 407 | 31,376,191,386 | 124,657 |
| 410 | 31,376,213,166 | 126,593 |
| 411 | 31,376,279,804 | 127,137 |
| 468 | 31,376,805,588 | 162,335 |
| 469 | 32,013,263,866 | 163,667 |

A separate C++ simulator ran from blank to T(469). All 469 first-arrival records agreed with the matched-pair engine, including every pose, area and box. It retained the [occupied field at T(273)](field.txt.gz) and [each read through T(468)](reads.txt.gz). A Python dictionary replay of that field verifies every one of the 1,404,266 departures and all intervening arrivals.

![The burst and the end of its constant four-side second differences.](burst.svg)

Across the 74 sides 333 through 406 the following relations hold for every available triple four sides apart. The first triple is 333, 337, 341 and the last is 398, 402, 406.

```text
T(s+8) − 2T(s+4) + T(s) = 432
A(s+8) − 2A(s+4) + A(s) = 36
```

Every four sides the west and south extrema decrease by two and the east and north extrema increase by two. At odd sides the arrival heading is north and the position shifts by (+2,+2) every four sides. At even sides it is south with shift (−2,−2). There are 66 overlapping checks of each second difference. The immediately preceding triple ending at 340 had a time difference of 384. The next four, ending at 407 through 410, have time difference 440 and area difference 36. The triple ending at 411 has differences 57,370 and −128, and the head and box changes also fail. [Every checked triple](four-side.csv)

## Why the area sequence could never persist

The area second difference alone is incompatible with unlimited continuation. Consider only sides s = 333 + 4j. At j = 0 the area is 82,235. The first four-side increment is 1,978. If the pattern were sustained, then

```text
A(333+4j) = 82,235 + 1,978j + 18j(j−1).
```

But the box has at most (333 + 4j)² cells. The leading coefficients are 18 and 16. At j = 389 the formula requires 3,568,453 visited sites in a square of at most 3,568,321 cells. Retaining the observed box dimensions (270 + 4j) by (333 + 4j) makes the contradiction earlier. At j = 242 the formula asks for 1,610,707 sites in 1,610,638 places. Those bounds do not locate the actual failure. They only exclude the indicated exact continuation.

## An eight-move discrepancy at a single site

Define W(s) as the raw departure colours in the half-open interval [T(s), T(s+1)). Symbols 0 to 9 and A represent the eleven colours. A compact formula generates W(s) by inserting fixed blocks into W(s−4). The formula was found by aligning these observed words. It describes the burst retrospectively. For 65 consecutive intervals starting at s = 339 through 403 it reproduces every symbol. Its nearest failures are at s = 338 and 404. [Word comparisons](read-template.csv)

At side 404, the only mismatches in the 9,464 reads are at offsets 5,526, 5,530 and 5,534 counted from zero. They all occur at (97,33). The projected sequence there is 8,9,10 and the observed sequence is 9,10,0. All six values turn left. The entire route still agrees, as does the following interval at side 405.

At side 406 the first three reads there are 1,2,3 in place of 0,1,2. At offset 5,596, after 31,376,187,418 moves, the head faces south. Reading 3 makes it turn right and travel west. Two circuits of four moves each return the head to (97,33) facing south. It then reads 5 and turns east. It rejoins the projected pose at (98,33), eight moves late. The 3,959 remaining reads agree exactly. The interval lasts 9,564 moves instead of 9,556. [Local coordinates and reads](detour.csv)

![Two loops explain the eight moves before the observed route rejoins at the same pose.](detour.svg)

## What changes on an edited copy

At T(404), retain the actual ant, pose, occupied set and entire colour field. Run three variants. The unedited state reproduces the original trajectory. In the other two, change the indicated sites from 9 to 8 before the next move. All changes are to occupied cells, and no arrival clock is reset.

| Sites changed | Exact projected intervals beginning at 404 | Duration 406→407 | Duration 410→411 |
|---|---|---:|---:|
| None | None | 9,564 | 66,638 |
| (97,33) | 404–407 | 9,556 | 68,606 |
| (97,33), (97,32), (97,31) | 404–411 checked | 9,556 | 9,692 |

The one-site change removes both loops and restores T(407) to the extrapolated clock. It does not sustain the full read sequence. The next mismatch starts at side 408, offset 5,601. The three-site variant reproduces every projected symbol and first arrival up to side 412. These edited starts describe particular seeded walks. They make no claim about what follows from blank after T(404). [All variant results](interventions.csv)

The three changed colours are forced if every projected read through T(412) is required at this starting pose. Trace the proposed route while counting earlier departures at each site. The first departure fixes the initial colour at that site. Any later read must equal it plus the earlier departure count, modulo eleven. The proposed reads are consistent through the eight checked intervals. The required initial field differs from the observed one on exactly the three named sites of the projected support. The test concerns raw reads. A requirement that only the turns agree would be weaker.

## Exact insertion rule and its limit

Offsets below count the number of preceding characters in the **source** W(s−4). Insertions are simultaneous. Write P = `4AA75008600471158226` and PP for two copies of P.

- For odd s, insert PP at offsets 10s − 2,839 and 20s − 3,640.
- For even s, let j = floor((s−400)/4). Add j times the increment in each row of the table to its base offset. Choose the column by the residue of s modulo 4.

| Base at 400 | Base at 402 | Increment | Inserted characters |
|---:|---:|---:|---|
| 1,351 | 1,371 | 40 | PP |
| 3,275 | 3,323 | 48 | `93399339` |
| 3,858 | 3,910 | 56 | `93399339` |
| 4,509 | 4,565 | 64 | `93399339` |
| 5,248 | 5,308 | 72 | `93399339` |
| 5,373 | 5,435 | 76 | `3993` for residue 0, `9339` for residue 2 |
| 5,745 | 5,817 | 96 | P |
| 6,702 | 6,794 | 136 | PP |

The odd intervals gain 80 steps and the even intervals gain 136 compared with four sides earlier. Two of each account for the second difference of 432. For the continuation test, start from the four observed words W(400) through W(403). From then on, feed the generated words back into the formula. No later observed reads are substituted.

There is a second finite obstruction. Even an arbitrary input field at the observed T(404) pose cannot realise this particular projected read sequence indefinitely. In the projected path, the first three departures from (149,−196) require colours 7,8,0. They occur in the projected words for sides 404, 406 and 862. After reads 7 and 8 the next read must be 9. This is a contradiction irrespective of other cells. Here the projected side numbers label generated words. No actual arrival at side 862 is needed. This witness is sufficient and need not be the earliest conflict. [Witness offsets](obstruction.csv)
