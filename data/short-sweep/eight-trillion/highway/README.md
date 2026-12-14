# Infinitely many highways for the eight-letter rule LLRLRRLR

## Result

For each integer **k ≥ 0**, a finite colouring of the square lattice makes a north-facing ant with rule `LLRLRRLR` repeat with least position period **272 + 64k** and displacement **two west, two north**. The heading and the colour read also repeat at this period. Translation begins at move zero in the constructed examples.

The same construction works for every nonempty rule whose infinite repetition starts **LLRLRRLRL**. Only the first nine departures at any one cell are needed. For the eight-letter word, the ninth letter is its first letter again.

The result concerns finite prepared starts. On the blank grid, the [same eight-letter ant](https://lcww1.github.io/turmite-highway-atlas/index.html#LLRLRRLR) enters a different highway, of period 1,000. The distinction matters because each blank start determines just one walk.

[Anahí Gajardo, Victor H. Lutfalla and Michaël Rao](https://arxiv.org/abs/2409.10124) proved infinitely many highways for `LLRLRL`. Their discussion following Table 1 names `LLRLRRLR` as a further candidate suggested by simulations. The theorem here supplies a construction for that candidate. No claim of discovery priority is intended.

## How the experiment led to the family

The target was a [272-turn highway](https://lcww1.github.io/turmite-highway-atlas/sweep.html#LLRLRRLRLRR). A competing highway in trial 41-1 had period 336, with the same absolute drift components. The 35-letter word was `LLRLRRLRLRLLRLRLLRRLLRLLLLLLRLLLLLR`. Its positions repeat from move 786,325,939. Heading and read repeat from 786,325,940.

[trial.csv](trial.csv) begins at that full onset. Translate its initial position (−586, 270) to the origin, keeping north fixed. Let height h be east plus north. The highway moves parallel to lines of constant h.

1. Cut the trace between heights 5 and 6, and again between 9 and 10. It crosses each boundary 16 times. The two ordered crossing lists coincide after translating the upper one four cells south. Both crossing direction and location agree.
2. At each of the eight upward excursions, the lower trace hands off to the corresponding upper trace. Each return lands in the correct pose to continue the lower trace. Joining the bottom of the first cut to the top of the second gives 272 turns, exactly [the original target](target.txt) rotated left by 49. This operation follows the crossing order. Simply erasing points at heights 6 to 9 can join unrelated portions of the walk.
3. Insert a fresh copy of the middle band between these interfaces. Each insertion adds 64 moves and translates the upper excursions four cells north. The entrance and exit of the whole period stay fixed.

Why does the ant still turn correctly? Each cell belongs to one diagonal. A band insertion preserves the chronological list of visits along every old diagonal, translating some diagonals, and introduces four diagonals whose lists have already been checked. The drift stays on the same diagonal. Thus the reads in all future copies can be checked one diagonal at a time.

For a site with coordinates (h,x), x increasing east, the number of earlier departures in the virtual past is the number of events on that diagonal with smaller x and the same x parity. Count these only at sites with at least one present or future visit. All other cells start at zero. This has finite support. On any diagonal the only possible marks lie between the extreme x coordinates for one parity. After a period, the counts at the next sites have precisely the values needed for the translated copy.

The least period also has a simple witness. The walk reaches h = −6, always at an odd x. Any shorter eventual translation would have to give the same velocity. With total drift (−2,+2), the only shorter candidate has half the period and shift (−1,+1). It preserves height but reverses x parity, which is impossible there. A different k gives a different least period, so no translation, time shift or lattice isometry identifies two such tails.

## Machine-checked proof

The proof is self-contained in Lean 4.34.1 with Std. It is independent of the simulation that suggested the trace.

| File | What is checked |
|---|---|
| [Trajectory.lean](Trajectory.lean) | Physical left and right movement, chronological reads, finite seed, translation across one period and iteration at every physical clock. The internal coordinates (h,x) stand for the Cartesian point (x,h−x). |
| [Band.lean](Band.lean) | Concrete lower, middle and upper pieces. Lean checks every edge, heading, port, strip bound and read constraint by reduction. It proves the effect of one insertion on all diagonal projections. |
| [Family.lean](Family.lean) | Construction for arbitrary k, preservation of the pose and read colour, leastness even for an eventual translation of positions, and reduction of all seed counts to valid palette indices. The main theorems are `Strip.eight_letter` and `Strip.full_family`. |

`Highway` records the pose at every physical clock and fixes the displacement. The full statement also asserts that each colour read recurs. Finite support means zero outside some finite box. There is one head. No cells are placed at infinity and no limit of precomputed finite runs is used. The main results depend only on propext, Classical.choice and Quot.sound. [Build record](build.log)

## Reproduce or explore

From a writable copy of this directory use the pinned Lean toolchain and Python 3.11 or later.

~~~sh
lake build
lake env leanchecker Trajectory Band Family
lake env lean --run PrintTurns.lean > check.txt
cmp check.txt lean-turns.txt
python3 -B verify.py
python3 -B example.py --k 3 > k3.json
~~~

The [generator](example.py) derives its cuts from the raw 336-turn trace independently of the Lean definitions. [Sample seeds](examples/) include k = 0, 1, 2, 3, 4, 8, 16 and 64. The coordinates are east and north with the head at the origin facing north. The colours in each JSON triple precede the first move. These convenient seeds need not minimise the number of nonzero cells.

The [96 comparisons](states.csv) check whole finite states, including all nonzero colours and the head, at twelve clocks per example up to five periods. Each matched a direct walk, the pinned CPU bridge and Golly 5.0 RuleLoader. For an available Turmite Golly bridge, use a fresh bridge build and rules folder, set BRIDGE to that root and run `python3 -B check_bridge.py NEW_FOLDER`. These checks supplement the proof. Golly population is not a measure of visited cells.
