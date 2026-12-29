# How a corridor prepares its own obstruction

**Liam Welsh · Field note 46 · 29 December 2026 · LRRRLLR · Prepared with OpenAI Codex**

An ordinary LLRR corridor can lay the colours that carry a diagonal passage. The diagonal passage can then cut short the growth of a square of identical corridor entrances. We can now calculate both processes from the tape.

**The same 42 turns have two global outcomes.** On LRRRLLR any such passage exhausts finite paint. Rotate the rule by two positions to RRLLRLR and the blank ant enters an infinite 42-move highway. The itinerary also persists from blank for every rule beginning with RRLLRLRRRLLRRR. The finite calculation below identifies 124 of 128 eligible literal rules through length 16 that choose this highway.

**The blank-start observation for LRRRLLR** is that a single local operation accounts for all 364 measured length increases at one kind of entrance. Across 32,111 added diagonal blocks, 32,105 have a complete 20-move corridor crossing in the right place. The other six occur in two matching groups of three. Each group leaves one cell short of a second visit. The diagonal passage accepts either value there on its final block.

**What this settles.** Lean checks an exact supply test for any number of blocks, a 92-move launch and two local operations that increase the supply. The census and its exceptions are finite replay results. A separate argument below proves a return law when the contact is deep enough inside the known square. Recurrence at unbounded scales from blank for this seven-letter rule remains open.

[Read online](https://lcww1.github.io/turmite-field-atlas/studies/corridors/launch/) · [Proofs and replay files](https://github.com/lcww1/turmite-field-atlas/tree/main/studies/corridors/launch/) · [128-rule table](https://lcww1.github.io/turmite-field-atlas/studies/corridors/launch/highways.csv) · [Reuse](https://github.com/lcww1/turmite-field-atlas/blob/main/REUSE.md)

[Next · Field note 47 on replenishment and premature return](https://lcww1.github.io/turmite-field-atlas/studies/corridors/competition/) · [Previous note on returns](https://lcww1.github.io/turmite-field-atlas/studies/corridors/returns/) · [The entrance square K](https://lcww1.github.io/turmite-field-atlas/studies/corridors/) · [Reproduction and evidence](CHECKS.md)

## 1 · How much diagonal travel is available?

Start at the origin facing north on the zero lattice. At each site read the old digit, turn according to `LRRRLLR`, add one to the digit modulo 7 and move. All times count completed moves. At the beginning of a diagonal block use u along the heading and v to its right. The 42 turns are

    RRLLRRLLRRRLLRRRLRRRRRLRRRRLLLRLRRRRLLRRLR

They move the ant by (1,1) with the same heading. One sequence of old digits producing them is `225522542225422352666306331044203331443143`. The distinction matters. The [parallel Lean study of repeated rules](https://github.com/lcww1/turmite-lean-interop/tree/786c6e50677276f6c4b04949a76c7950b96816a1/studies/diagonal-highways) separates a path from its observed colours. The seven-letter rule is primitive. Here the ambiguity arises because some cells are read only a few times.

Let R mean any of 1,2,3,6 and L any of 0,4,5. Write B for either 1 or 2. Test the following **initial** digits, before the first move.

| Sites in order | Allowed digits | Choices |
|---|---|---:|
| Core at (−3,4), (−2,2…4), (−1,1…4) | `R L 2 4 L 5 5 4` | 36 |
| Every layer before the last | `R B 2 2 2 2 2 B R` | 64 |
| Last layer | `R B 2 2 2 B B R R` | 512 |

Layer i is (i,i) plus (0,0…5), (−1,5), (−2,5), (−3,5) in that order. Its slots k = 0,…,8 lie on v−u = k. These layers are disjoint. A site belongs to layer max(u,v−5) whenever it lies in the strip and that index is nonnegative. The core lies behind layer zero.

**Exact test.** At least N ≥ 1 blocks occur if and only if the core passes, layers 0 through N−2 pass the middle row and layer N−1 passes the last row. One block reads 17 sites. After the writes, the eight sites shared with the next block must satisfy its core constraints. Intersecting these with the single-block conditions gives precisely the middle row. All later layers are untouched. Induction proves the test. See `Launch.physical`, `link` and `exact_test` in `proof/Constraints.lean`, where the parameter n denotes N−1.

To forecast the exact length when the core is ready, stop at the first layer that fails the middle row. Count that layer once if it passes the last row. For instance `111111222` contributes zero further blocks and `222221111` contributes one. This distinction shifts the position of the second kind of front by one.

There are **18,432 × 64^(N−1)** assignments on the 8+9N sites. They describe local tapes with no reachability assumption. The minimum digit sums of the three rows are 21, 14 and 12 respectively. Starting from blank therefore costs at least **14N+19 earlier departures**. Every additional layer needs nine distinct previously painted sites. This passage must eventually run out on any finitely painted tape.

Through 100,000,000,000 moves, the whole blank orbit contains 10,794,145 matching blocks, 111 old-digit words and 118,587 runs maximal at stride 42. The literal word accounts for 10,539,314 blocks. The longest run has 5,550 blocks starting at move 98,828,844,847. The test on initial digits agrees with every run length, including its first failure.

## 1a · Which rules admit this passage?

First specify a turn itinerary with a nonzero translation D after b moves and the original heading restored. For each visited cell, record the turns made there in chronological order. A finite itinerary is possible on some initial tape exactly when each of these local words occurs as a consecutive factor of the cyclic rule, allowing wraparound. Indeed a cell advances one position per departure. Choose each initial phase independently and then follow the itinerary by induction. No information about the blank start enters this argument.

For the 42 moves above, each supply lane has a particularly simple local word. Here are **all** the departure times at one site of layer i, relative to 42i. To obtain the times, take phase t of the block at coordinates (u,v) and set j = max(u,v−5). That departure reads the layer-i site at relative time t−42j. Sort these times within each lane.

| Lane k | Departure offsets | Required turns |
|---:|---|---|
| 0 | 0 | R |
| 1 | 1,41 | RR |
| 2 | 4,24,40,44 | RRLL |
| 3 | 5,25,37,45,65,69,81 | RRLLRLR |
| 4 | 8,32,36,48,60,64,68,72,80,112 | RRLLRLRRRL |
| 5 | 9,33,49,53,61,73,77,101,105,113 | RRLLRLRRRL |
| 6 | 10,34,54,58,62 | RRLLR |
| 7 | 13,57 | RR |
| 8 | 14 | R |

**Classification.** All nine words are prefixes of **A = RRLLRLRRRL**. The core sites have truncated histories. Thus the following conditions are sharp.

* Three consecutive copies already require A as a cyclic factor. Conversely, that factor permits arbitrarily many copies on suitably prepared finite tapes. Initialise each lane at the occurrence of A and the core at the phases obtained by skipping departures at negative times.
* For the 92-turn approach of section 2 followed by at least three copies, the two necessary and sufficient cyclic factors are A and **RLRRRLL**. Grouping the combined 218 departures by site and discarding words contained in longer ones leaves precisely those two. Every later layer carries only prefixes of A.
* Infinite continuation on **some finitely painted tape** requires A at **phase zero**. Eventually each new site was initially blank. Conversely a zero-phase occurrence supplies every future layer from blank, leaving only the eight initial core sites to set. Reaching the correct core from a blank start is a separate question.
* Even one complete block requires the factors LLRLR, LRLRRR and RRL. The literal 16-letter rule LRRRRRRLLLLLRRLR lacks LLRLR. It shares the corridor mechanism but cannot execute these exact 42 turns on any tape.

Through length 16, A occurs in 127 primitive cycles up to rotation, 75 of which also admit the 92-turn approach. Reflections are separate. There is one primitive cycle of length seven, represented by LRRRLLR, and no shorter one. A different blank-start behaviour is two phases away on the same cycle — start at index 2 of LRRRLLR to obtain **RRLLRLR**. The phase is decisive on blank input.

### Which eligible phases actually reach the highway?

There are 128 literal words of length at most 16 whose cyclic reading begins with A, including powers. I replayed each from blank and checked the whole future by the finite test below.

| Literal rule or group | Blank-start result |
|---|---|
| RRLLRLR | Period 42 southeast, observations repeat from move 301. Our chosen block starts at 327. |
| RRLLRLRRRLLRRR followed by any finite L/R suffix, including empty | Period 42 southeast from move 297. Our block starts at 323. |
| 124 of the 128 eligible words | This same 42-turn cycle up to cyclic shift, in one of four directions |
| RRLLRLRRRLLLRL | Period 34 southwest from 12,089 |
| RRLLRLRRRLLLRLL | Period 34 northwest from 30,413 |
| RRLLRLRRRLLLRRLR | Period 34 southwest from 13,547 |
| RRLLRLRRRLLLRRRL | Period 34 southeast from 15,006 |

Times refer to the first repetition cut for the joint translated position, heading and old colour. A heading can settle earlier. The first two rows illustrate the general result and overlap the count. These are proofs by finite calculation using `highways.py` and the argument that follows. No step bound is being extrapolated.

**Certificate.** Take the board after the proposed onset a. Let g(z) count all earlier departures at z without reduction, C(z) count departures in one proposed period, and e count earlier departures in that period at the particular phase site z. On repetition q, the raw number of prior departures is

    g(z+qD) + e + C(z+D) + … + C(z+qD).

The sum is empty at q = 0. This formula assumes only that the itinerary has been followed so far. The finite test requires the predicted old colour modulo the word length at each phase. For the diagonal unit displacements here, once z+qD has passed both finite supports along the signed horizontal coordinate, the first term is zero and the sum has stabilised. Checking up to and including that translate closes the induction. In every case the turns have no shorter cyclic period. Comparing earlier moves identifies the first valid cut. The 40,000 simulated moves in the script locate candidate cycles. Only the finite induction certifies their futures.

**An infinite class from blank.** For the 14-letter prefix in the table, the largest raw count before any departure, including the whole transient and the stabilised sums, is 13. The ant therefore consults only the first 14 letters on its entire orbit. Appending any suffix leaves all turns, read digits and positions unchanged, by induction on time. This is a sufficient family. Other literal words reach the same cycle.

As an independent check, Golly 5.0 matched the complete nonzero board and pose for RRLLRLR at moves 327, 369 and 42,327. The last endpoint is (1004,−1001) facing east.

The test uses the chronological-visit method discussed in [McNamara’s exact footprint study](https://timclicks.github.io/turmite-autoresearch/experiments/2026-12-highway-exact-footprint/) and the [parallel review of earlier highway criteria](https://github.com/lcww1/turmite-lean-interop/blob/786c6e50677276f6c4b04949a76c7950b96816a1/studies/diagonal-highways/Related-work.md). The [earlier common-prefix study](https://timclicks.github.io/turmite-autoresearch/2026/10/21/a-highway-needs-almost-nothing/) already discusses RRLLRLR families. The focus here is the link with finite passages in the other phase.

### A primitive rule can carry independent observations

Allow infinite initial paint for this paragraph only. On LRRRLLR, the continuing row permits independent choices in lanes 0,1,7,8 of sizes 4,2,2,4. Write c(i,k) for the initial value. Every infinite sequence on that 64-symbol alphabet gives the same head path. For any cut a ≥ 29, the full read trace translates with lag 42d, d positive, **if and only if**

    c(i,k) = c(i+d,k) whenever 42i + last(k) ≥ a,
    for i ≥ 0 and k = 0,1,7,8, with last = 0,41,57,14 respectively.

The variable core values have their final reads at offsets 2,15,28. Corresponding reads of a lane differ by exactly the initial phase difference modulo seven. Its last visit is therefore a necessary test, and equality there guarantees all other surviving reads of that site. All remaining phases are fixed. The 42-turn word is primitive, so an eventual positional lag must be a multiple of 42. Periodic codes of least period d give least eventual observation lag 42d. An aperiodic code, for example changing lane 0 only at square indices, gives no eventual observation lag. Unlike the repeated-rule example in the parallel work, this uses a primitive word. All that information is supplied on the initial infinite strip.

## 2 · How a launch forms

Two west-side obstructions from note 45 share the following preparation. Orient u west and v north. These are **old digits**, in time order.

| Stage | Old digits |
|---|---|
| Prepare in 43 moves | `2225422461255266630633104420333144314402554` |
| Short connection, when present | `3551000246` |
| Enter in 39 moves | `522542225422352666306331054203331443142` |

Starting at (−2,2) facing west, the first part uses 19 sites and ends at (−3,0) facing south. It prepares seven of the 15 sites used by the entry. The other eight need colour 2. The prepared patch has value 2 except for (−4,3) = 3, (−3,1) = 5, (−3,3) = 4, (−2,1) = 5 and (−2,2) = 5. The exact domain is `seed` in `Bridge.lean`.

If the first return to that patch is at (−2,1) facing north, the final 39 moves end at (0,0) facing west, with core `34245554`. Both the preparation and this entry avoid **every** supply layer. Any interval between them can change the supply while the 15 sites remain protected. In the short connection, adding just three initial zeros at (−3,−2), (−4,−2) and (−4,−1) suffices. `Launch.direct` in `Direct.lean` proves the whole 92-move route and preservation of all layers from a 30-site condition.

This gives an arbitrary-length family on prepared tapes. Use that fixed 30-site condition, N layers of 2s and zero thereafter. The launch is unchanged and exactly N blocks follow. As N grows, different lengths can agree on arbitrarily large finite squares at the preparation. Realising this family or an equivalent one at unbounded scales on the blank orbit is a further problem.

**Blank witnesses.** The exact 92 digits immediately precede 526 maximal runs, with 71 lengths from 1 to 5,155. At move 57,753,276,002 the short preparation starts. At 57,753,276,094 the ant starts the 5,155 blocks at (1185,3893) facing north. The longer connections in the two original west examples take 174 and 110 moves respectively.

| Start of 43 | Gap | Launch | Forecast after 43 | Actual blocks |
|---:|---:|---:|---:|---:|
| 23,646,870,669 | 174 | 23,646,870,925 | 2,804 | 2,804 |
| 25,396,602,517 | 110 | 25,396,602,709 | 3,764 | 3,764 |

## 3 · A corridor adds one block

Set d = v−u. Consider two possible profiles across d = 0,…,8, using the following stripe function.

    H(a,b) = 2 for a < b,    1 for a = b,    0 for a > b

The **U profile** is H(u,j). The **V profile** is H(v,j+4). For j ≥ 1 both forecast j blocks. U first fails on layer j. V admits layer j−1 as the last layer only.

The following 20 moves replace j by j+1. Subtract (j,j) from the coordinates in the table. The one extra lane on each route also needs its indicated stripe colours.

| Profile | Starting pose | Digits | Written sites | Ending pose |
|---|---|---|---|---|
| U | (1,9) along +u | `0011` five times | u = 0,1 and −1 ≤ d ≤ 8 | (1,−1) along +u |
| V | (−5,4) along −v | `1100` five times | v = 4,5 and 0 ≤ d ≤ 9 | (5,4) along −v |

<!-- sweep -->

Each route visits each of its 20 sites once, changing 1 to 2 on the old front and 0 to 1 on the next one. `Launch.unitU` and `unitV` in `Sweep.lean` check the two physical walks on arbitrary surrounding tapes. The profile identity and the exact test give the following induction on paper.

**Conditional growth law.** If the front starts at j and successive crossings occur at j,…,j+q−1, with the required side cells and no interfering writes to the profile or the protected patch, the entry can use j+q blocks. This applies to a finite strip extending through the final test. It does not require the ant to follow the same exterior path between crossings. If other moves leave the tested colours equivalent, the test still applies. The issue is how the orbit supplies the crossings and then returns to the patch.

## 4 · Every measured increase

The search starts at every occurrence of the **43 turns**, whether or not a diagonal passage follows. It counts the first return to any one of the 15 sites, including returns across a checkpoint. The 129,426 candidates include 94,038 that leave the exact prepared patch. Among those, 2,951 have no recorded first return by the endpoint and 45,753 have the required returning pose.

| After 43 versus at return | Exact 43 digits and patch | Same turns and exact patch |
|---|---:|---:|
| Required returning pose | 43,400 | 45,753 |
| Forecast stayed the same | 39,911 | 41,955 |
| Forecast decreased | 3,238 | 3,434 |
| Forecast increased | 251 | 364 |
| Positive run at the predicted time | 32,430 | 34,336 |

The left column is a subset of the right. At all 45,753 returns the forecast on the returning tape agrees with the run starting 39 moves later, counting zero if absent. These launches account for 2,542,080 blocks. No zero forecast after preparation became positive. This is an observed restriction. The proof of the entry alone permits arbitrary exterior changes to the strip.

All 364 gains began at `111111222` (338 cases) or `222221111` (26). Let A and B be the largest u and v coordinates the ant has reached relative to the fixed launch site so far. The quantity min(A,B−4) increased in all 364 intervals. Its change equals the gain in 328. Even when it increases there can be closer defects. The record coordinates alone do not determine the length.

**Crossings.** For each gain n → m we checked all intervening departures on the nine lanes and the two neighbouring lanes, through four layers past m. For each j from n to m−1 we looked for the specified 20 consecutive moves at the specified coordinates, with the required headings and old digits. There were 29,081 U crossings and 3,024 V crossings, in order and at distinct starting clocks. The six absent crossings are the final three in each of two U cases.

**An independent test of the proposed replacement.** Restrict attention to the 9m sites the entry can use. Reverse the actual departures from their independently sampled launch colours to recover the tape at preparation. Now apply only the ideal crossings projected onto those sites. Every required old digit agrees and all 364 resulting strips support at least m blocks. This calculation tests the effect of the crossings. It uses the measured m and cannot predict how many crossings the exterior will supply.

| Actual departures compared with 570,474 projected departures | Count |
|---|---:|
| Additional 2 → 3 on slot 8 or 0 of early layers | 78 |
| Additional 1 → 2 on slots 5…8 of one final layer | 4 |
| Absent 1 → 2 on slot 5 of a final layer | 2 |
| Actual total, summed over trials | 570,554 |

The ordered lists coincide after these edits, including headings and colours. The 78 early changes are at the two slots that accept any R. The four extra writes belong to the largest gain, 1,087 → 2,779, prepared at 11,113,252,572. They change the V endpoint to a layer that also passes the continuation test. The following layer then fails.

**The two missing writes.** At 556,424,020 the forecast grows 161 → 169. At 58,888,473,465 it grows 1,461 → 1,476. Relative to (m,m), restrict the used sites to u = −3,−2,−1. Both excursions have exactly the same 41 departures there. The ideal sequence has 42. Both omit the departure from (−1,4) along −v reading 1. This is slot 5 of layer m−1. The layer becomes `222221222`. A 1 is legal on the final layer but prevents another repetition. The exception explains why the same observed length can have a different stopping mechanism.

## 5 · What happens when the diagonal reaches K?

Now put the old record at (0,0) and rotate its outward direction to east, with y north. Denote the matching radius by r. The pattern K is zero for x ≥ 0. Column −1 is zero below row 0, two at row 1 and one otherwise. Farther left, the lower half has 1 in column −2 and 2 elsewhere. The upper half including row 0 has 1 on x+y = −2, 3 on x+y = 0 and 2 elsewhere.

After the outgoing 2r+1 moves, mark the square of radius r+1 about (1,−1). Take its first re-entry anywhere. Suppose the ant starts a complete 42-block at that moment T, facing east at (−r,r−2p). A block advances (1,−1) in these axes. Its leading diagonal is x+y = −2p.

**Interior return law, on paper.** Suppose p ≥ 2, r ≥ 2p+4 and the first three blocks succeed from this contact. Then precisely r−2 blocks occur from T. The ant reaches (1,−1) heading east at

    T + 42(r−2) + 4p + 50

and the largest matching K radius there is **max(2,p−1)**. The visit may have been preceded by another record elsewhere.

1. Each successive layer is relative to (−r+i,r−2p−i) with its slots extending at most three cells left and five down. Through i = r−3, its part inside the old square is 2. Indeed x ≤ −3, x+y ≤ −4 and the minimum y is −2p−2. The outgoing path misses these sites. At i = 2 only slot 8 can still be outside. Its last and continuation conditions coincide. So three blocks force the rest through i = r−3 by the exact test. At x = −2 the old 1s fail the test at slot 2.
2. The last three whole layers have all 2s. They determine all the overlap colours at the end since tracing any core site backward by at most three diagonal shifts meets a layer. The head is at (−2,2−2p). The terminal cells lie at x = −5,…,−1 with −4 ≤ y+2p ≤ 3. They are inside the known square. Reading the remaining core, the 2s and the two lower columns gives the 54 digits below. Then read `0011` exactly p−2 times and finally `0110`. The 54 moves reach (−1,3−2p) facing east. Each four-move repeat rises by two and the last four moves finish the return. The total after the blocks is 54+4(p−2)+4.
3. For p ≥ 4 all block departures satisfy x+y ≤ −2p, outside the radius p−1 square about (1,−1). The 54-move part stays at or below 3−2p. Inside the smaller square the outgoing path and remaining rail visits make exactly the K translation of [note 44](https://lcww1.github.io/turmite-field-atlas/studies/corridors/). In particular, each required negative row receives one write each at −2 and −1, and the final three departures at (−1,0), (0,0), (0,−1) complete the translation. Block i = r+1−p leaves 3 at (1−p,−1−p). No other block reaches it and the terminal route misses it. This gives the sharp defect at (−p,−p) in the new frame.
4. For p = 3 the 54-move turn sequence itself leaves 3 at the new (−3,−3). For p = 2 it leaves 4 there. In both cases the radius-two square uses only x ≥ −1 in the old frame and the correct single writes in column −1 below zero. Thus its radius is exactly two.

The 54 digits in step 2 are

    115511541125422352666306221044202231334223524300320021

**The census tests more than the interior case.** I selected entries by first contact and alignment with an actual 42-block, before looking at the next record. There are 56. All 56 have exactly the predicted number of blocks, arrival time, pose and radius. Fifteen satisfy the interior inequality. The other 41 need additional exterior colours. The replay measures those outcomes, so the interior proof alone does not cover them. Twelve of the 56 come from the specific preparation in section 2.

| Old record | r | p | Result at the predicted visit |
|---|---:|---:|---|
| West 1,750 | 59 | 11 | Radius 10 at move 724,086,281. Another west record occurred first. |
| North 2,034 | 61 | 2 | Radius 2. The projected corner falls on the return route. |
| East 2,630 | 170 | 171 | Radius 170. An aligned entry need not cause a loss. |
| West 6,943 | 1,277 | 1,264 | Radius 1,263 at move 25,396,765,903. |

At west 6,943 the long passage has already used 2,489 of its 3,764 blocks when it enters at T = 25,396,707,247. Exactly 1,275 remain. The diagonal predicts the 14-cell loss and the clock. This is one of the 41 exterior cases.

**Interaction between passages.** A leading site originally 2 is left at 3. In a later parallel crossing, an intact line of these marks obstructs every interior slot 1 through 7. Slot 8 permits 3. Thus an overlapping passage shifted toward larger u−v past such a line needs displacement at least 8, provided the overlap is on nonfinal layers and the marks have survived. This bound is sharp as a compatibility test. It allows a four-unit change in p. At North 1,965 → 1,967 the two p values are 20 and 16. At South 4,275 → 4,277 they are 322 and 318. The later crossings use `222222223` for 17 and 319 layers respectively from contact. The other 54 use all 2s. This checks compatibility with the earlier line, without assuming there were no intervening writes.

## 6 · The outstanding global question

The full launch, supply, refill and return can now be treated separately. The two west examples already had their supply at preparation. The 364 gains are a different phenomenon. None of the twelve identified launches that later hit a measured K square required an increase during the protected interval. A proof that all long passages require those increases would therefore miss a real source of obstructions.

The next useful experiment starts with **all** preparations blocked by either stripe, including failed returns. Stop at the first of three events — a completed crossing, a write that invalidates the next crossing, or an arrival at the patch. Track which event can repeat while the ant still has a route back. In parallel, trace the already present 2s backward for the long direct launches. That separates supply made before the 43 moves from supply added during the absence. The aim is a return condition stated on the current tape that survives a whole circuit.

For `LRRRRRRLLLLLRRLR` the [four-edge argument](https://github.com/lcww1/turmite-lean/tree/764a3c617c38149d0c51793cbf034d2f296c6066/studies/four-edges) and note 45 give unbounded finite corridor lengths at identical views of each fixed radius under the published computation. Unbounded square growth and absence of an infinite highway in that analysis are consistent with the mechanism here. Its certificate concerns a different rule and does not imply a seven-letter recurrence theorem.
