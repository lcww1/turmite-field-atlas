# LRRLRLLR enters a highway after 3.624 trillion moves

**15 December 2026.** [One full period](cycle.csv) · [Onset comparisons](onsets.csv) · [Counts at 4T and 8T](area.csv) · [Reproduce](Reproduce.md)

The eight-letter rule `LRRLRLLR` has a translating tail of least positional period **1,580**, advancing **eight east and eight south** per period. The event was detected at 3,623,952,824,064. Position starts repeating 3,556,602 moves earlier. Heading and numerical reads join the translation one move after position.

| Observable | First permanent match | Head at that clock | Incoming | Old colour |
|---|---:|---|---|---:|
| Position | 3,623,949,267,462 | (1,705, −13,735) | South | 3 |
| Position and heading | 3,623,949,267,463 | (1,706, −13,735) | East | 1 |
| Position, heading and read/write event | 3,623,949,267,463 | (1,706, −13,735) | East | 1 |

The direct check started at the archived **3,600,000,000,000-step** checkpoint. It matched the stored detection checkpoint in all 1,560,698,534 cells, including the distinction between a never-departed site and one that had returned to colour zero. It also matched clock, head, heading, measured bounds and prior samples. The reduced certificate below proves the highway from a local projection. Attribution to the blank-start experiment relies on the provenance of the earlier checkpoint. This audit did not restart the entire experiment at time zero.

## What the previous survey had recorded

The [pinned Highway Atlas register](https://github.com/lcww1/turmite-highway-atlas/blob/13592433df3f1826b88122579bf0bfdd78a60628/data/coverage/rules.csv) classified this word as finite. Its three archived volunteer maps all give zero for number 150. The register includes Tim McNamara's budget stops at 100 million, one billion, ten billion and 100 billion moves. The only other period-1,580 record in that register is [LLLLRRRRRLLLL](https://github.com/lcww1/turmite-highway-atlas/blob/13592433df3f1826b88122579bf0bfdd78a60628/rules/13/LLLLRRRRRLLLL.md), volunteer 7695, with drift (−6,+6). The different absolute components distinguish these walks. This is a [comparison against specified sources](prior.json), without a claim of priority.

## Dynamics and anchors

Let t count completed moves. East and north are positive. Heading codes 0,1,2,3 are N,E,S,W. Read the old label, take the indicated quarter turn, increment the label modulo eight at the departure site and advance one unit. A visited count includes the current head even if it has never departed from that cell. The motion takes place on an unbounded lattice. The finite replay tests every accessed coordinate against its allocated rectangle.

The [starting catalogue entry](LRRLRLLR-18.txt) and [detection entry](LRRLRLLR-19.txt) bind the original checkpoints by SHA-256. [The independent reader and replay](replay.cpp) checks Zstandard frames, CRCs, raw labels, aggregate counts and bounds. A raw code is zero before any departure, then cycles through 1 to 8. Its label is the code modulo eight. [Replay results](replay.log)

At detection the plane has 623,826,624 sites of prior departure. The head (19,720, −31,748) faces south at a virgin site. This raises the inclusive count to **623,826,625**. The recorded old codes for the final 3,556,603 moves can be traced backwards, undoing one move in the current direction and then undoing its turn. This gives the exact last mismatches at lag 1,580. The last failure for position is at t = 3,623,949,267,461. Its partner is (1,713, −13,744), whereas the proposed translation gives (1,713, −13,742). At the following clock the positions match but the first walk faces south reading 3 and the second north reading 1. Both depart east and hence the next poses agree. [Two periods around entry](approach-periods.csv)

## A small certificate for all future moves

[entrance.json](entrance.json) gives the head and a projection at 3,623,949,267,461, two moves before the first full event F. It retains the 132 prior departure sites needed for the subsequent walk. Ten of them have raw code 8 and thus colour zero. The listed count of 623,385,418 prior departure sites includes those elsewhere on the actual grid. A fresh run with just the supplied cells and all others blank has the same ensuing head trajectory. It does not inherit the unlisted past visited area.

The reduction uses the replay's old-label codes to recover every first departure from that clock to detection. There are 441,338 distinct such sites. Of these, 441,206 previously had raw code zero. Subtracting those from 623,826,624 gives the count above. All forward translates of the entrance period inside the original box are checked. For any site absent from the intervening moves, its initial code equals its code at detection. Only a corner of the detection plane is needed. Every subsequent trajectory site has x at least 19,720 − 1,580 and y at most −31,748 + 1,580, since a period has length 1,580 and the drift moves right and down. Beyond the stored bounds there is no previous departure. This covers the entire infinite region needed in the comparison. [Reduced check](check_package.py)

For a period P = 1,580 write D = (8,−8), B for the numerical label plane at F and M for the one-period departure multiplicities. The head returns to its initial heading one D ahead. For every site z of the first period and every forward translate of z, we check

**B(z) = B(z + D) + M(z + D) modulo eight.**

The right side is the next period's initial label one D ahead. Equality therefore propagates the same departures and writes through the next period. The forward region maps into itself under D. Repeating the comparison proves the whole infinite tail. Sites with the same x+y and the same x modulo eight form a class under D. We verify every site from the rearmost generating position in each class to the last potentially nonzero one, including all holes. Beyond those limits both sides vanish. [326 entrance comparisons](entrance-rays.csv) · [337 comparisons at detection](forward-rays.csv)

There are 196 classes. Sorting by chronological time after shifting to a common distant site verifies all numerical reads again. The largest class has 29 visits. Each period has 788 right and 792 left turns, or winding −1 in the displayed convention. Its infinite drawing has 351 undirected edge classes modulo D. The [edge table](edges.csv) uses the western or southern endpoint. The drawing has finite transverse width, so a translation symmetry must be parallel to D. Its primitive shift divides eight along each axis. The shifts one, two and four each fail.

## Least period and earliest clocks

A positional translation makes the sequence of outgoing unit steps periodic. The verified cyclic list occurs in its own double only at its two endpoints. Thus no proper cyclic shift works. Any eventual translational period would give such a shift on the proved tail, so it must be a multiple of 1,580 with the corresponding multiple drift. [Individual failed divisor tests at detection](least-period.csv)

The two comparisons immediately before F prove that position starts at F−1, and pose and event at F. A larger compatible period could not start earlier. Its repeated application would move both sides of the failed lag-1,580 comparison into the matched tail, contradicting that failure.

## Exact counts including the current head

Let n complete periods and j intervening steps follow F, with 0 ≤ j < 1,580. Let C(j) count the ones in `first_on_stable_period` in [cycle.csv](cycle.csv), including row j and starting at row 0. Then

**A(F + 1,580n + j) = 623,385,418 + 196n + C(j).**

In a class write x = 8q + r with 0 ≤ r < 8. At phase j of copy n the visited coordinate index is qⱼ + n. For sufficiently large n every phase except the earliest one at maximal q has already appeared, either earlier in the same period or in an earlier copy. The earliest maximal one is new. This proves exactly one new site per class per period. The largest span of generator and prior indices yields three periods as a sufficient threshold. The verifier checks every phase directly before that threshold, and the same novelty flags already hold. [Phase calculation](phase-counts.csv)

| Clock | n | j | C(j) | Distinct sites | Head | Heading and read |
|---:|---:|---:|---:|---:|---|---|
| 3,623,952,824,064 | 2,251 | 21 | 11 | 623,826,625 | (19,720, −31,748) | S, 0 |
| 4,000,000,000,000 | 238,006,792 | 1,177 | 175 | **47,272,716,825** | (1,904,056,062, −1,904,068,082) | N, 1 |
| 8,000,000,000,000 | 2,769,652,362 | 577 | 79 | **543,475,248,449** | (22,157,220,616, −22,157,232,638) | N, 2 |

A second count starts at detection. For horizon H and phase i of the detection cycle, the coordinates in that class extend inclusively from qᵢ to qᵢ + floor((H − detection − i)/P) when the latter is at least qᵢ. Merge those intervals, then subtract the sites that had already departed by detection. Both horizons overlap 127 such sites. The current head is included at every clock and is already visited at 4T and 8T. The two independent counts agree. [4T union](area-4T.csv) · [8T union](area-8T.csv)

The two late states are mathematical continuations. Their enormous coordinates and areas were not stored in the finite campaign grid. Native Golly 5.0 matched [ten projected states](golly.csv), including every nonzero cell, absolute physical clock and head pose at onset and subsequent returns. The Golly comparisons test the local dynamical interpretation. They do not measure cumulative visited history.

