# How long can a highway need a past read?

16 December 2026 · Cyclic turmites on the square lattice

A walker that settles into a highway eventually needs only a bounded lookback to recover its old colours. Conversely, for any mixed word on a finite initial colouring, a fixed lookback that suffices from some time onward forces a highway. When there is no highway, even perfect knowledge of any fixed finite region leaves arbitrarily old reads elsewhere.

These statements are [proved in Lean](TurmiteLean/Highways/Memory/Criterion.lean) for the TurmiteLean physical step. The [exact calculator](TurmiteLean/Highways/Memory/Compute.lean) uses just the positions in a certified period, the drift and the number of colours. This question differs from the wait until the next newly visited site.

[Proof audit](checks/audit.log) · [Executable checks](data/thresholds.csv) · [Reproduction](#reproduction)

## Criterion

A mixed word contains both L and R. At departure t the head reads the old colour, selects that indexed turn, advances the cell colour modulo the word length and moves in its new direction. The starting pose is arbitrary and each initial colour must be a valid index. A finite colouring is zero except on finitely many sites.

A **long read at scale D** has nonzero old colour and no departure from that cell at times t−D through t−1. Only nonnegative times count. A first visit to a painted cell can qualify. An earlier visit exactly D moves ago is recent enough. The definition tests what can be reconstructed by taking the latest departure in the window, incrementing its old colour, and using zero when the cell is absent. D counts moves. A different predictor might exploit other information or encode its history more compactly.

For these starts the following statements are equivalent.

1. From some time A the positions repeat every P > 0 moves with a fixed nonzero displacement v.
2. From some time the position up to translation, heading and actual read colour all repeat.
3. There are D and N for which every departure from N on passes the lookback test.
4. There are D, N and a fixed finite set of sites such that every long read after N occurs in that set.

The first two statements allow separate start times. The tail in the first statement concerns the head positions alone. No repetition of the entire field is required.

## Why the test works

**After the last long read.** Store the heading at the beginning of a D-step window and the D actual read colours. They determine all relative head positions in the window. If the site currently under the head was touched there, the latest such departure determines its present colour. Otherwise its old colour is zero. Knowledge of turn directions alone can be ambiguous with more than two colours.

There are at most 4nᴰ records for an n-letter word. The [proof by repeated windows](TurmiteLean/Highways/Memory/Repeat.lean) gives a full repeating tail with some start A and period P satisfying

    A + P ≤ max(0, N − D) + 4 nᴰ.

This is an existence bound conditioned on all future long reads having stopped. A finite quiet interval alone cannot justify the hypothesis.

**Why drift cannot vanish.** If a mixed walker stayed in finitely many sites, eventually all its visits would be to recurrent sites. Choose a recurrent site on the highest remaining diagonal x+y. Arrivals can come only from the west or south. Heading axis is fixed at the site by checkerboard parity, so exactly one of these approaches is available. Each letter occurs on infinitely many visits there. One sends the walker past the extremal diagonal. This [finite-trap exclusion](TurmiteLean/Highways/Memory/NoTrap.lean) holds for every valid starting tape, even an infinite one. The argument is in the tradition of the established [unboundedness result for turmites](https://arxiv.org/abs/1702.05547). A constant-turn word would be a counterexample to the memory criterion, since it circles four sites.

**An exceptional region.** If long reads were confined to a fixed finite set, also store the current colours there. Infinitely many returns to one site would then duplicate a window and the exceptional colours at exactly the same location. This forces a zero-drift period, already excluded. Thus every site of the exceptional set is eventually avoided and the ordinary criterion applies.

Equivalently, given **any** cutoff N, lag target D and finite region C, a non-highway has a site outside C and consecutive departures a,b there with a ≥ N and b−a > D. The nonzero colour written at a is still present when read at b. The proof enlarges C by the finite nonzero support at N to rule out a mark inherited from the prelude. [Remote feedback proof](TurmiteLean/Highways/Memory/Remote.lean)

This adapts the remote-feedback idea in [Hao Ke’s two-colour preprint](https://www.kehao.me/papers/langtons-ant-memory-feedback/). It establishes a criterion for the cyclic model. We make no priority claim or claim to implement the preprint’s algorithm for searching for the next exceptional read.

## A uniform geometric bound

Suppose the positions translate every P moves by v and let δ = |v₁| + |v₂|. Project onto a signed sum of the two coordinates for which one period gains δ. Each move changes this projection by one in magnitude.

For two visits to one cell in the tail separated by qP + r moves, with 0 ≤ r < P, reaching the cell from the preceding period boundary requires qδ ≤ r. Reaching the next such boundary requires (q+1)δ ≤ P−r. It follows that **every pair of visits in the translating tail** is separated by at most

    U = floor((P + δ) / (2δ)) · (P − δ).

The [geometric bound](TurmiteLean/Highways/Memory/Bound.lean) uses the full displacement and works in every direction. It needs neither a finite tape nor a mixed word. A finite tape ensures that the tail eventually misses all cells carrying nonzero colour at the beginning of the tail. Beyond that point U suffices for every nonzero read. For the diagonal drift (−2,2), this gives U ≤ (P² − 16)/8.

## Exact least window from one positional period

Let zᵢ be the cell at time A+i for 0 ≤ i < P. Partition the departures by differences that are integer multiples of the **full vector** v. Within one class choose an origin c and write zᵢ = c + qᵢv. Sort that class by increasing key i − qᵢP. Each physical copy far enough ahead sees those phases in exactly that order. Its old colour at phase i is the number of earlier keys, modulo n.

For each adjacent pair take the difference of its keys if the **later** rank is nonzero modulo n. Use zero-based ranks. The largest retained difference, or zero if none remain, is the exact least eventual D.

The [key identities](TurmiteLean/Highways/Memory/Keys.lean) prove both that every earlier departure produces this difference and that every positive key difference is realised once enough past is available. The [rank proof](TurmiteLean/Highways/Memory/Rank.lean) counts earlier phases without repetition. A positional period suffices even when the colours are still settling at the proposed start. The proof covers nonprimitive displacements and periods that are multiples of a smaller period.

The calculator compares each ordered pair of phases, testing both coordinates after recovering the proposed integer offset. It uses a quadratic number of phase-pair tests. The formal specification does not require trusting a sorting implementation. For large-scale evaluation a sorted class implementation is typically cheaper.

## Applications and scope

| Example | Result | Evidence |
|---|---|---|
| Blank LLRR | Nonzero marks of arbitrarily large age, born arbitrarily late outside any fixed finite set and read back there | [Lean corollary](TurmiteLean/Highways/Memory/Examples.lean) of the pinned north-facing recurrence theorem |
| Blank LLRLLR with any finite suffix | Least eventual D = 16 for the period-18 highway | Same Lean file. D = 15 fails at clock 73 and at arbitrarily late copies |
| 130 archived blank highways, lengths 19 and 20 | 44 distinct orders, D ranging from 300 to 9,356 with median 1,280 across orders | Executable evaluation of the archived positional periods |
| Prepared LLRLRRL and LLRLRRLL, k = 0, 4, 16 | D = 1,124, 7,752, 64,512 respectively for each word | Executable evaluation of the six supplied periodic tapes |

At k = 16 the period is 2,344. Its maximum required gap is 64,512 moves. The particular exposed rank-four witness has gap 64,464 moves. The general upper bound is 685,620.

The last two rows were checked by [running the Lean calculator](Run.lean) and [independently unfolding translated copies](verify.py) until all prior visits for a complete period were present. The two methods agree on all 136 supplied records. The [receipts](checks/unfold.log) also compare with the earlier order ledger and the six quadratic-family records. These computations exercise the proved function. They do not turn the input trajectories into kernel proofs of blank entry or independently regenerate their long approaches. The values concern the settled route and would leak future information in a prospective entry forecast if supplied as observations.

## One head path, two correct answers

The 14-letter rule `LLRRRLLLLLLRLL` and its 28-letter double follow exactly the same path from blank. At every departure the longer word's colour reduces modulo 14 to the shorter word's colour, so the turn agrees and incrementing preserves the reduction. This elementary argument applies to any literal doubling.

The two lookback thresholds differ. Starting at departure 736,299, both rows use period 532, drift (−2,−2) and the pose (−62,5) heading west. At the visit pair with the largest raw lag, the earlier and later phase indices are 314 and 522. Their separation is 3 × 532 + 522 − 314 = 1,804 moves. The later rank is 14. It reads zero in the shorter word and 14 in the longer one. Only the latter requires that gap. The [calculated thresholds](data/palette.csv) are **844 and 1,804** respectively.

The [Atlas record](https://github.com/lcww1/turmite-highway-atlas/blob/3c61336ef56ff76b978fe8f8f802ae0e1ececbd0/data/traces/LLRRRLLLLLLRLL.csv) supplied the original phase. [palette.py](palette.py) ran both literal words from blank through 736,831 moves and compared the shorter trace with that record. For each translation class it checked that every site reached in the future has the appropriate starting colour. At site c + qv this is the count of phase offsets greater than q, modulo the palette size. Above the largest offset the required value is zero, so it suffices to check the finite spans and every actual nonzero site. Each fully populated class then generates exactly the proposed turns in visit order. Both independent unfolding and the proved calculator gave the same two answers. The [forward-ray and unfolding checks](checks/palette.log) are external computations. This example illustrates the dependence on literal colour labels even for a fixed path.

## Lean interface

Import `TurmiteLean.Highways.Memory` and open `TurmiteLean.Highways.Memory`. [Common.lean](TurmiteLean/Highways/Memory/Common.lean) extends the original [WordWalker](base/TurmiteLean/Highways/WordWalker.lean) to arbitrary states without changing `step`.

| Theorem | Use |
|---|---|
| `highway_iff_memory`, `blank_iff` | General equivalence and a direct statement on the existing `orbit` and `TranslatedTail` |
| `short_implies_repeat`, `repeat_of_windows` | Quantitative bound and the exact repeated-window implication |
| `return_lag`, `short_of_translation` | Upper bound on arbitrary return lags and the finite-paint consequence |
| `highway_of_short_away`, `nonhighway_iff_remote` | Finite exceptional sets and the simultaneous age, time and location requirements |
| `one_window_iff` | Once heading and read periodicity are proved, test D on the P departures from A+D |
| `Keys.key_iff`, `Keys.eventually_rank` | Signed class keys and eventual old colours, using positional translation alone |
| `Keys.exact_lag`, `Keys.threshold_correct` | D works iff it bounds all necessary adjacent differences, equivalently iff the executable threshold is at most D |
| `llrr_remote`, `Period18.exact_window` | Two fully formal applications |

For a new positional certificate, supply `Painted s`, `Translates w s A P v`, `0 < P` and `v ≠ (0,0)`. The executable expression is `Keys.threshold (Keys.slots w s A P) v w.turns.length`. It measures the least eventual window for that literal palette. The same geometric order with another palette may have different ranks that wrap to zero.

## Reproduction

Use Lean 4.34.1 with its matching Lake and leanchecker, Python 3.10 or later, Bash and shasum. No external Lean packages are needed. From this directory provide a fresh scratch path. The script copies only source files into the scratch tree.

~~~sh
bash replay.sh /path/to/fresh-scratch
~~~

The [build](checks/build.log) and [kernel replay](checks/replay.log) cover 39 pinned dependencies, ten theorem files and their import wrapper. [Audit output](checks/audit.log) records 21 theorem statements with dependencies confined to the standard axioms propext, Classical.choice and Quot.sound. Numerical outputs from the driver are distinct from kernel proofs of particular input certificates.

The [pinned base](base) is the minimal import closure from [TurmiteLean c4ed13ba](https://github.com/lcww1/turmite-lean/tree/c4ed13bae311e7c92715c306a3c8eda235ba4492), plus its build file and toolchain pin. [extract.py](extract.py) takes a local Git repository containing that commit and a destination. [Base digests](checks/base.sha256) fix the imported sources. The proof layer occupies [TurmiteLean/Highways/Memory](TurmiteLean/Highways/Memory) and its import wrapper. [Audit.lean](Audit.lean) prints definitions, theorem types and dependencies on standard Lean axioms.

The [period table](data/periods.txt) uses the fields id, word, heading, dx, dy and turns. Each input is translated to start at the origin. Headings 0 through 3 mean north, east, south and west. The six prepared tapes use the north-facing frame with displacement (2,−2). The [source ledger](data/sources.csv) retains input digests. To extract them again, call [collect.py](collect.py) with the path to [the Field Atlas advance directory](https://github.com/lcww1/turmite-field-atlas/tree/4cd95bac23cceff39930fbfdaf13c739da95187b/data/short-sweep/advance), the quadratic study directory and a new output directory. To repeat the independent physical-copy check alone run `python3 -B verify.py data`.

To reproduce the additional literal-doubling example in an empty scratch directory, run `python3 -B palette.py NEW_DIRECTORY` from this folder. For the optional comparison with the published 14-letter trace, add the pinned Highway Atlas checkout as a second argument. In the Lake scratch directory from the full replay, run `lake env lean --run Run.lean /path/to/NEW_DIRECTORY/palette.txt` and compare with [palette.csv](data/palette.csv).

