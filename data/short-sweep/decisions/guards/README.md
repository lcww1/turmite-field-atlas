# Thirty-seven expanding walks in the length-21 test

16 December 2026 · Follow-up to the frozen selection experiment

Of the 304 selected starts, the original search certified 265 highways. Its 39 outstanding rows comprised 37 finite stops and two stops at the coordinate guard. **This follow-up proves expanding schedules for 37 of those 39, including both guard stops.** The other two have accurate first-arrival formulas on a finite extension. They remain open.

| Panel | Original highway certificates | Expanding schedules checked here | Open | Total |
|---|---:|---:|---:|---:|
| Familiar prefixes | 58 | 4 | 2 | 64 |
| Transfer prefixes | 207 | 33 | 0 | 240 |
| Combined | 265 | 37 | 2 | 304 |

The original forecast and graph scores are unchanged. This is retrospective classification of selected literal starts. The [39 original rows](inputs/starts.csv) retain their finite or guard labels. No counts here estimate prevalence over all length-21 rules.

[Verified schedule summary](output/verified.csv) · [Comparison at 1,500 physical clocks](output/poses.csv) · [New area tests](output/edge-check.log) · [How to replay](#reproduction)

## The four familiar expansions

The word gives the turn on each old colour. The colour advances modulo 21 and the walker takes one step. Each run starts at (0,0) facing north on colour zero. Search frames rotate the coordinates by a fixed number of quarter turns. The rule, timing and comparisons use the original phase. The four rows in this table all use a half turn.

| Blank rule | First block clock | Columns | First duration | Added per block | Discovery rate |
|---|---:|---:|---:|---:|---:|
| [LLRLRRLLLRLLLLLLRLRRR](output/polygons/LLRLRRLLLRLLLLLLRLRRR.json) | 255,329 | 78 | 58,476 | 15,288 | 13/98 |
| [LLRLRRLLLRLLLLRRLRRLR](output/polygons/LLRLRRLLLRLLLLRRLRRLR.json) | 123,833 | 78 | 54,940 | 15,288 | 13/98 |
| [LLRLRRLLLRLLLLRRLLLLR](output/polygons/LLRLRRLLLRLLLLRRLLLLR.json) | 757,331 | 4 | 2,280 | 272 | 2/17 |
| [LLRLRRLLLRLLLLLLRLRLL](output/wide/LLRLRRLLLRLLLLLLRLRLL.json) | 681,529 | 72 | 532,544 | 191,808 | 4/37 |

The two 78-column schedules reproduce the guard stops in the original frame. At move 1,268,826,880 the first ant was at (−31,720, −31,744) facing south. At move 1,268,837,120 the second was at (−31,728, −31,744) facing south. The [later positions](output/projected.csv) at four billion and one trillion moves are calculated from the schedules. They are projections, separate from the observed samples.

Across the 33 transfer cases the limiting discovery rates are 2/15 for 15 words, 3/20 for 11, 1/6 for five, and 12/85 and 3/17 for one each. A discovery means the first physical arrival at a cell, including cells whose colours later wrap to zero.

## What the finite checks establish

These are computer-assisted proofs using exact integer and rational calculations, outside Lean. They extend the published [20-letter method](https://github.com/lcww1/turmite-field-atlas/tree/4cd95bac23cceff39930fbfdaf13c739da95187b/data/short-sweep/advance/growth/twenty). The [polygon code](source/polygon.py) now permits length 21 and reads base-21 digits. The [large motif search](source/large.py) also tries widths 64 and 72. A search hit is only a proposal.

1. In block n, starting with n = 0, concatenate each row's strings in order. Even-indexed strings occur once and odd-indexed strings occur n times. Each repeated string restores its incoming heading. The offsets accumulated between consecutive pieces give a returning list of block displacement vectors. The whole block shifts its starting pose by a fixed nonzero vector and takes F + nJ moves, where F and J are positive.
2. The verifier reconstructs every departure of the proposed walk. A fixed piece has sites of the form b + nr. A repeated piece has b + (n−j)r + js for 0 ≤ j < n. Its two directions are nonparallel. Solving these integer equations by determinants specifies the lattice residues, permitted index ranges and block numbers at a physical site.
3. On each exterior sector a translation toward the finite square preserves these residue tests and the list of applicable base departures. The gate inequalities check both sides of the translation. The order tests compare the block-number differences for all active pairs of forms. Either they change by the same amount or the difference cannot cross zero. The original piece order and equal shifts within each piece preserve all ties. The maximum coordinate magnitude decreases, or a corner tie is removed. The transient is far enough inside the square that the reduction from outside never introduces a transient visit. Thus the ordered read list is the same as at a site already covered by finite descent.
4. Replay the finite prefix from blank and every proposed interior read in order through the last possible intersecting block. Each read must equal the stored colour before increment. Induction on physical time then establishes the schedule. Across the 37 rows the verifier replayed 15,009,919 prefix moves and checked 5,041,949,212 interior reads after entry. The separate [pose check](source/check.py) reproduces all 1,500 recorded positions and headings directly from the schedules, with no fitted alignment. It does not independently recover the recorded area at each clock.
5. At block boundaries the displacement grows linearly in n and time quadratically. Any eventual periodic translation of nonzero drift would instead have a nonzero limiting velocity. For area, the [checker](source/verify_poly.py) sums the union of the scaled triangles spanned by each repeated piece's vectors. It verifies that forms covering every residue class already give the entire leading area, so missing residues in other pieces cannot change it. Fixed pieces and edges contribute at most linear corrections. If H is the union area, the discovery rate tends to 2H/J. The order-n duration of an individual block extends the limit to intermediate clocks.

### Why the 72-column case needed an extra step

The duration differences suggested width 72. The original direction search left an uncovered angle near the southern diagonal because it capped candidate shifts at 2,200 in each coordinate. For this case the [extended search](source/tiled.py) tries (36x, −2,592) for x from −72 to 72 in steps of four. The original sector verifier then accepts 115 sectors at radius 16,000, with 48 forms and final block index 442.

The 32,001 by 32,001 square would exceed a billion entries. The [strip checker](source/tiles.cpp) checks disjoint strips of at most 4,096 columns one at a time. It reuses the exact reconstructed departure list and initial nonzero colours. Within a strip it maintains full chronological order. Dropping other sites is valid because each proposed read and write is at a predetermined location, and only a site's own earlier writes affect its old colour. All strips together check 4,849,023,483 reads. A second pass over the first 78-column case with this method reproduces the ordinary verifier's full record. [Read counts by strip](checks/strips.txt)

## Two regular area sequences with unresolved clocks

These are observations, with no infinite schedule established. Let x be a record column and A(x) the total visited on first reaching it, counting the arriving site. The preliminary scan recorded all four record directions through 150 million moves or the first radius-3,800 stop. The original study's coarse records including the four-billion-move endpoints were already known. I fixed the following formulas before extracting more detailed records beyond the preliminary files. The [local plan](test.md), [timestamp](output/registered.utc) and [hashes](output/extension.sha256) document sequencing. They document local execution order only.

* **LLRLRRLLLRLLLLLLLLLRL.** In the frame rotated clockwise by a quarter turn, y = −x. From x = 400, A(x+1) − A(x) is 2x plus 30, 23, 24 or 23 for x modulo four equal to 0, 1, 2 or 3. The second walker reproduced the first 3,799 columns and all 901 additional positions and areas through column 4,700. At that column A = 22,203,562 and the observed time was 223,521,428.
* **LLRLRRLLLRLLLLRRLLLRR.** In the original frame, y = −85 − x. The area increment from x = 400 is 4x plus a [table of 182 residue offsets](output/laws.csv). All 2,683 original columns matched and all 717 further positions and areas through column 3,400 met the predictions. At that column A = 23,471,144 and the observed time was 238,732,491.

The [first walker](source/edges.cpp) uses a y-major grid, and the [second](source/holdout.cpp) an x-major grid in the search frame. They use different encodings of visited zero-colour cells. For d(x) the time between consecutive column records, a fixed-width q schedule with affine durations on each residue requires d(x) − 2d(x−q) + d(x−2q) = 0 within that regime. No q through 2,100 for the first or 1,450 for the second passed all final 100 tests. This leaves larger widths, later starts and different mechanisms open.

### Can area alone locate the expanding edges?

There is a further retrospective test. The same area-increment slopes and periods on the other advancing sides allow us to invert the formula. Let A(x) denote the predicted area at the first arrival at record distance x on a specified side. At a given observed area S the current record must be the greatest x with A(x) ≤ S, provided those area laws continue and the next record eventually occurs.

For each side the [inverse calculation](source/extrema.py) takes only the initial 400+q columns to recover the offsets for that side, with q = 4 or 182. It uses the area from each later coarse sample to predict its extent. This reproduced [287 of 287 recorded extrema](output/box.csv) at 82 clocks through four billion moves. Of these comparisons, 273 were beyond the detailed range of their respective preliminary scans. The first word had three sustained record directions, the second four. The samples overlap within each walk and their coarse results were already visible. This check does not prove the intermediate first-arrival values.

**A test at the next discovery.** The second word stood at 396,799,930 visited sites after four billion moves. Its fitted west-side formula makes the arrival at column −14,166 occur at exactly 396,799,931 sites. The corresponding transverse position predicts the site (−14,166, −14,131), facing west. If the formulas persist, the next discovery must therefore be this site. The south-side prediction is (−14,166, −14,146) at site count 396,799,946. No arrival time is predicted. The seven [post-cutoff edge predictions](output/next.csv) are conditional and should be tested against a continuation from the unchanged blank start.

## Reproduction

Use Python 3.10 or later with assertions, a C++17 compiler, Bash and shasum. Supply a fresh scratch directory. The first command checks the recorded schedules, all frozen poses and the two short extensions. The second additionally repeats candidate extraction and search, requiring byte-identical accepted schedules.

~~~sh
bash replay.sh /path/to/fresh-check
bash replay.sh /path/to/fresh-search --search
~~~

The [replay script](replay.sh) runs serially and uses the native strips for the wide case. The initial three target lists give each literal word, north heading in the chosen frame and the last column for extraction. The search directions and tested widths were chosen after inspecting the recorded samples. The proof of each schedule depends only on its JSON, the literal rule from blank and the integer checks.


The [clean search](checks/reproduction.log) reproduced the 37 JSON certificates, the square and strip checks and all numerical tables. An initial comparison put the wide case at the end of the pose CSV when its file moved to its own directory. Sorting by word and repeating the pose comparison and subsequent checks resolved that ordering discrepancy. The source record fields and computed values agreed.
