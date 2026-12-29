# Identical entrances with no bound on corridor length

**Liam Welsh · Field note 45 · 29 December 2026**

[Read online](https://lcww1.github.io/turmite-field-atlas/studies/corridors/returns/) · [Compare finite entrances](https://lcww1.github.io/turmite-field-atlas/studies/corridors/) · [Main Lean proof](proof/Corridor.lean) · [Verification](CHECKS.md)

**For the blank-start ant LRRRRRRLLLLLRRLR, no finite view at the start of a maximal corridor determines how long it lasts.** Fix any radius. There is one complete colour square, with one heading and one turn phase, that occurs at maximal entrances with unbounded finite lengths. The square can depend on the radius.

This result uses the same externally evaluated finite test as the [four-edge expansion proof](https://github.com/lcww1/turmite-lean/tree/764a3c617c38149d0c51793cbf034d2f296c6066/studies/four-edges). Lean checks the implication from the test through the entrance theorem. It requires no additional observations of the orbit.

There is a separate question for the seven-letter ant LRRRLLR. How does the ant prepare an expanding entrance and what stops that expansion? Here a return through one of two cells and a diagonal 42-move passage explain a long stretch of the blank orbit.

## 1 · Why the finite test gives an infinite family

Both ants start at the origin facing north on a blank square lattice. Each site stores an index into a cyclic word, initially zero. Read the letter at that index, turn left or right, advance the index by one modulo the length of the word and move one cell.

A **corridor** follows the cycle LLRR beginning at any phase. Equivalently, each turn differs from the turn two moves later wherever both are present. Maximal means the match cannot be extended in either direction. Time counts completed moves. If the successful comparisons start at a and end just before b, the corridor contains turns a through b+1 and has length b+2−a.

The [published calculation](https://github.com/lcww1/turmite-lean/blob/764a3c617c38149d0c51793cbf034d2f296c6066/studies/four-edges/run-verified/computed.txt) returned `Direct.test 4886402482 = true` for the literal 16-letter rule. This compiled evaluation through move 99,999,040,109 is external to the Lean kernel. We use exactly that premise. It puts the ant on a sequence of expanding circuits starting at

    T(n) = 99,998,249,179 + 790,922 n + 8 n²,     n = 0, 1, 2, …

The earlier proof transports four short passages between moving corners. The useful information for corridors is the order of the reads in each transported copy. The new proof extracts it.

1. Each reference passage translates the head two cells along an axis in four moves and preserves its heading. Testing the four possible headings and sixteen four-turn words leaves precisely the rotations of LLRR.
2. On circuit n, each such passage occurs in **n+1 consecutive copies**. The proof compares each departure with its corresponding reference departure, including the old colour. It accounts for writes in earlier copies. Thus the phase agrees across every join.
3. The four blocks begin at the following offsets from T(n). Each contains **4(n+1)** consecutive corridor turns. Extending a block can only increase its length.

| Side | Start offset | Travel |
|---|---:|---|
| East | 205,877 | North |
| North | 395,378 + 4n | West |
| West | 585,011 + 8n | South |
| South | 790,924 + 12n | East |

The west offset follows by adding 189,629 moves and another block to the north offset. The last block ends two moves before the circuit closes. These are block starts, which can lie inside longer corridors.

4. If the comparisons continued forever from any time, every four moves would translate the head by the same nonzero vector. The existing no-highway conclusion excludes that. Each block therefore extends to a **finite maximal** corridor.
5. Partition the maximal entrances by heading, first two turns and every old colour in the chosen square. There are finitely many classes. If every class had a finite upper bound on length, their maximum would bound all lengths. Step 2 rules that out. The same argument works for any finite list of offsets.

The Lean declarations are `Corridor.from_blank`, `long_blank`, `refineView` and `indistinguishable`. The final theorem compares actual squares in fixed world axes relative to the two heads. It needs no rotation, reflection or change of seed. A longer match cannot simply be a second length assigned to the same start, because a maximal endpoint is fixed by the first failed comparison.

**A density consequence.** Circuit n lasts 790,930 + 16n moves. The four certified blocks occupy 16(n+1) of those moves, leaving exactly 790,914 outside. For any fixed L, eventually every certified block lies in a corridor of length at least L. Through N complete circuits there are at most a constant plus 790,914 N uncovered moves, against a total growing as 8N². A partial last circuit adds at most a linear term. Thus the proportion of time spent in corridors of length at least L tends to one. This counting argument is a corollary on paper.

**Scope.** The result allows all four turn phases, and an entrance need not set a directional record. It does not identify the recurrent squares with the particular pattern K from [field note 44](../theorem.md), or imply unbounded K radii. The 16-letter census in that note stops long before T(0). No analogous four-edge certificate is assumed for LRRRLLR.

## 2 · A test for the next larger square

Return to the pattern K in note 44. Orient a strict record to the east, put its head at (0,0), and let positive y point north in this frame. Assume K through radius r ≥ 3. The target square of radius r+1 is centred at (1,−1), so its old coordinates satisfy

    −r ≤ x ≤ r+2,     −r−2 ≤ y ≤ r.

**The first return test.** The outgoing zigzag makes 2r+1 moves inside this square. Its first position outside is (−(r mod 2), r+1), heading north. Wait for the first re-entry anywhere in the target. The needed pose depends only on parity.

| Old radius | Re-entry site | Heading |
|---|---|---|
| Even | (−1,−r−2) | North |
| Odd | (−2,−r−2) | North |

<!-- diagram -->

On the two incoming rows y = −r−2 and −r−1, require the old values at x = −2,−1 to be 1,0. These four values suffice for the route. Other values farther left on the same rows determine the size of the resulting view.

**Why this works.** Before first re-entry there have been no intervening writes in the square. On the lower part of the return the ant reads 0 in column −1 and 1 in column −2. Starting at an even depth m in column −1, the next four sites are (−1,−m), (−2,−m), (−2,1−m), (−1,1−m). The turns LRRL bring it two rows closer in the same pose. At an odd depth the two columns exchange roles and the turns are RLLR. At depth 1 the ant first finishes the pair of bottom cells, then reads 1,1,0 at (−1,0), (0,0), (0,−1). This takes it to (1,−1) heading east.

There are **2r+7 moves after re-entry**, including the move from the re-entry site. Taken together, the outgoing and returning paths make exactly the 4r+8 departures prescribed by [Wave.translation](../work/Wave.lean) in the target. This is a direct path argument for both rules, using only the prefix LRR.

Let R be the largest matching radius at the resulting entrance. Once those departure counts hold, the following tests are exact.

| Radius claim | Required old colours in addition to the original view and fresh exterior |
|---|---|
| R ≥ r−1 | None |
| R ≥ r | Row −r−1 agrees with K from x = 1−r through −1 |
| R ≥ r+1 | Both incoming rows agree with K from x = −r through −1 |

[Lower.lean](proof/Lower.lean) proves these statements under the count update. A mismatch at the single far corner (−r,−r−2) therefore caps the new radius at exactly r if every other incoming site agrees. The corridor can continue to widen.

## 3 · The two blank-start samples

I used the 100-billion and 10,652,305,407-move record tables of note 44. For every old record with r ≥ 3, the replay marked the perimeter at the outgoing exit, then recorded the first actual re-entry. This also counts records without the launch filter used for the interactive length census.

The main comparison requires the next strict record on that side to occur at (1,−1). The counts below are of transitions. A clean return means the specified pose and correct incoming rows. A missed return means a different first contact.

| First contact and incoming rows | Seven letters, grow / same / shrink | Sixteen letters, grow / same / shrink |
|---|---:|---:|
| Clean return | 16,122 / 0 / 0 | 4,125 / 0 / 0 |
| Correct pose, one error | 0 / 12,411 / 0 | 0 / 29,908 / 0 |
| Correct pose, several errors | 0 / 48 / 407 | 0 / 11 / 69 |
| Missed return | 0 / 74 / 174 | 0 / 76 / 167 |

All **20,247** increases were exactly one. Every single-error return in the table had its error at the far corner. A missed first return never produced growth in this sample. The proof supplies sufficiency. Necessity outside the sample is open.

A further 586 and 129 completed transitions had their next record elsewhere. Of these, 215 and 33 still received a clean return later. The local test guarantees a larger square on that later visit. It cannot guarantee that no other part of the line got there first. Three and four final records respectively had no next record in the sample.

## 4 · Where the next two rows come from

For the seven-letter west sequence write world coordinates as (−u,v), so u increases westward and v northward. At level k the entrance is at (u,v) = (k,k−5967). In the local frame used above, x = u−k and y = k−5967−v.

At level 6,082, time 24,795,324,935, a region of **987,945 cells** already has a simple form. For rows 866 ≤ v ≤ 2255 inspect

    max(5332, v+3411) ≤ u ≤ 6082.

The outer two columns 6081 and 6082 are 0. Column 6080 is 1. The diagonal u−v = 3411 is 4. Everything else in the region is 2. The record makes all farther western columns fresh.

For each of 861 intervals from k = 6,082 through 6,942 let r = min(k−5332,1277). Restrict to the still-needed part with

    k−5967+r+1 ≤ v ≤ 2255,     u ≥ max(5332, v+3411).

The only departures there are **one at u = k−2 and one at u = k−1 per row**, reading 1 and 0. The replay counts 1,023,882 such departures, with no omissions or extras. The writes turn 1 into 2 and 0 into 1. The remaining 0 is already present farther west. This proves by induction on the measured intervals that the same row profile advances to the next level. The region contracts at the lower boundary as the rows enter the view. The earlier diagonal stays fixed.

The two incoming rows at level 6082+j have received exactly 4j departures since that first entrance. This still holds after the long two-circuit schedule of note 44 has failed. Successive returns prepare the outer columns. Most of the interior colour 2 was already there. The level-by-level recurrence requires the observed protection of the remaining rows.

## 5 · Why the radius stops and then falls

The 335 apparent colour-4 errors at k = 6609,…,6943 are distinct sites

    (u,v) = (5332+j,1921+j),     0 ≤ j ≤ 334.

Each site had exactly four departures before the measured obstruction. The first two read 0 and 1. Two earlier diagonal passages account for the rest.

| Visit | Clock at site j | Old colour | New colour |
|---|---:|---:|---:|
| Third | 23,646,962,023 + 42j | 2 | 3 |
| Fourth | 23,647,863,219 + 2j | 3 | 4 |

The 42-move passage reads the following old colours, in order.

    225522542225422352666306331044203331443143

**Propagation theorem for LRRRLLR.** In coordinates increasing west and north, the ant starts facing west. The passage uses 17 sites. Eight overlap the preceding copy. The other nine require colour 2. The exact input is shown below. A dot means the site is unused.

| v relative to the start | u = −3 | −2 | −1 | 0 |
|---:|---:|---:|---:|---:|
| 5 | 2 | 2 | 2 | 2 |
| 4 | 3 | 4 | 4 | 2 |
| 3 | · | 2 | 5 | 2 |
| 2 | · | 4 | 5 | 2 |
| 1 | · | · | 5 | 2 |
| 0 | · | · | · | 2 |

After 42 steps the ant is one cell west and one north, still facing west. The starting site is 3. The eight overlapping sites for the next copy are correct. The next nine sites are outside the footprint of this run so far. [Diagonal.chain](proof/FortyTwo.lean) checks arbitrary finite repetition given the initial eight values and successive sets of nine 2s. Its hypotheses concern the starting tape. It does not assume the future route.

**The geometry of the obstruction.** A diagonal u−v = D has local equation x+y = D−5967. Its closest possible distance in the square norm is ⌈(5967−D)/2⌉ for D below 5967. A conflicting colour at that closest point gives an upper bound one smaller. For D = 3411 the distance is 1278. The measured profile supplies the matching lower bound and the west radius stays at 1,277 from levels 6,609 to 6,943.

At level 6,943 the first re-entry is from the left at (−1277,−1251), time **25,396,707,247**. The same 42-move word is present for at least 200 copies from that time. Its starting sites lie on **D = 3439**. After 14 copies, or 588 moves, the ant writes 3 at (5680,2241) in west coordinates. The replay finds no further departure there before the next record.

At level 6,944 this site is (−1264,−1264). The full square matches K through radius 1,263 and this cell prevents 1,264. Thus the displacement of the diagonal by 28 explains the loss of 14 in the view. The later 2-move pass is unnecessary for that first loss because colour 3 already disagrees with K.

**[Follow-up · Field note 46](https://lcww1.github.io/turmite-field-atlas/studies/corridors/launch/)** shows how the ant prepares this 42-move passage, why a corridor can extend its supply and how a change of starting phase turns it into a highway.

## What remains open

The 16-letter result settles the finite-view question for general maximal corridors. For the seven-letter rule we have a mechanism for widening and a separate mechanism for placing an obstruction. The next question is what initiates a 42-move passage at a particular diagonal. The eight overlap colours and the nine incoming 2s provide a finite test for that launch. The long-term problem is to bound which diagonals the exterior can reach before the next bottom return.

[Check the proofs and measurements](CHECKS.md) · [Reuse](../../../REUSE.md)
