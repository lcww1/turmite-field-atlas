# Forced returns from a fresh half-plane

For any of the nine words below, start a single ant on any finite colouring of an otherwise blank square lattice, with arbitrary position and heading. It turns according to the old colour, advances that colour modulo the word length, then takes one unit step. Fix any horizontal or vertical cut with the head and all initial nonzero cells strictly on its near side.

**Each of the first K entries across the cut, if made, returns to the near side.** K depends on the word. The table bounds the duration of each excursion from the instant of entry to the instant of return. Depth zero is the first line of the far side. The lateral offset is measured from the entry, perpendicular to the inward direction. Maxima concern positions on the far side. The conclusion applies independently at every fresh cut and at every time.

| Word | K | Max moves | Max depth | Max absolute lateral offset | Blank bound C | S = 4K + 2 |
|---|---:|---:|---:|---:|---:|---:|
| [LRL](data/LRL.csv) | 16 | 63,486 | 92 | 82 | 1,557 | 66 |
| [LRR](data/LRR.csv) | 14 | 2,186 | 19 | 27 | 477 | 58 |
| [LRLL](data/LRLL.csv) | 14 | 1,622 | 17 | 26 | 437 | 58 |
| [LRRR](data/LRRR.csv) | 14 | 1,126 | 14 | 27 | 429 | 58 |
| [LLLRR](data/LLLRR.csv) | 26 | 42 | 3 | 16 | 265 | 106 |
| [LLRRL](data/LLRRL.csv) | 21 | 62 | 3 | 20 | 237 | 86 |
| [LLRRR](data/LLRRR.csv) | 18 | 266 | 10 | 19 | 429 | 74 |
| [LRRLL](data/LRRLL.csv) | 14 | 138 | 13 | 27 | 421 | 58 |
| [LRRRL](data/LRRRL.csv) | 14 | 106 | 13 | 27 | 421 | 58 |

The proof uses a finite exhaustive computation over **arbitrary** re-entry heights of the correct parity. Each number in the three maxima columns is attained in this more general model. The computation proves no claim of attainability from the actual blank origin, and makes no prediction about entry K+1. All conclusions transfer to exact positive powers by reducing every initial colour modulo the root length.

## Consequences at arbitrary clocks and periods

1. On the blank start at the origin, for every time T and head position z(T), **S ‖z(T)‖∞ ≤ T + C**.
2. For any finitely painted start, every positional translation tail with positive period P and displacement D satisfies **P ≥ S ‖D‖∞**. The onset is unrestricted. Equivalently the speed in either coordinate is at most 1/S.
3. A nonzero translation would require *at least K+1 entries* at every sufficiently distant cut transverse to a nonzero coordinate of travel. The first K are completed excursions in those half-planes. This conclusion forces returns to successively more distant cuts. It leaves recurrence to a fixed site and unbounded nonzero read ages open.

To see this, rotate the entire configuration by a multiple of 90° so the coordinate in question is x. This preserves left and right. Initially suppose the origin is blank and the entire board zero. Put R=x(T)>0. Let hᵢ be the largest depth for the first i entries, the running maximum of column 8 in the data. For each cut x≥j with 1≤j≤R−hᵢ−1, the current excursion must have index greater than i. Otherwise the current depth R−j exceeds hᵢ. There have therefore been at least i westward exits across that cut. Count one distinct westward step for each such (i,j), the ith exit across cut j. If W is the number of westward steps then

    W ≥ Σᵢ max(0, R−hᵢ−1) ≥ KR − Σᵢ (hᵢ+1).

The number of horizontal steps is R+2W and is at most (T+1)/2 because the axes alternate. Rearrangement gives the bound with C=1+4 Σᵢ(hᵢ+1). The strict depth comparison accounts for the +1 inside the sum.

For a finite seed choose the initial head as origin and a fixed B≥0 bounding initial ink in the rotated x direction. Restrict to j>B. This costs at most KB in the exit count and gives SR ≤ T+C+4KB. Choose a rotated x direction maximising positive drift and substitute T=A+mP for all m≥0, where A is the onset. The linear term in m gives the asserted inequality. If the displacement vanishes, the inequality is immediate.

## Exhaustion proof

Rotate and translate the far half-plane to x≥0. Each incoming move crosses from x=−1 to x=0 heading east. Because horizontal and vertical moves alternate, all arrivals after a horizontal move have the same checkerboard parity. Translate vertically so all entry heights are even. An excursion starts at (0,y) heading east, ends on reaching x=−1 and retains all writes on x≥0. Between excursions the adversary may choose any even y. Dropping the actual motion on x<0 can only enlarge the set of histories.

The **support** of an excursion is its set of departure sites in the half-plane, including cells restored to colour zero. Connect two excursions if their supports intersect. Disjoint components are independent. In particular, deleting all excursions outside the component of the final one preserves its entire path. This holds for every finite initial segment of a hypothetical infinite excursion. The same argument shows that earlier disjoint components can be reordered in contiguous blocks while preserving the order inside each block.

Proceed by induction on the number k of entries. Store all connected histories of cost less than k as their support with final colours, normalised by even vertical translation. A representative history witnesses each stored state. Start the kth excursion at height zero with k−1 units available for earlier components. When first querying a site outside the exposed support, branch as follows.

* Leave the site initially blank.
* Place any still-affordable earlier connected component translated so it contains the queried site. Check equality of x and parity of y. Require the whole placement disjoint from all already exposed components **and** every earlier query of this excursion. Subtract its entry cost.

Every placement must be considered precisely at its first contact. In an actual history the earlier components of the final connected component are pairwise disjoint, and each must be contacted by the final excursion. This supplies a branch for that history. Conversely, a branch with all budget spent is realised by executing the chosen representatives in placement order and then the final excursion. Discovery at first contact ensures that their earlier existence changes no previous query. Coalescing equal supports with equal final colours at equal cost preserves all possible later attachments. An unused budget on return amounts to a smaller connected history. A wholly disconnected earlier excursion can always be placed far away for padding, so running maxima give bounds for arbitrary histories of at most k entries.

Every simulated path, even with budget unspent, must return. A step or coordinate guard raises an error and invalidates that attempt. Thus an infinite excursion could not escape the finite test by having no last contact. For k=1 the only branch makes two left turns and exits. Induction establishes all K levels.

## Verification and limitations

Run with Python 3 and a 64-bit C++17 compiler. The first command checks 453 explicit attaining histories, four examples of growing entry count, both controls and the agreement of the archived receipts. The second additionally recomputes both exhaustive searches, sequentially. Allow about 24 GB of free memory for the largest first-pass search.

```sh
python3 -B verify.py
python3 -B verify.py --full
```

[frontier.cpp](frontier.cpp) continues from first contact, updates directions numerically and rolls back writes. [restart.cpp](restart.cpp) independently implements the same component argument. It starts each proposed overlay again from the entry, with integer velocity vectors and a fresh generation-stamped board. Both compare exact keys after hashing and use different spatial guards. The second reproduces all first nine columns. This is a computer-assisted argument. The component enumeration has no Lean kernel proof.

The CSV files have no header. Columns are word, connected budget, recursion calls, completed full-budget branches, distinct normalised states, total stored cells, maximum duration, maximum depth, maximum absolute lateral offset, then the three attaining sequences of entry heights. The last level has no stored state count or cell mass because no later level uses it. The separate [receipts](checks/) omit the example sequences.

**Controls and limits on stronger arguments.** In this model LLR escapes on entry 5 after heights 0, −2, 0, 0, 0. LLLR escapes on entry 6 after appending one more 0. The final entries translate immediately with respective periods 18 and 52 and displacements (1,1) and (2,2). [verify.py](verify.py) checks the pose and all forward rays of the repeated block with exact finite support.

A proof based on strict decay of the number of entries across consecutive cuts already fails in the adversarial model. For the first four words, the following histories have more entries into x≥1 than into x≥0. Each final excursion still returns.

| Rule | Entry heights at x=0 | Entries into x≥1 |
|---|---|---:|
| LRL | 2, 0, 0, 0 | 5 |
| LRR | 0, 0, 2, −2, 0 | 6 |
| LRLL | 0, 0, 0 | 5 |
| LRRR | 2, 2, 0, 0, 0, 0, 0 | 9 |

The open induction problem is to prove termination for every finite input history, or find a non-returning one. Universal termination would preclude any nonzero translation from finite paint and hence, by the mixed-word memory criterion, force unbounded nonzero read ages. A non-returning history in the adversarial model would still need a separate analysis of reachability from blank.
