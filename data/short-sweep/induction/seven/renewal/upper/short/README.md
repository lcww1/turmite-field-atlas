# Which LRL writes must be read soon?

Assume a finite seed and a tail on which every nonzero return stays within seven lattice units of its site in maximum norm. Use the resulting translating tail, orient its principal drift east and take sufficiently late last eastward entrances tᵢ into columns i. A gap runs from tᵢ inclusive to tᵢ₊₁ exclusive. For LRLLRL, count colours after reduction modulo three.

A useful write in gap i has its next read in some gap i+ℓ with a nonzero colour. Its lifetime ℓ counts the **last entrances** it crosses. One means the very next gap. Two means the ant skips that gap before using the paint.

Let D be the number of columns advanced in P moves. Let L₁,…,L₇ count useful writes of each lifetime per period, U their sum, and Sᵢ the number of active sites at tᵢ. Active means already nonzero and read again. We know [16 ≤ Sᵢ ≤ 56](../stock/) and [13U ≥ 92D](../../). The following are necessary conditions. **Existence at radius seven remains open.**

| Scope | Conclusion | Evidence |
|---|---|---|
| All stocks | Each consecutive pair of gaps consumes a write lasting **one or two entrances**. In particular L₁ + 2L₂ ≥ D | [Offset-five test](beyond/) |
| All stocks | L₁ ≤ 2U − 9D − 3T, where T counts entrances at stock 16 | [Two-gap block](blocks/) |
| All stocks | 2L₁ + L₂ ≤ 3U − 12D and 3L₁ + 2L₂ + L₃ ≤ 4U − 13D | [Three and four gaps](blocks/) |
| All stocks | L₂ ≤ 24D and 12U + 398D ≤ 11P, giving U ≤ 42D at P = 82D | [Packing and return cost](charges/) |
| Stock always 16 | 2L₁ ≥ D and **13(L₁ + L₂) ≥ 59D** | [Direct searches](counts.csv) and the proof below |
| Stock always 16 and 13U = 92D | **13L₂ ≥ 31D** and 13L₁ ≤ 28D | Exact two-entrance calculation below |

The last line assumes equality in the consumption bound. The exact-two estimate weakens as U rises. No constant-stock hypothesis is known for an arbitrary hypothetical tail.

## Counting a write once

Write Cᵢ for the number of distinct sites first read as nonzero in gap i, Bᵢ for its useful last writes, and Eₙ(i) for the number first read as nonzero over the entire n-gap block beginning at i. Define Xₕ(i) as the number of those Bᵢ writes used in gaps i+1 through i+h. Thus X₁ counts exact ones and X₂ − X₁ counts exact twos. A site first read as zero can later supply a nonzero write.

    Sᵢ₊₁ + Cᵢ = Sᵢ + Bᵢ
    Cᵢ + Eₕ(i+1) = Eₕ₊₁(i) + Xₕ(i)

For the second identity, compare the two halves of the block at each site. If the first half misses the site, its colour is unchanged at the split. If it hits, the extra charge on the right half occurs exactly when a nonzero write from gap i is used there. This also gives Bᵢ − Xₕ(i) ≤ Sᵢ₊₁ − Eₕ(i+1).

## The one- and two-entrance tests

Assume **Sᵢ = 16 at the starting cut**. Then Bᵢ ≥ Cᵢ since the next stock cannot drop below 16. Both independent searches give the following lower bounds. A gap must use at least one old site since two initial zero reads turn twice to the left and exit west.

| Cᵢ | X₁(i) at least | X₂(i) at least |
|---|---:|---:|
| 1 | 1 | 1 |
| 2 | 1 | 2 |
| 3 to 8 | 2 | Cᵢ − 1 |
| 9 or 10 | 2 | 6 |
| 11 | 1 | 6 |

For Cᵢ ≤ 2, [the eleven possible short words](blocks/pairs.csv) put every supply in column i+1 or i+2, so X₂(i) = Bᵢ. The other entries come from [20 matched searches](counts.csv). The bounds can overlap and need not be sharp.

**One entrance.** At two consecutive stock-16 cuts, if X₁(i) = 0 then Cᵢ ≥ 12. Since E₂(i) = Cᵢ + Cᵢ₊₁ − X₁(i) ≤ 16, we have Cᵢ₊₁ ≤ 4 and X₁(i+1) ≥ 1. Counting adjacent pairs cyclically gives 2L₁ ≥ D at constant stock 16. More generally 2L₁ + 2(D−T) ≥ D by counting each larger-stock cut once in each adjacent pair.

**Within two entrances.** Now use constant stock 16. Then Bᵢ = Cᵢ and E₂(i+1) ≥ 12, so at most four supplies remain untouched. In particular X₂(i) ≥ Cᵢ − 4. Define p(c) = 1 for c ≥ 11 and zero otherwise. The key local inequality is

    2X₂(i) + p(Cᵢ₊₁) ≥ Cᵢ + 2 + p(Cᵢ).

For Cᵢ ≥ 11, double the bound Cᵢ − 4. For 2 and 4 through 10 the table suffices. Only 1 and 3 can leave a deficit of one. In these two cases X₁(i) is at least 1 and 2 respectively. The inequality Cᵢ + Cᵢ₊₁ ≥ 12 + X₁(i) forces Cᵢ₊₁ ≥ 11, covering the deficit. Summing cancels p over a period, including a period of length one.

    2(L₁ + L₂) ≥ U + 2D
    13(L₁ + L₂) ≥ 59D

**Exactly two entrances.** Subtract L₁ ≤ 2U − 12D to obtain 2L₂ ≥ 26D − 3U. In particular if 13U = 92D, then 13L₂ ≥ 31D. This conclusion concerns the period as a whole.

## How the finite tests work

1. Translate the entry pose to (0,0) heading east with pre-entry point (−1,0). Keep x ≥ 0. Enumerate initial colours at first contact subject to the [parity equations](../../../../six/) and the radius-seven test. Branches that would exceed Cᵢ = c are stopped. Try each eastward arrival at x = 1 with exactly c charges as the next last entrance. Continue the original search separately to cover later arrivals. Initial colours can contribute only at x ≤ 6 and |y| ≤ 7. Enough untouched possibilities must remain for the initial stock to reach 16.
2. Keep the board, parity constraints and history. Mark all nonzero last writes from the first gap still within range of use. These must be in columns 1 through 7 since the walk just visited column zero. A marked site is counted at its first read, then removed. Discard pending sites as soon as the head leaves their radius-seven square. Continue in x ≥ 1 with at most sixteen initial nonzero first contacts in total.
3. Test Xₕ(i) ≤ a. When the (a+1)st marked site is used, tᵢ₊ₕ₊₁ must already have occurred. The [two-gap peak condition](../../pressure/) requires an earlier visit to x = h+6 followed by a return to x = h before that read. From the read onward x must exceed h. Before the allowance is exhausted, only writes in columns greater than h can be saved for later. Hence both the number used plus all remaining candidates and the larger of the number used and a plus the remaining candidates beyond h must be at least c.
4. At x = 21 every possible charge to the initial stock and every usable marked write must already have been read. A translating continuation reaches this depth. Both programs fail if a proposal reaches it with all required counts, or if a panel or clock guard fires.

[phase.cpp](phase.cpp) uses last line visits, a parity forest and row residues per column. [profile.cpp](profile.cpp) uses outward edge crossings, explicit parity components and numbered pending sites. The arguments are c, minimum useful supply, maximum initial stock, h and a. Each [receipt](counts.csv) gives these five inputs, calls before the proposed entrance, proposals tested, calls afterwards and the two maximum clocks. No guard counts as an exclusion.

## A finite check and reproduction

In the [prepared example](../limits/witness/) the last arrivals within the safe prefix are at clocks 66, 80, 82, 100 and 202. The eight marked reads come at 66, 67, 97, 98, 100, 101, 102 and 115. Their counts at lifetimes one through four are **2, 0, 2, 4**. These cuts are provisional. The example fails the cap at clock 662. An independent Golly RuleLoader and TurmiteCore comparison agreed on the head and tape at each physical step 1 through 663. The script reconstructs the counts from the local replay.

    python3 -B verify.py --jobs 2
    python3 -B verify.py --full --jobs 4

The first command verifies the arithmetic, finite example, receipts and small controls. Full mode reruns the independent C++17 searches, including the subdirectories. Allow substantial CPU time and at least 12 GiB of free memory for the cost calculation. [Lean implications](https://github.com/lcww1/turmite-lean/blob/c04afa13fc5f8e907878cbaa4b2f49c402aeba80/studies/radius-induction/ShortLife.lean) cover the block identity, deadline marker, offset and rate arguments. [Axiom report](https://github.com/lcww1/turmite-lean/blob/c04afa13fc5f8e907878cbaa4b2f49c402aeba80/studies/radius-induction/shortlife-axioms.txt). The finite C++ searches and identification of the periodic counts are external to Lean.
