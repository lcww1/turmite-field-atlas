# How many returns are possible while a write survives?

Let gap i run from the final eastward arrival in column i to just before the final eastward arrival in column i+1. Count by Nᵢ the westward returns from i+1 into i during the gap. A site *survives* if its paint at the first arrival is nonzero, it will be queried again, and it is untouched during the gap. A write to the same site in the gap ends that survival, even if the colour matches.

Under the eventual radius-seven cap, every sufficiently late gap obeys the bounds below. If at least one site survives, write r for the number of rows from the lowest to highest surviving site inclusive. The pairwise diameter bound gives 1 ≤ r ≤ 8.

| r | 8 | 7 | 6 | 5 | 4 | 3 | 2 | 1 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Maximum available rows | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
| Upper bound on Nᵢ | 24 | 30 | 38 | 45 | 54 | 63 | 74 | 84 |

Thus **85 returns force complete turnover**. Every active site at the beginning is consumed, and every active site at the end must have been written during the gap. In particular at least fifteen useful writes must be supplied under the [earlier restrictions](../../). The bound Nᵢ ≤ 24 also holds in an [eight-row strip](README.md) without any radius or survival hypothesis.

## Proof

The whole gap stays within vertical distance seven of each surviving site. The previous departure at such a site precedes the gap, and the read following it is nonzero and occurs after the gap. The intersection of those permitted row intervals has h = 16−r rows. For a walk already in an eight-row strip, simply use h = 8.

Visits in column i come in pairs of departures linked by one vertical step. The first pair has incoming direction east. Ignore that pair. All remaining pairs in this column during the gap have incoming direction west and leave east, because the head never goes below column i. There is exactly one such pair per westward return.

Each pair uses LL for a downward step and RR for an upward one. At every site the incoming axis is fixed by parity. Thus each vertical edge in the column can be used only in one direction and its pair has a fixed letter. Moving up the column the edge letters alternate.

At a site let L and R count the occurrences of each letter in these pairs. They form a consecutive segment of the periodic LRL word because only an initial pair in this column was removed. Giving L weight 1 and R weight −2, the partial sums over a full word are 0, 1, −1, 0. Thus |L−2R| ≤ 2 on the segment. At each site the two incident vertical edges count these L and R turns respectively, taking the edges outside the available rows to have multiplicity zero.

Start at the bottom with bound zero on the exterior edge. If the previous bound is a, give the next edge bound 2a+2 for letter L and ⌊(a+2)/2⌋ for letter R. Apply the same rule from the top. For each of the h−1 internal edges take the smaller bound. Sum them and take the larger sum over the two alternating letter patterns to obtain the table. For h = 8 the sequences of smaller bounds are (1,4,3,8,3,4,1) and (2,2,6,4,6,2,2), both summing to 24.

Run `python3 -B pairs.py` to reproduce the bounds. An integer maximisation using only consecutive discrepancies and zero exterior edges gives the same eight maxima. The program prints h, the propagated bound and the integer maximum. Neither calculation asserts attainability by a physical walk.
