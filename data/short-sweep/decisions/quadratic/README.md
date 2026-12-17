# How long must a travelling ant remember a site?

16 December 2026 · A consequence of the earlier expanding-gap construction and the new finite-memory criterion

A mark can control a turn many periods later, even when the ant is already travelling in an exactly periodic way. For one seven-letter rule there are exponentially many distinct orders with **quadratic memory as a function of the least period**. The same argument works for the eight-letter rule and an entire prefix family. These walks start on suitably painted grids. No claim about their selection from blank follows.

## Statement

Write D for the least nonnegative integer such that eventually every nonzero old read has an earlier departure at the same site in the preceding D moves. This measures the length of the window needed by the last-visit reconstruction rule. It is not a bound on the bits used by arbitrary prediction algorithms.

Take any nonempty cyclic word whose repeated turns begin LLRLRRLLL. Examples include LLRLRRL and LLRLRRLL. For k ≥ 0, p in {0,1} and r in {0,1,2}, set

    P = 296 + 48p + 32r + 128k.

The subfamily constructed below has at least c(r)·16^k distinct cyclic orders with least period P and diagonal drift (−2,2) in the construction frame, where c(0) = 16, c(1) = 40 and c(2) = 80. Every one of these orders satisfies

    (3k + 6) P < 2D < (3k + 17) P.
    3P² − 456P < 256D < 3P² + 1,288P.

Consequently D/P² tends uniformly to **3/256** over these choices. In particular the general quadratic upper bound cannot be replaced by any subquadratic bound, even allowing a rule-dependent constant for this fixed rule. The optimal universal leading constant is a separate question.

## Argument

**1. The existing recipes.** Use the [diagonal construction](https://github.com/lcww1/turmite-lean/tree/c4ed13bae311e7c92715c306a3c8eda235ba4492/studies/short-sweep/seeded), restricted to [family.compose](code/family.py). A row records all departures at one height x+y in chronological order. Before putting a row into the plane add its common horizontal offset, and subtract its gap z from the local columns at most −6. The crossing lists between successive heights agree. Substitution of the upper excursions gives the chronological path. The established strip argument assigns the virtual past on finitely many cells. On any given height and parity of x, sorting departures first by increasing x then by time gives an initial segment of LLRLRRLLL. These are the turns at each sufficiently distant cell, in order.

The prefix of 109+48p moves has four choices. Each of k advances costs 32 moves and adds three to the gap with two choices. At gap 3k, a middle of 40+32r moves has respectively 2, 5 or 10 choices at each specified input and output, and two choices of output. There are 3k returns, each with two choices and costing 32 moves, each removing one gap unit. The cap costs 147. Multiplying gives the stated counts. This is a restricted construction inside the larger family. The local choice lists have different ordered turn lists for their rows, checked in [study.py](code/study.py). A common anchored trace determines the row turn lists. Both traces have the same drift so a rigid rotation preserving that drift must be the identity. The three departures at the minimum height have horizontal coordinates 0, 0, 1 in that order. The next two cuts normalise to (0,1,−2) and (0,−3,−3) because the next copy shifts by −2. Only the original cut has the required list. Hence these choices remain distinct up to cyclic phase. The least heading period divides P. Any proper dividing period of the heading sequence would have to divide the drift by an integer greater than one and so would halve it. Its two repeats would have even total minimum-height visits, impossible with three. Any eventual positional period also gives an eventual heading period after one further step. This proves minimality.

**2. The lag formula.** The same physical site can occur in two translated copies only at the same height and the same parity of x. Given consecutive departures (x₁,i) and (x₂,j) in that sorted class, their time separation at every sufficiently far copy is

    d = ((x₂ − x₁)/2) P + j − i,       0 ≤ i,j < P.

Indeed a departure two columns farther right needs one more period to arrive at the same physical site. Equal columns are sorted by time. The finite paint and any finite prelude disappear far enough along each class. A zero-based rank a therefore reads a modulo the palette size. D is the maximum d for adjacent pairs whose later rank is nonzero modulo that size. The maximum is attained arbitrarily far down the highway. Taking every pair, including those excluded by this residue test, gives an upper bound.

**3. A return that really needs the mark.** Look at the first row of the middle. Its 18 possible prototypes are in [bridges.csv](results/bridges.csv). Each has four departures from the left-hand cluster of each horizontal parity at local coordinates ≤ −7. All other coordinates are nonnegative and include +1. At z = 3k the parity assignment may swap. The local lane containing +1 still has exactly four departures from that cluster. Its first departure at +1 has rank four and its immediate predecessor has coordinate at most −7−3k. The common row offset cancels. The given prefix forces word length at least seven, as direct comparison at lengths one through six shows. Thus the later read has colour four and turns right. Assuming a blank would turn left. Substituting x₂−x₁ ≥ 8+3k and j−i > −P in the formula proves the strict lower bound.

**4. The upper bound.** Across the [row prototypes](results/widths.csv) the largest unshifted horizontal diameter is 15. Every gap lies between zero and 3k, so x₂−x₁ ≤ 15+3k. Apply j−i < P. Substituting 296 ≤ P−128k ≤ 408 gives the second pair of inequalities and the limit.

## What was checked

This is a mathematical argument with finite computer checks. The [Lean lemmas](code/Squeeze.lean) check the parity, separation, span, lag inequalities and the quadratic conversion. [Templates.lean](code/Templates.lean) checks the 96 distinct row IDs and 18 first-middle IDs by kernel reduction. Extraction of the templates, the identification with the earlier family and the assembly of these facts into this particular infinite-family result are external to those Lean files. The companion memory study formalises the general criterion, including Keys.key_iff, Keys.exact_lag and Keys.threshold_correct. For this drift its general upper bound is floor((P+4)/8)·(P−4).

[Records](results/records.csv) cover every index for k = 0 and 1, and six chosen ranks in each progression at k = 2, 3, 4, 5, 8, 16, 32 and 64. Three extra checks use the eight-letter palette. Column D is the full maximum, while witness_lag is the specific rank-four pair used in the proof. The positions in that file use the south-facing proof frame. The [sample seeds](samples) and [Golly endpoints](results/golly.csv) use the fixed half-turn to the north-facing convention. For k = 16, p = r = index = 0, the period is 2,344, D = 64,512 and the witnessed lag is 64,464. At physical departure 1,374 the cell (−1,−39) changes from colour three to four. At 65,838 the ant reads four there. Golly 5.0 and a literal sparse simulation agree in head and entire nonzero field immediately before and after both events on all six seeds. Golly endpoints do not measure the intervening history. Literal replay checks absence of intervening departures.

## Reproduction

In a scratch copy, run Python 3.11+ with assertions enabled. The two Lean files require Lean 4.34.1 and Std. Run the following from this directory.

~~~sh
cd code
python3 -B study.py
python3 -B templates.py
export LEAN_PATH="$PWD"
lean -j1 -o Squeeze.olean Squeeze.lean
lean -j1 -o Templates.olean Templates.lean
leanchecker --verbose Squeeze Templates
cd ..
~~~

For the separate Golly check use a disposable bridge with the pinned 5.0 runner and an unused output directory. Run `python3 -B code/endpoints.py BRIDGE TEMP` and compare stdout with the supplied CSV.
