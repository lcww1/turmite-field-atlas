# Nonzero reads forced by fresh half-planes

For each rule below, **every finite seed has arbitrarily late nonzero reads at distinct sites, outside every fixed finite set, with age at least A**. Age at a departure is the number of moves since the immediately previous departure from that same site. Only nonzero colours before the update count. The theorem gives a lower bound on the limsup. It leaves unbounded ages and recurrence to any fixed site open.

| Rule | Tested D | A | Slice width W | Exit states including reset |
|---|---:|---:|---:|---:|
| LRL | 44 | 48 | 8 | 6,811,211 |
| LRR | 40 | 44 | 11 | 5,327,725 |
| LRLL | 40 | 44 | 7 | 10,090,610 |
| LRRR | 36 | 40 | 8 | 9,509,133 |
| LLLRR | 32 | 36 | 6 | 5,586,929 |
| LLRRL | 32 | 36 | 6 | 4,680,277 |
| LLRRR | 32 | 36 | 7 | 8,437,030 |
| LRRLL | 32 | 36 | 9 | 3,862,493 |
| LRRRL | 32 | 36 | 8 | 6,154,730 |
| LLR (control) | 12 | 16 | 3 | 38 |
| LLLR (control) | 28 | 32 | 6 | 48,942 |

The ant turns by the old colour, increments that colour modulo the word length, then moves one unit. Every conclusion about forced reads also holds for every exact positive power of a listed word. Reducing colours modulo the root length commutes with this update, leaves the trajectory intact and sends every multiple of the root length to zero. A nonzero root read therefore lifts to a nonzero read of identical age. A return to a site takes a multiple of four moves because the horizontal and vertical counts are equal and both even. Thus age greater than D means age at least D+4.

## Quantitative statement

Rotate the entire board by any multiple of 90 degrees and choose the resulting x coordinate. Suppose the half-plane x≥j is initially blank and the head starts at x<j. **Before first reaching x=j+W**, the ant must make a nonzero read of age greater than D at a site with j≤x<j+W, if that level is reached. Both the read and the previous departure occur from the first arrival at x=j onwards. The intermediate path may leave the half-plane.

If the initial head and ink have x≤B and the walk reaches R≥B+1, take j=B+1+kW for k≥0. This gives at least

    floor((R−B−1)/W)

distinct such sites. Even the time intervals from previous departure to read are pairwise disjoint, since successive first arrivals separate them. The [mixed-word no-trap theorem](https://github.com/lcww1/turmite-lean/blob/2f9e597075ba7234190c3e9b0aa0c8505f4b1632/studies/short-powers/Memory/NoTrap.lean) ensures escape from every finite set. Consequently one of the four coordinate directions is unbounded above, giving the infinite statement. Equivalently, a putative eventual bound of D on nonzero read ages fails even outside any prescribed finite region.

## Finite computation and proof of coverage

Translate j to zero. An excursion starts at (0,0) heading east, with the y origin translated separately on each entry. It ends at the first position (−1,y) heading west. The first entry sees a blank half-plane. We describe all subsequent entries that could matter **up to the first nonzero read of age greater than D in the half-plane**. Exterior reads are unrestricted.

1. At an exit keep a list of nonzero writes with their positions relative to the exit height and a lower bound on their ages. An entry is handled the same way relative to the entry height. Missing cells are simulated as zero. An actual nonzero cell omitted from the list must already be too old to read safely on any future visit. The list contains *all* retained writes across all components of earlier excursions. Connectivity and the number of earlier entries are unrestricted.
2. The gap from an exit to a subsequent entry consists of g moves, starting vertically and ending horizontally. Exactly g/2 moves are horizontal with net displacement +1. Thus g/2 is odd, and so is the signed change b of height, with |b|≤g/2. For each possible b charge only **2|b|** moves to all retained ages. This is a lower bound. We need no assumption that the exterior realises that duration. When 2|b|≥D every retained write has age greater than D at the entry because every exit age is positive. This produces the reset state. Otherwise both signs of every odd |b|<D/2 are tested.
3. At each exit and entry, let u,v be a site's horizontal and vertical offsets from the current head position. At both clocks the next step is vertical. A future visit requires at least max(2|u|, 2|v|−1) moves by alternation. Delete the write if this plus its age lower bound is **strictly greater** than D. A deleted nonzero site cannot be overwritten without first reading its old value. Until the first forbidden read this makes its deletion permanent and harmless. Empty lists at entry are represented by the single blank entry, independent of height.
4. Within an excursion keep every current nonzero write until overwritten, including writes whose lower-bound age passes D. Before each departure record the depth, then stop the branch if the read is nonzero and its lower-bound age exceeds D. Otherwise update normally, dropping a zero write and timestamping any new nonzero write at that departure. Move one unit and either continue or construct the exit list. An entry starts at clock zero. After t moves a departure at clock s has age t−s, with negative s encoding the retained lower bounds.

For any actual path, follow the branch with its actual height changes. Inductively every retained colour is exact, and every retained age is at most its actual value. Compression only reduces ages. If the actual path has yet to read an old nonzero, the next queried site agrees with the simulation by the deletion argument. A simulated stop implies a real violation at that position or earlier. If the actual violation comes earlier, the arrival position still agrees up to that read. This proves coverage without claiming that all simulated histories are physically realisable.

The set of exit lists is finite since surviving coordinates and ages are bounded. Search from the blank state until no new list appears. Every simulated excursion in each completed search either returned or stopped at an old read. The largest depth recorded **including stopping positions** is W−1. Hence reaching depth W requires a previous violation. The implementation rejects the entire run on exhausting a guard. A timeout, an incomplete search or a long simulated segment without a return provides no such conclusion.

## Reproduction and limits

The nine research cases total 60,460,138 states, 526,043,662 simulated returns and 23,780,130 simulated stops in each program. These are counts in the compressed search. Both programs use equality of complete keys after hashing. This is a computer-assisted proof with an independent implementation check. The finite search has no Lean kernel proof.

* [clocks.cpp](clocks.cpp) uses breadth-first search, an ordered list of nonzero writes and vector rotations. Its [receipt](clocks.csv) stores seven fields per row, in order, word, D, states, simulated returns, stops, maximum depth and latest queried departure clock relative to entry.
* [ledger.cpp](ledger.cpp) uses depth-first search, an age-indexed key, a board with generation counters and a direction table. Its [receipt](ledger.csv) reproduces all seven fields. Its excursion guard is 1,024 moves, compared with 4,096 in the other implementation. Both allow at most 16 million states per listed case.
* [verify.py](verify.py) compares archived receipts and checks both control translations. With Python 3 and a 64-bit C++17 compiler, the second command also recomputes both control cases and tests guard failure at the next threshold. The last command rebuilds both complete searches sequentially.

```sh
python3 -B verify.py
python3 -B verify.py --controls
python3 -B verify.py --full
```

**Sharp controls.** For LLR and LLLR the forced limsup bounds are attained on the blank start. From move 1,000, heading east initially, the respective blocks of 18 and 52 moves translate by (−1,1) and (−2,2). For every block departure site z and k≥0, the checker compares the starting label at z+kΔ with the ending label at z+(k+1)Δ, where Δ is the displacement. Labels store the colour and, when nonzero, the age. The ray comparison terminates once both x coordinates lie permanently beyond the finite support. Equality of heading and all labels on these forward rays repeats the entire block of reads and ages by induction. Its maximum nonzero age is exactly 16 or 32. No claim of sharpness is made for the nine research cases.
