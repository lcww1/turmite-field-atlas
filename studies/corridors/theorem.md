# How a corridor entrance regenerates

**Liam Welsh · Field note 44 · 29 December 2026 · LRRRLLR and LRRRRRRLLLLLRRLR**

**One colour pattern, 590 different stopping times.** On the unmodified LRRRLLR blank orbit, 590 maximal corridors begin with exactly the same 3,001 × 3,001 colour square after rotation. Their lengths range from 6,026 to 8,742 turns. The same pattern occurs at large scales in the 16-letter rule as well.

The new result is a local law that explains how a long run of these entrances can grow. In one measured interval, **two rows of incoming colours** determine whether the matching radius increases again. I also found an obstruction to extending the entire circuit by the same recipe forever.

A turmite reads a cyclic word such as `LRRRLLR`. Each lattice cell holds a colour, the index of the letter it will use next. The ant turns left or right, advances that colour by one and moves one cell. A corridor is a stretch of repeated LLRR turns, which carries the ant along two parallel lines. A highway would require a translating pattern to persist forever.

[Proofs, data and replay instructions](https://github.com/lcww1/turmite-field-atlas/tree/main/studies/corridors) · [Four-edge expansion of the 16-letter rule](https://github.com/lcww1/turmite-lean/tree/764a3c617c38149d0c51793cbf034d2f296c6066/studies/four-edges)

**[Follow-up · Identical entrances with no bound on corridor length](https://lcww1.github.io/turmite-field-atlas/studies/corridors/returns/)** · The 16-letter result now holds for every radius at general maximal entrances, conditional on the published four-edge computation. The recurring squares need not have the pattern K studied below.

<!-- inspector -->

## 1 · One pattern on two blank orbits

Use the old colour to turn, increment cyclically, then advance. Both ants start at (0,0) facing north on a zero lattice. A time is the number of completed moves. A strict directional record is the first attainment of a new extreme coordinate on one side. At such a record put the new head at (0,0) and rotate the outward direction to east, with y pointing to its left. All positions in the table are compared with that fixed orientation. The rule and the clock are external to the view.

Consider records reached by an RL launch. The preceding L prevents extending the LLRR sequence to the left. At the new line the first two turns are LL. If s is the number of successive R sites starting at (−1,1) along +y, each two of these sites allow another fresh LL. An unpaired last R counts once. Thus the exact maximal length is **2s + 2 − (s mod 2)**. The first wrong turn is excluded. The old line has only finite paint, so s is finite.

Here is the common array K, with the first applicable condition taking precedence. The diagonal marks distinguish it from a uniform edge.

| Region | Old colour |
|---|---|
| x ≥ 0 | 0 |
| x = −1 | 0 below row 0, 2 at row 1, 1 otherwise |
| x ≤ −2 and y < 0 | 1 on x = −2, 2 farther in |
| x ≤ −2 and y ≥ 0 | 1 on x+y = −2, 3 on x+y = 0, 2 elsewhere |

In the census, include an entrance if its **entire** square of radius r equals K. Compare old colours exactly, including cells the ant never reads in the corridor. The counts below give distinct lengths within each rule, with no inference about frequencies beyond the samples.

| Radius r | Side length | LRRRLLR | LRRRRRRLLLLLRRLR | Lengths common to both |
|---:|---:|---:|---:|---:|
| 500 | 1,001 | 2,842 | 4,277 | 1,712 |
| 1,000 | 2,001 | 1,782 | 1,211 | 1,209 |
| 1,250 | 2,501 | 1,309 | 961 | 787 |
| 1,311 | 2,623 | 779 | 900 | 689 |
| 1,500 | 3,001 | 590 | 0 | 0 |
| 1,800 | 3,601 | 76 | 0 | 0 |
| 1,874 | 3,749 | 2 | 0 | 0 |

The respective samples cover **100,000,000,000** and **10,652,305,407** moves. All 961 longer-rule examples at radius 1,250 occur within the first 4,265,092,644 moves. The table uses the same K on the two lattices. It does not require comparing across different rules to obtain ambiguity.

**A direct pair.** At 65,324,913,786 and 65,325,740,256, LRRRLLR reaches north levels 9,259 and 9,260 at world coordinates (−449,9259) and (−448,9260), both facing north. The squares agree through radius 1,874. At relative (−1872,1875) the values are 3 and 2. The corridors stop after 7,522 and 7,526 turns, respectively, at the first inner zero. Golly 5.0 checked both clipped trajectories at three endpoints each.

**A reduction for every radius.** For words of length at least four with prefix LRR, K through radius r ≥ 1 forces at least 2r+1 turns of LLRR starting at a record. At row r the remaining part of the next pair may depend on the exterior. Thus unbounded K radii along RL launches on a single blank orbit suffice for arbitrarily large identical entrances with arbitrarily different finite lengths. For any fixed radius, keep choosing larger occurrences. The lengths cannot all stay bounded.

## 2 · A two-row transition for the rule family

Let x point outwards, and let two consecutive rows be 0 and 1. On row 0 the last painted point is at a, on row 1 at b. Require a and b of the same parity. The input conditions are as follows.

* Both tips are colour 1. On the longer row, every site strictly beyond the shorter tip through the longer tip is 1.
* Everything beyond each tip is 0 on its own row. All remaining colours can be arbitrary.
* The ant is at (a,0) heading north.

**Transition theorem.** For every cyclic word beginning LRR, the ant exits at (b,2) heading north after exactly **4 + 2|a−b|** moves. Both rows extend to

    H = 1 + max(a,b).

On each row every cell beyond its original tip through H is now 1. All cells beyond H remain 0. No third row is read. The number of moves also equals twice the number of newly painted sites.

For b ≥ a the ant turns right, then crosses (b−a)/2 two-column blocks using LRRL. At the outermost column it makes LL and returns to the upper tip for one final R. For a ≥ b it makes the first R and the outer LL immediately, then crosses the same number of blocks inward by LRRL and finishes on R. The upper tip can require a second R, which is precisely where the second R in the prefix matters. The proof in `Wave.tile` checks the individual steps and the outgoing tape.

### Composition and collision

Adjacent transitions on disjoint row pairs concatenate because the exit coordinate equals the next entry coordinate. In the following pass the pairing shifts by one row. Suppose the old successive heights are a,b,c. The two new rows straddling b have fresh intervals beginning just beyond b and ending at 1+max(a,b) and 1+max(b,c). This supplies exactly the longer wall needed for the next transition. Parity is preserved. `Wave.stitch` and `Wave.next` check this implication. It requires a return to the specified entry pose with the relevant colours preserved.

Let H(t,i) denote heights indexed so the parents of i are i and i+1. In a region of such passes,

    H(t+1,i) = 1 + max(H(t,i), H(t,i+1))
    H(n,i)   = n + max{H(0,i), …, H(0,i+n)}.

The second identity follows by induction on the shrinking interval of dependencies. In particular, a maximum at j over j−n through j+n generates **n+1 equal adjacent heights** at j−n through j, if the intervening transitions are supplied. The endpoints can include a collision of rising and falling steps. A flat sequence of consecutive tile passages gives the repeating RLLR phase of the corridor. The proof is local, so the remainder of the boundary may be irregular.

This gives a second sufficient route to unbounded corridors. Find regions of arbitrarily large depth centred on a maximum, with the entries and untouched walls just specified. No global synchronisation of the four sides is needed for this implication.

## 3 · Why the west chain lasts longer than its record sequence

A sweep of p pairs begins at (x,z) facing out and consists of p fresh-looking 00 pairs at successive heights z,z+2,… separated by RR. Here 00 specifies the observed old colours. A cell may have cycled before. Initial sweeps on strict records are genuinely fresh. After its last LL, consider the two intervals

    old line x       z through z+2p−1    all 1
    new line x+1     z−1 through z+2p    all 0.

If this condition holds, start monitoring after those last two moves. Either of the following first contacts guarantees at least p+1 consecutive 00 pairs starting at (x+1,z−1).

1. Enter (x,z) heading out, with an L available just below it. The ant turns R and L to reach the new line. The old bottom is now 2 and can still turn R.
2. Enter (x+1,z−1) directly heading out. The old bottom is still 1.

In either case the remaining old cells all supply R. Other parts of the plane are irrelevant up to the end of these pairs. The second contact can be in the middle of a still longer sweep.

The replay considered 333,980 sweeps with at least four pairs and another 114 small initial sweeps. Among the 39,404 completed record transitions, the first-contact counts were as follows.

| First contact | Next initial width increases | Next initial width stays or falls |
|---|---:|---:|
| Old bottom with L below | 35,801 | 99 |
| New bottom directly | 1,165 | 14 |
| Other contact | 1,039 | 1,286 |

In **all 113** cases in the first two rows of the right column, the next line was reached elsewhere first. The guaranteed sweep was still painted later. This is a sufficient first-contact test. Additional recoveries can occur after interference.

### When a drop in the first sweep hides a later recovery

On the north side, levels 639–650 receive twelve consecutive old-bottom returns. Level 651 first receives an arrival 24 sites above the bottom. A right edge is exhausted and the width drops from 14 to 2. At levels 652 and 653, separate later sweeps paint 12 and 13 pairs below the first sweep. By level 654 the initial width is 17 again.

On the west side, the first sweep at level 7,083 has 2,793 pairs. The next initial sweep has only 166. But the first contact with the protected strip at time **26,368,360,933** is exactly the required old-bottom arrival. Two moves later, the ant starts 2,794 pairs at level 7,084.

Following the translated strips instead of counting only the first arrival gives the exact sequence

    west level X     4,292 through 7,316
    first y          5,967 − X
    pairs            X − 4,290.

There are **3,025 consecutive sweeps**, including 158 that are secondary at their level. The first 3,023 transitions all use the old-bottom return with colour 0 below it. At 7,315 the first contact is four sites higher, but two RR reflections leave sufficient capacity and the width still increases. At 7,316 the first contact is two sites higher. The exact growing sequence ends at 3,026 pairs. A different 3,023-pair sweep starts at 31,522,562,761 on the next line.

These observations isolate the reason the record counts 12 and 2,791 diverge. The north return strikes an internal edge early. The west return continues at the bottom even while other components take the record. The outstanding question is what keeps delivering that return from the interior.


## 4 · Why two incoming rows matter

Measured from one entrance to the next, the head displacement is (+1,−1). Let D(x,y) count departures during the interval in the old coordinates. Define the following array B, zero away from the listed sites.

| Rows | Nonzero B |
|---|---|
| y ≥ 0 | One at x = −1 and 0, with a second departure at (0,0) |
| y < 0 | One at x = −2 and −1, with an additional departure at (0,−1) |

The outgoing sweep and the lower return together make this pattern. Direct substitution, checked in `Wave.translation`, gives

    K(x,y) + B(x,y) = K(x−1,y+1).

The target square of radius r+1 lies in the old coordinates −r ≤ x ≤ r+2 and −r−2 ≤ y ≤ r. Its portion with x ≥ 0 was fresh at entry. Apart from the old radius-r square, **only y = −r−2 and −r−1 with −r ≤ x < 0** need checking. If those two rows agree and the departures equal B in the target, the new square agrees with K through radius r+1. `Wave.enlarge` verifies this sufficient condition. Even more generally, any old colour error plus the departure error D−B is exactly the new error at (x−1,y+1), modulo the period. This allows cancellation.

**Physical check on 792 successive west intervals.** At level 6,082 the radius is 750. The first 527 intervals have both incoming rows correct and exactly the prescribed counts. The matching radius reaches 1,277 at level 6,609. In all 265 subsequent intervals through the departure from 6,873 the counts are still exact. Each time exactly one incoming cell has colour 4 instead of 2 at (−1277,−1279). It becomes (−1278,−1278) at the new entrance. This keeps the radius at 1,277 while the width continues to grow. The cell capping the view need never be read by the corridor.

## 5 · A repeating pair of circuits and its failure

How long does the entire route between successive growing entrances repeat? Start the clock at west level 6,082, time **24,795,324,935**. Each interval to the next west record passes through the other sides. For pair k beginning at west level 6,082+2k, two fixed lists of repeated colour blocks give the full read history. The multiplicities are linear in k. The schedules were extracted from the first two pairs, then compared byte for byte against the rest of the measured sequence.

| Quantity | First circuit | Second circuit |
|---|---:|---:|
| Number of moves | 97,326 + 32k | 186,394 − 112k |
| Minimum active-face height | 6,064 + 2k | 3,597 + 6k |
| West width at entry | 1,792 + 2k | 1,793 + 2k |

Both timing formulas and face minima hold for k = 0,…,393. The pair shortens by 80 moves each time even as its west entrance widens. Face height is the maximum absolute coordinate of (x+[heading S or W], y+[heading E or S]) in the world frame. Each circuit is measured from its initial record inclusive to its final record exclusive.

The two lists in `schedule.json` specify literal colour strings followed by a block repeated a+bk times. Among the variable blocks in the second circuit, the number of repetitions of 3434 falls by two and the number of repetitions of a 34-move passage falls by four per pair. This is a finite schedule with a decreasing resource. The following tests locate much earlier obstructions than simply waiting for a repetition count to reach zero.

* **393 pairs, 105,339,720 moves.** Every old colour matches. In the next pair 92 colours disagree, all with the same effect on the turn.
* **394 pairs, 105,592,000 moves.** Every turn still matches. In fact the movements agree for 105,759,441 moves from the start.
* **First wrong turn.** At time 24,901,084,376 the site (6064,−1248) is reached heading south. Colour 4 gives L instead of the predicted R on 3. The second circuit starting at 6,871 takes 171,334 instead of 142,266 moves. The west width still grows.

### The 92-cell diagonal

At times 24,900,832,582 + 34j with 0 ≤ j ≤ 91, the sites (5973+j,−1339+j) read 3 where 2 was predicted. These are their first visits since the start of the schedule. Both give R. The predicted route later asks to read the same sites in reverse order, starting with j = 91, two moves apart. The extra write has left 4 where 3 was expected, so that first revisit breaks the schedule.

In a prepared tape at level 6,082, keeping the movement through all 92 revisits requires changing **all 92** starting colours on that diagonal. Each original 3 would supply RL where RR is needed. Changing each to 1 supplies RR and keeps its bit in β = 0010111. Here β is a binary label on the seven colours, indexed from zero. A site is represented by the edge joining the two diagonally opposite faces of the selected checkerboard colour incident to it (even coordinate sum at the lower left corner). The additional parity test asks that changed bits have even degree at every selected face. This is a sharp minimum in that fixed-route experiment. At 24,901,084,768 the predicted third visit to j = 1 requires RRL, forcing starting colour 2 and hence a bit change. With only these 92 sites available, the changed bits form a subset of a simple path between selected faces. No nonempty subset has even degree everywhere. A parity-preserving continuation therefore needs further sites. A 93rd site independently requires a turn change two moves later.

### Why free preparation also runs out

Allow an arbitrary initial colour at every site, without parity restrictions. At each visit keep the phases still compatible with the required turn and rotate them one place. This is an exact test of a fixed movement sequence because each site's constraints involve only its own successive visits.

The first colour contradiction on the extrapolated schedule occurs at 24,905,361,724. The first **movement** contradiction is 78 moves later, at **24,905,361,802**, during the circuit starting at 6,905. These are schedule clocks after the real orbit has diverged. There are 110,036,867 feasible moves from the chosen start. At site (6079,−1445) the successive requested turns are

    24,795,654,682    L
    24,795,752,050    R
    24,905,361,798    R
    24,905,361,802    L

LRR can only begin at colour 0 of LRRRLLR. Its next turn must be R. `Wave.four_visits` verifies this obstruction. The LRRL here consists of four reads **at one site**. An LRRL corridor visits different sites. No alteration to the seed alone can sustain this particular movement schedule past that point. Another route can regenerate the same local entrance. This obstruction is specific to the choice of rule. In the 16-letter word, colours 11 through 14 do give LRRL.

## 6 · What transferred from the latest Lean work

Related results are available at [project revision 764a3c6](https://github.com/lcww1/turmite-lean/tree/764a3c617c38149d0c51793cbf034d2f296c6066).

* The [record-excursion proof](https://github.com/lcww1/turmite-lean/tree/764a3c617c38149d0c51793cbf034d2f296c6066/studies/record-excursions) bounds the number of record-setting home intervals of LLRRL. Their individual gains remain a separate issue. Here separating the first record from all sweeps on the same line recovered the 158 secondary members of the west sequence. Measuring the minimum face height also exposed the two different circuit laws.
* The [home-trip reductions](https://github.com/lcww1/turmite-lean/blob/764a3c617c38149d0c51793cbf034d2f296c6066/studies/home-trips/PROOF.md) distinguish a sufficient local assignment from the global inequality. They establish six early instances and give counterexamples to narrower tests. This suggested testing a local strip condition at a time when its demand is fixed. The two-row count here follows from the geometry of the translating square. No uniform home-trip bound has been assumed.
* The earlier square-growth work for the 16-letter rule motivated keeping the visit order as passages stretch. The 92-cell example demonstrates why matching the current turn word alone cannot certify that order indefinitely. The computer-assisted square growth and no-infinite-highway result for that rule is unchanged.

**Status.** Lean 4.34.1 replays the two-row transition, recombination, conditional height law, local maximum consequence, template translation, radius extension and four-visit obstruction. The physical data, exact clocks, schedule extraction, parity argument and classification of the returns are separate calculations and arguments. Neither census proves arbitrarily large radii from blank.

**Next test.** Keep the west entrance and the two incoming rows as the quantities to propagate. Cut each exterior excursion at its last exit from the upper part of the target and its first entry into the lower part. Determine when those excursions introduce a new colour error or alter the required departure counts. The schedule fails inside a region where both the local counts and the growing west sweep survive. Proving that successive returns can preserve this smaller set of conditions is the promising route to an induction.
