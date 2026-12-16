# Two counterexamples on the blank LLRR walk

**Both proposed universal bounds fail in the same blank-start gap, at area 7,472,366.** It has more than enough older gain to defeat the smaller target even if every light site in the gap is available. The failure persists across two independent dynamical replays and Lean arithmetic checks. A second gap defeats the stronger target only.

[Explore the radial test](packing.html) · [Scored gaps](output/scores.csv.gz) · [New positive records](output/new.csv) · [Full interval](output/complete.csv.gz) · [Earlier implications](PARENTS.md) · [Return times and history](HISTORY.md) · [Reproduce](REPLAY.md)

![The direct requirement exceeds the supply once and the joint requirement twice.](output/census.png)

## What failed

Start north on a blank grid with the repeating turns LLRR. A discovery is the first arrival at a site. A gap excludes the discovery departure at either end. Write s₃₂ for the number of distinct sites with between 1 and 32 departures during the gap. These are the light sites. The opening area is the number of sites discovered at the first endpoint.

V counts gain that must be assigned to older outward openings after using recent ones first. H of these units must come from heavy sites and L = V − H. The [earlier definitions](https://github.com/lcww1/turmite-lean/blob/23949e62679c38ddfd8125df6734f2d72def29d6/docs/llrr_older_openings.md) fix the matching, pieces and tolerance. The direct inequality asks for 5V² ≤ 11s₃₂. A stronger sufficient condition asks for 35(3L² + 4H²) ≤ 132s₃₂. The two integer demands are the corresponding right-hand site counts rounded up.

| Opening area | First interior move | Closing clock, excluded | V | L | H | Light sites | Direct demand | Joint demand |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 7,472,366 | 157,152,880,612 | 157,373,261,512 | 2,807 | 547 | 2,260 | 2,881,837 | **3,581,477** | **5,655,159** |
| 8,063,730 | 179,162,615,625 | 179,423,882,782 | 2,649 | 635 | 2,014 | 3,620,777 | 3,189,637 | **4,622,774** |

At the first gap 5V² = 39,396,245 and 11s₃₂ = 31,700,207. The shortfall is **699,640 light sites** even for the direct test. Including additional parts of a lap, more boundary rings or different assignments of the same sites cannot close that gap. Even H² by itself exceeds the entire light population at both openings. The [kernel-checked arithmetic](source/Ledger.lean) proves these obstructions for any pool no larger than the reported light population.

Each example concerns a specific finite time. Neither rules out an eventual statement with a sufficiently late threshold. The previous finite census remains correct. The implications proved in Lean remain valid, with their stated hypotheses. [The parent calculations](PARENTS.md) check the effect of losing these hypotheses all the way back to outward overflow.

## How much evidence changed

The [new protocol](plans/new.md) specified the targets and closing clock before this extension. It included the gap already open at 130 billion. The two engines processed 1,397,332 complete gaps, including 10,151 with positive V. The last included gap closed at 179,999,134,930. The following interval was still open at 180 billion.

The earlier positive tables contained 53,099 and 2,336 rows. Their separate recording windows omitted the gap across 120 billion. The [recovered row](output/bridge.csv) has V = 5 and passes both tests. That makes **65,587** positive observations in all, including 55,436 up to the new interval. The case list is conditional on the previous historical extraction. Both new engines ran from blank. One records the colour and a pending direction. The other reconstructs reinforced pairs from physical turns, reverses the board indexing, and checks the parity of return counts. Their ten shared fields match on every new positive gap.

In the earlier spatial refinement, W counts distinct light sites of the candidate excursions together with the opening, previous contact and closing pieces, retaining light and heavy suppliers alike. B counts light neighbours of the heavy component of the origin. The local condition asks if the larger of W and B covers the joint demand.

| Sample | Positive | W alone falls short | Both W and B fall short | All light sites fall short of direct demand |
|---|---:|---:|---:|---:|
| Earlier plus the 120-billion join | 55,436 | 128 | 0 | 0 |
| New through 180 billion | 10,151 | 29 | 2 | 1 |
| Combined | 65,587 | 157 | 2 | 1 |

For the 155 gaps that needed and received ring support, L = 0, H ≤ 10 and B ≥ 4 times the joint demand. There is a simpler geometric certificate for these cases.

### A projection bound for the first ring

Take a collection of distinct columns of the heavy component. Suppose each upper and lower extreme in these columns has a touched exterior neighbour in the same column. That neighbour must be light, since any adjacent heavy site would itself be in the component. The two extremes supply two distinct neighbours per column, and different columns supply disjoint pairs. Rows work by exchanging the axes. [Boundary.projection](source/Boundary.lean) proves this counting argument.

A connected component projects to a contiguous interval on each axis. In the [155 successful fallbacks](output/fallback.csv) the stronger check that every exposed side was touched passed. Twice the larger dimension therefore suffices. Its smallest ratio to the joint demand was 96/39 at opening 4,924,008. This explains how to certify the small fallbacks without computing the full ring. It does not predict which gaps need it.

The touch hypothesis cannot be silently dropped. In the actual blank walk, the 1,645 departures from 134,041,607 through 134,043,251 include 137 at the origin and 33 at (0,1). The neighbour (0,2) is absent. The enclosing discovery gap includes 157 departures there. See the [short physical check](checks/absent.log).

## Scope of the formal checks

[Terminal.lean](source/Terminal.lean) and [Combined.lean](source/Combined.lean) prove how the final partial lap can change the earlier gain. [Boundary.lean](source/Boundary.lean) proves the restart criterion and a ring bound. [Ledger.lean](source/Ledger.lean) proves the numerical consequences of the finite rows. The [generator](source/kernel.py) builds 110 modules covering all 65,587 positive tuples and checks each again in the Lean kernel. [Build and replay hashes](checks/kernel.log).

The physical path, the site counts and the identification of offers are computed externally. This distinction matters for the new counterexamples. The kernel verifies the inequalities on the recorded numbers. The supplied anchors allow the expensive blank prefix and the relatively short failing gap to be checked separately.
