# Distinguishing and matching the infinite paths

The [prior nine-template study](https://github.com/lcww1/turmite-field-atlas/tree/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion/crosscheck/controls) separated at least four paths using a limiting count vector. Six examples shared one vector. The method below checks whether two *forward head paths* eventually agree after independent finite prefixes are discarded and a fixed square-lattice isometry is applied. It makes no comparison of eventual painted images alone. Time reversal and variable speed are outside this equivalence.

The earlier local Lean study of 619 east cases classified paths by absolute position after time shifts. Its source is `TurmiteLean/Highways/AtlasEastCensus.lean` at local revision `e8c246792c7eb037e820dade4771a82dc92e5ae3`. The public [east roster](https://github.com/lcww1/turmite-highway-atlas/blob/7bd5d410a97c5b744ceac8c4ace1e883a9a2044d/data/coverage/evidence/non-highway-roster.csv#L21) records the earlier classification. The present comparisons allow spatial translations, rotations and reflections as well. The thirteen- and fourteen-letter east examples show why approximate clocks alone can be insufficient.

## 1. Preserve the raw chronology

After entering any of these growing rectangles, every fixed site is eventually left behind. If two tails coincide, then after sufficiently long time their local prior departure counts coincide too. The finite discarded parts and any finite initial marks concern only finitely many sites. Later points never meet them. Lattice isometries preserve the local count sequence. They also preserve turns unless they reverse orientation. A reflection would reverse the turn on every new site. These rules all turn left there, and there are infinitely many new sites, so reflections cannot produce a match.

For a template let f be its highest recurring raw read index, either 4 or 6. The area coefficient 1/f is invariant under deleting finitely many positions. The two speeds separate immediately.

Let mᵢ count the departures reading index i in the reference block. Every added straight passage has four reads each of indices 0 through f−1. There are eight such passages per increment of the two-lap index. After n blocks the total at i < f is nmᵢ + 16n(n−1), while it is nm_f at index f and zero above f. The elapsed clock is 16f n² + O(n).

For sites departed exactly j times since the local start, write Nⱼ(t) for their count. It is the number of local index j−1 readings minus the number at j. Counting any prior history alters this difference by at most a fixed constant. Thus the limits of Nⱼ(t)/√t multiplied by √(16f), for j = 2,…,f−1 and j = f+1, have numerators

**(m₁−m₂, …, m_{f−2}−m_{f−1}, m_f).**

At an intermediate time, completed straight passages cancel in these differences. At most one incomplete passage and a bounded total of translated corner moves remain. The limits are therefore valid along the entire trajectory. The [block table](data/blocks.csv) records the numerators. Unequal vectors exclude agreement. Equal vectors require more work.

## 2. Use the times of the last local departures

Mark every read of index f. These are the fifth departures at f = 4 and the seventh at f = 6. Every such departure is in a rigid corner. Once the previous test passes, each block has the same positive number m of markers in both paths. The [marker table](data/markers.csv) gives reference positions, incoming headings, displacements and offsets. The gap to the next marker, including across the block boundary, has the form g + nh in block n. The gain h is either zero or the duration of one added straight passage. This property is checked on every interval of every template.

Any eventual alignment sends marker 0 of block n on the first path to marker j of block n+d on the second. The chosen j and integer d are fixed because consecutive markers must stay consecutive. Marker i on the first side consequently corresponds to (i+j) mod m on the second side in block n+d+floor((i+j)/m).

For each of the m possible j, compare the gap coefficients. A different slope or a different constant gap is impossible. For h > 0, writing g′ for the corresponding second intercept, one must have

**d = (g−g′)/h − floor((i+j)/m).**

A nonintegral value or inconsistent values of d refute that cyclic alignment. Any fixed additional whole-block time offset is already included in d.

### Six examples previously tied

All six have vector (10,10,8). Each has eight fifth-departure markers. The gaps below are from the new comparison entrances. Each gap increases by 16 per block.

| Word | Northern ordinate | Eight reference gap lengths in order |
|---|---:|---|
| `LRLLLLR` | 64 | 517, 511, 509, 517, 521, 515, 529, 521 |
| `LRLLLRRL` | 64 | 517, 517, 523, 509, 521, 521, 519, 529 |
| `LRLLLLRR` | 64 | 493, 513, 507, 505, 513, 509, 503, 517 |
| `LRLLLRRR` | 64 | 493, 513, 507, 513, 513, 509, 503, 509 |
| `LRLLLRRLRLL` | 64 | 503, 517, 525, 521, 523, 521, 513, 533 |
| `LRLLLLLLLLRL` | 128 | 1,025, 1,029, 1,023, 1,029, 1,021, 1,033, 1,027, 1,033 |

There are 15 unordered pairs and eight choices per pair. The [120 comparisons](data/six-comparisons.csv) exclude 118 by a nonintegral offset and two by inconsistent offsets. Thus the six paths are pairwise inequivalent, and the earlier nine templates all give different paths. The sixteen-letter clockwise template adds the distinct vector (10,12,10).

## 3. Check the entire sequence between markers

Matching gaps alone are insufficient. The east cases n = 13 and n = 14 have the same marker gap lengths at y = 128. Their first raw difference in the block is at elapsed move 4,602. One reads zero and the other reads two at (−129,−125) facing north. Their next heads differ. A persistent difference follows from the full word test below.

The interval from a marker inclusive to the next exclusive contains zero or one repeated straight passage. The raw index word is thus P Uⁿ S, where P and S are fixed words and U is the repeated part, possibly empty. Include the extra copy in the fixed portion if the strip occurs in the next block. For the two aligned intervals absorb the first nonnegative block offset into their fixed parts. Their words now have the form P Uᵏ S and Q Vᵏ T for k ≥ 0 with equal lengths of U and V.

Suppose the words coincide for all sufficiently large k. Relabel the sides if needed to have P no longer than Q. Then Q = P E. Comparing successive large k and cancelling the common suffix gives U E = E V. Substitution gives S = E T. These two equations imply equality for **all** k ≥ 0. Conversely the equalities at k = 0 and k = 1 alone give exactly the same cancellation and therefore construct the infinite agreement. This is an exact two-word check, with both outcomes justified for eventual agreement.

Equal raw index words prescribe equal turns throughout every interval because within each speed the read indices use a common turn prefix. Rotate the initial heading into the matching heading and translate the first matching site. From that alignment the identical turns force every later head position. [tails.py](tails.py) also checks the transformed poses at each marker for the first three corresponding blocks.

## Scope of the comparison

This post-hoc group combines eight comparison words with 20 successful clockwise family entries and 55 east family entries. The earlier twelve-letter control is one of the 20. Across the 83 checked templates the [comparison](data/classes.csv) finds 28 clockwise classes and 15 east classes. All 545 [matching pairs](data/aligned.csv) in this set are east cases. Their witnesses use the same marker index, no change of orientation and zero spatial displacement. The time shifts differ. Thirty-three east words share the fourteen-letter representative.

These are equivalence classes of this finite list under the stated relation. No claim of prevalence, completeness over other starts, or priority follows. The [finite-seed construction](INDUCTION.md) gives an independent infinite lower bound that does not depend on the observed frequency of any class.
