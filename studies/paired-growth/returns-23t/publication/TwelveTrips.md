# Twelve consecutive long returns in RLLLLRRRRR

Liam Welsh (lcww1) · 24 December 2026

A single ant on the square lattice can take very different routes between visits home. For this rule, the digits on just two neighbouring cells bound how often those returns can avoid the shortest circuit.

> **Theorem 1   /   Sharp bound**
>
> From any home reached from the blank board, at most twelve consecutive first returns take more than four moves each. After twelve, the next two trips must each be a clockwise square of four moves. A walk from blank attains twelve.

### What counts as a return

Start at (0,0) facing north with every cell zero. North increases y. Read the current digit, turn left on 1 through 4 and right otherwise, increment the digit modulo ten, then move one cell. Home is the full pose (0,0,N). A trip ends at the next visit to that pose. A long trip takes more than four moves. Every trip inherits all earlier writes.

### The first example from blank

The run starts after 388,970,720 moves and ends at 388,971,120. The twelve lengths sum to 400. Each two-digit code lists the digits at (0,0) and (1,0), in that order. The final pair 55 forces six clockwise squares. The next trip takes 20 moves.

```text
Trip         1   2   3   4   5   6   7   8   9  10  11  12
Moves       36  44  44  36  52  28  44  44  12  12  12  36
Start pair  11  21  31  41  51  72  93  04  15  25  35  45
End pair   55
```

The upper bound is a general proof. A separate finite calculation supplies the example. Neither result requires a prediction about the next increase in the size of the visited region.

## From a whole trip to two digits

### 1    Freeze the turns at departure

Use the incoming directed edge to encode a pose. At even x + y the two possible headings are north and south. At odd x + y they are east and west. Fixing the turns pairs each incoming edge at a cell with a distinct outgoing edge. The resulting successor map F is injective.

The contour argument of Gale, Propp, Sutherland and Troubetzkoy [1] applies here. We give the specific invariant used in the proof. At home every incoming edge has a binary label constant along F. The two incoming labels at a cell agree exactly when its digit is odd.

Initially label an edge by the parity of x, reversed for east or south. During a move flip the label on the incoming edge used and the outgoing label on the edge taken. At that cell the pairing either stays fixed or swaps. A swap occurs only on 0 or 4, when the incoming labels differ, so in either case paired labels still agree. Equality of the incoming labels toggles with digit parity. The discrepancies between the two ends of each edge cancel along the walk, including at home on return.

Consequently the physical trip follows its departure map. Until a first repeated pose, both visits to any repeated site have the home label. The first digit there was odd, and incrementing an odd digit preserves the turn. The frozen step therefore gives the next physical step by induction. Injectivity makes home the only possible first repeated pose, since a different repeated pose would have a repeated predecessor. Each site is therefore read at most twice per trip.

### 2    Use reflection at home

Reflect an edge across y = -1/2 and reverse its direction. This fixes the home edge and takes a frozen orbit on a symmetric board to its inverse. On a completed trip, corresponding cells have equal visit counts. Their updated digits agree, preserving symmetry at every home by induction from blank.

Let h and e be the home and east digits. If both turn right, reflection gives the same two right turns below the axis. The trip is exactly the clockwise square through (0,0), (1,0), (1,-1) and (0,-1). Call all other pairs active. A long trip requires an active pair. The converse can fail.

### 3    Count visits at home and east

Write i and j for visits to the two cells. Then i is 1 or 2 and j is 0, 1 or 2. A count of two requires an odd starting digit. When h turns right, the first step reaches east, so j is positive. When h turns left, j is at most i. Indeed, two visits to east include an eastbound arrival from home, which then needs a second visit to home, facing south. This proves all the restrictions used below.

Only completed first returns are used. The calculation requires no upper bound on excursion length and makes no assumption about the shape of the rest of the board.

## A certificate on 100 states

The vertices are the ordered digit pairs. Draw an edge from each active pair to every pair allowed by the visit counts on page 2. The new coordinates are h + i and e + j, reduced modulo ten. There are 64 active vertices and 184 such edges. The graph allows more transitions than a physical history may realise.

### 4    A decreasing integer

Table 1 gives a budget B for each pair. Check that B decreases by at least one on every active edge. The values are non-negative and never exceed 12. A sequence of long trips follows active edges, so its length is at most 12.

```text
h / e    0  1  2  3  4  5  6  7  8  9
 0       0 12  7  6  5  0  0  0  0  0
 1      12 12 11  6  5  4  4 12 12 12
 2      11 11 10  5  4  3  3  3 11 11
 3      10 10  9  4  3  2  2  2  2 10
 4       9  9  8  3  2  1  1  1  1  1
 5       0  8  7  2  1  0  0  0  0  0
 6       0  8  7  2  1  0  0  0  0  0
 7       0  8  7  6  1  0  0  0  0  0
 8       0  8  7  6  1  0  0  0  0  0
 9       0 12  7  6  5  0  0  0  0  0
```

### 5    Which pairs can finish twelve?

Propagate the set of all vertices along active edges twelve times, dropping sources with budget zero. Exactly seven possible endpoints remain. They are 55, 56, 57, 58, 59, 65 and 75. Both digits turn right at every endpoint and still turn right after one increment modulo ten. Two successive clockwise squares follow. This completes the upper-bound proof.

### A frequency bound

For n completed trips with L long ones, 6L is at most 5n + 12. Assign an integer credit C between 0 and 12 to each pair. An active edge costs at least one credit. An inactive step adds at most five and always takes four moves. Summing gives 6L + C(end) ≤ 5n + C(start). The accompanying verifier constructs C and checks every inequality.

This coefficient is sharp for the graph. The verifier exhibits a 24-edge cycle with 20 active sources. Whether the physical walk can sustain that frequency is a separate question.

## Checking the result

### A finite witness from blank

The first run starts after 28,489,302 completed trips. Through its end the visited coordinates lie in x = -27 to 48 and y = -48 to 47. The two implementations check array bounds and simulate every move.

The formal witness proves existence at move 388,971,120. The earlier start time and the claim that this is the first such run come from the exhaustive prefix scan. A 20,064-byte snapshot permits the 400-move example to be checked separately.

### Independent checks in the accompanying files

The standard-library Python script rebuilds the graph and checks all three tables against the Lean definitions. It also replays four stored boards. 

```text
python3 -B verify.py
sh check.sh
sh check.sh --witness
c++ -O3 -std=c++17 first.cpp -o first && ./first
```

The Lean 4.35.0 proof of the bound and the two squares uses the standard kernel. Its main declarations are PairBounds.limit and PairBounds.afterTwelve. The separate Replay.sharp theorem uses native_decide for one finite computation. This adds trust in the evaluator only for the witness. 

### What remains open

The seven endpoint pairs are an upper bound on possibilities. The examples realise 55, 65 and 75. Whether the other four can follow twelve long trips from blank remains open here. The frequency inequality concerns completed trips and gives no bound on their durations or on the time until the next outward step.

### Credit and context

Tim McNamara’s slow-grower census [2] prompted this investigation. The contour method and symmetry argument follow earlier work [1]. The two-digit bounds, formalisation and checks presented here are the responsibility of the author.

[1]  D. Gale, J. Propp, S. Sutherland and S. Troubetzkoy. Further travels with my ant (1995).

https://arxiv.org/abs/math/9501233

[2]  Tim McNamara. Turmite autoresearch. GitHub repository.

https://github.com/timClicks/turmite-autoresearch

