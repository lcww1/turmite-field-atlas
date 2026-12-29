# When a replenished corridor fails to launch

**Liam Welsh · Field note 47 · 29 December 2026 · LRRRLLR · Prepared with OpenAI Codex**

A corridor can gain 1,331 diagonal blocks and still come home with just eight. It can also appear to miss its entrance and run the entire predicted distance from the opposite heading. Both happen in the same blank orbit.

[Field note 46](https://lcww1.github.io/turmite-field-atlas/studies/corridors/launch/) followed the 364 increases that reached a particular entrance. Here the search starts **before the outcome is known**. It includes every preparation with the same patch and either obstructing stripe, including those that lose supply or come back elsewhere.

Three questions matter. How much of the original supply survives? Does the front advance before the ant returns? Can the ant use the supply when it arrives? The first two admit a compact test on the observed history. The third required enlarging the definition of an entrance.

[Explore all 1,785 preparations](https://lcww1.github.io/turmite-field-atlas/studies/corridors/competition/#explorer) · [Source and proofs](https://github.com/lcww1/turmite-field-atlas/tree/main/studies/corridors/competition) · [Download the case table](competition.csv)

## 1 · A race with four possible first events

On the first 100 billion moves from blank, 1,785 preparations have the exact patch and a stripe. The table counts preparations, including overlapping intervals. “Capacity” is the number of diagonal blocks available if the launch core is ready. Gain and loss compare first return with the end of preparation.

| First event during the absence | Gain | Same | Loss | Total |
|---|---:|---:|---:|---:|
| Return to the protected patch | 0 | 1,047 | 0 | 1,047 |
| Complete the first 20-move crossing | 607 | 0 | 76 | 683 |
| Invalidate part of the original supply | 0 | 0 | 49 | 49 |
| Meet the crossing strip in another way | 1 | 0 | 5 | 6 |
| **All** | **608** | **1,047** | **130** | **1,785** |

Early return preserves what is already there in all 1,047 cases. Completing a crossing first still leaves **76 losses**. A further 17 complete that crossing after damage. In all, 81 of the 130 losses pass through a capacity greater than their starting value.

One gain bypasses the usual first crossing. At move 1,994,997,521 the preparation begins with 231 blocks available. The first encounter deviates from the 20-move pattern, yet the returning supply is 234 and a 53-move entry uses all 234.

<!-- inspector -->

### Two observations suffice on this sample

Let n be capacity immediately after preparation. Watch the original layers 0 through n−1 until first contact with the patch. A write is timed by its departure, before the colour changes.

1. If either outside lane of any original layer changes **3 → 4**, predict loss, even if replenishment has occurred.
2. Otherwise watch one site. For stripe U use lane 2 of layer n. For stripe V use lane 5 of layer n−1. A **1 → 2** there predicts gain. No visit predicts unchanged capacity.

This classifies all 1,785 intervals and also the 30 stripe intervals with a different prepared patch (3 gains, 25 unchanged, 2 losses). In the undamaged sample the probe is written at most once. The other deficient sites on that part of the stripe change with it. The rule was derived from these histories. Its sufficiency is empirical and it requires observing the absence. It cannot yet predict the outcome at departure.

**What is proved.** Both outside lanes must read a right-turn colour on every used layer. A 4 there immediately excludes that length. Extending a positive length n requires a 2 at both indicated probe positions. These are consequences of the exact length test, formalised in `Boundary.lean`. Nothing in those facts prevents a later repair.

### Where the 130 losses begin

Every first damaging write in this group is the outside change above, 64 on lane 0 and 66 on lane 8. In 127 cases the colour started at 2 and a first pass left a still admissible 3. In three cases the 3 was already present. Of the 127 paired visits, 63 are exactly 24 moves apart. In 48 the visits are phases 9 and 33 of a competing 42-move passage, counting from zero.

At contact, **20** of the initially damaged sites are again right-turn colours. Tracking the complete set of bad sites after every subsequent write shows that none of the 130 ever regains the whole original capacity before contact.

| Preparation starts | Initial | Peak | At contact | What actually happens |
|---|---:|---:|---:|---|
| 19,714,950,471 | 2,192 | 3,523 | 8 | Site 0, then eight ordinary blocks |
| 81,937,455,970 | 4,407 | 4,647 | 0 | Standard entrance, empty supply |
| 23,771,117,418 | 192 | 192 | 0 | Standard entrance, one block 68 moves after the empty launch pose |

In the second example the ant completes 238 successive crossings. Then it writes **every lane-0 site of the original supply** from layer 4,406 down to 0, each time turning 3 into 4. Layer i is hit at move 93,546,085,454 + 2(4,406−i). The last hit is at 93,546,094,266. The ant reaches the right entrance at 93,568,941,571. The route home is intact and the supply is gone.

The third example is the only later ordinary success among the twelve standard contacts with zero capacity here. The empty pose is at 23,771,126,294 and the single block starts at 23,771,126,362. Conclusions about loss before contact need a time limit.

## 2 · What counts as a return?

The standard contact, site 2 facing +v, occurs 1,089 times. The fixed 39-move route yields 364 longer, 691 unchanged positive and 22 shorter positive runs. Twelve have zero available at the launch pose, including the one that started empty.

For the **696 other contacts**, track the first subsequent visit to the proposed origin with the proposed heading. There are 433 positive launches, 204 failed core tests, 50 ready cores with no supply and nine poses unseen by the cutoff. Of the 433, 384 use precisely the capacity at contact, 45 use more and four use less. The remaining 263 show no later ordinary maximal run starting at that pose in the record. This last observation is specific to the stripes. Across the wider 45,334 nonstandard contacts, 39 launch later after missing the first opportunity.

**Four proved routes.** Two paths from site 0 take 53 moves each and two from site 10 take 62. Each has an exact finite test on the side cells, restores the core and leaves every supply layer untouched. These four account for 238 nonstandard contacts, including 233 positive launches and five empty returns. For example, at site 0 facing +v both routes require 6 at (−2,0), 1 or 2 at (−2,−1) and right-turn colours at (−1,−2), (0,−2) and (0,−1). At (−1,−1), 4 gives the first route and 3 gives the second. See `Returns.lean` for all masks and theorems.

### The opposite-heading entrance

Examine the movement immediately before a run that seems to start one layer too late. In the relevant cases the previous 42 moves visit **exactly the sites of the missing block in the same order**. Only the first turn changes.

    usual       RRLLRRLLRRRLLRRRLRRRRRLRRRRLLLRLRRRRLLRRLR
    opposite    LRLLRRLLRRRLLRRRLRRRRRLRRRRLLLRLRRRRLLRRLR

**Theorem.** Start at the proposed origin facing −u on a left digit (0, 4 or 5). For the opposite word followed by any number of ordinary blocks, apply the ordinary test with only the origin treated as a right digit. The resulting length test is necessary and sufficient.

**Proof.** Turning left from −u and right from +u both lead one step along +v. All subsequent reads of the first block agree because its departure at the origin is unique. Its final pose is (1,1) along +u. The actual digit left at the origin can differ. Every cell in the next core and in all later layers has v ≥ 1, so this difference cannot affect subsequent blocks. The comparison tape enters the proof only. `Reversed.lean` proves the physical block and the equivalence for every positive tail. The zero-tail case follows from `flipped` and the one-block test.

Across the entire orbit prefix, 3,620 of 118,587 maximal ordinary runs have this preceding block. Its old digit is 4 in 1,889 cases, 5 in 1,417 and 0 in 314. The longest such combined passage has 4,852 blocks. Looking back from ordinary runs requires at least one ordinary block after the opposite one. Isolated opposite blocks are outside this count.

### Reassessing the 608 gains

Count an ordinary maximal start at the proposed pose first. Only if absent, look for the opposite entrance at the same site with an ordinary tail. Both searches run from contact to the observation limit.

| First contact | Gains | Ordinary | Opposite only | Neither seen |
|---|---:|---:|---:|---:|
| 2, +v | 364 | 364 | 0 | 0 |
| 0, +v | 83 | 55 | 16 | 12 |
| 10, +u | 99 | 90 | 1 | 8 |
| 12, +v | 25 | 0 | 1 | 24 |
| 13, +u | 37 | 21 | 0 | 16 |
| **Total** | **608** | **530** | **18** | **60** |

In 15 of the 18 the opposite route gives exactly the first-contact length. Three are longer. For preparation 197,654,307 the supply grows from 582 to 584. At 197,841,819 the ant faces backwards on colour 4. After the first block, the ordinary run begins at 197,841,861 with 583 blocks left. Counting the two parts recovers all 584.

Site 12 at (−4,3) is the sharpest remaining contrast. Among its 25 gains, 20 first touch layer zero on lane 8, three on lane 0 and two on lane 2. In 22 the entire forecast length still holds at that touch. By the first visit with the ordinary launch pose, all 24 observed poses have both a failed core and zero capacity. One ordinary pose remains unseen. Yet preparation **7,150,907,624** yields all 1,108 blocks from the opposite heading at 7,151,467,540. Four other site-12 preparations with unchanged capacity use the ordinary entrance.

These are same-site matches over a finite interval. A later passage may use paint replaced in the meantime. Matching lengths alone cannot demonstrate uninterrupted preservation or causal descent.

### The eight parallel passages

Among the 24 unresolved site-12 gains, eight have a strikingly similar diversion. Take the first ordinary maximal run beginning in the 1,024 moves after contact. In these eight examples it starts at **(−4,4)**, parallel to the intended run. Seven start after 47 moves and one after 51. Six run for m+4 blocks and two for m−4. Here m is the capacity at contact.

The approach misses the original supply entirely. The new lane 0 is the old lane 8. Every other departure has v−u greater than 8 because the 42-move block departs its own lane 0 only at the origin. Thus block j ≥ 1, counting from zero, touches just lane 8 of old layer j−1. This proves the overlap formula for any such parallel passage. All **8,447** overlaps with the available layers in these eight histories read 2 and leave 3. Each passage leaves capacity m intact. It also makes a second visit to that edge dangerous.

A separate replay starts its damage test afresh at contact and follows each of the 25 site-12 gains to the ordinary launch pose or for two billion further moves, whichever comes first. All 25 show a violation. Fourteen begin on lane 8, seven on lane 7, two on lane 2 and two on lane 0. Only one first violation lies beyond layer zero. **All eight parallel cases** first lose capacity after the parallel passage, on lane 8 of layer zero, with 3 → 4 along +u.

For instance, preparation 201,610,106 grows from 493 to 581. The parallel run of 585 blocks starts at 241,018,194 and ends at 241,042,764. The first loss is 42,444 moves later at 241,085,208. The preparation reaches the ordinary pose at 241,353,250 with no supply left.

### One damaged edge can become a usable entrance

A second independent timing check follows the 18 opposite-only gains from contact to opposite launch. **All 18** first violate the original contact capacity by arriving along −u at lane 0 of layer zero, reading 3 and leaving 4. This is the launch cell. The delay from that write to opposite entry ranges from 16 to 1,552,890,116 moves. In the site-12 success the write is at 7,151,467,472, exactly 68 moves before opposite entry.

There is a simple mathematical distinction here. At a **first** violation of this kind, the other required digits still pass for the contact length. Hence the entire supply immediately passes the opposite-heading test, conditional on a suitable core. A first 3 → 4 at lane 8 of layer zero invalidates **both** orientations at that site. This follows because reversing the approach changes only the origin test. The first change creates an opportunity. It does not force the ant to take it. Preparation 39,921,056,831 also breaks first at lane 0 of layer zero, yet neither qualifying entry is observed at that site.

For any L/R rule the same argument applies to a prescribed path whenever it departs the launch site once and never needs it again during the proposed continuation. Reverse the incoming heading and interchange the first turn. The next pose is identical, and only the digit at the site left behind can differ. The blank orbit must still provide that heading, the complementary digit and the rest of the entrance together.

## 3 · Why only seven kinds of first damage?

**Definitions.** At time zero the ant faces north on a zero tape at the global origin. Read, turn by `LRRRLLR`, increment modulo seven and move. The clock counts completed moves. In the proposed launch frame u points forward and v right. Relative headings 0, 1, 2, 3 mean +u, +v, −u, −v.

Start at (−2,2) facing +u at time t. Accept the turns generated by `2225422461255266630633104420333144314402554`, including other digits giving those turns. At t+43 the ant is at (−3,0) facing −v. Require `225522422254322` on the following 15 sites numbered from 0.

    (−1,0) (−1,1) (−2,1) (−2,2) (−1,2)
    (−1,3) (−2,3) (−2,4) (−1,4) (−3,2)
    (−3,1) (−3,3) (−4,3) (−4,4) (−3,4)

The absence covers departures from t+43 up to but excluding the first contact r with this set. The core test uses `R L 2 4 L 5 5 4` on sites 14, 3, 6, 7, 1, 4, 5, 8 in order. Here R = {1,2,3,6}, L = {0,4,5} and B = {1,2}.

Lane k of layer i is at (i + min(0,5−k), i + min(k,5)) for i ≥ 0, k = 0,…,8. The exact test of note 46 requires `RB22222BR` for each continuing layer and `RB222BBRR` for the last. Stop at the first layer failing the continuing test. Include it once if the last test passes. This gives capacity n at t+43 and m at r, independently of the current core.

The stripe sample selects a stopping layer of `111111222` at i = n (U) or `222221111` at i = n−1 (V). At stage j starting with j = n, the U crossing reads `0011` five times on u = j,j+1 starting at (j+1,j+9) along +u. V reads `1100` five times on v = j+4,j+5 starting at (j−5,j+4) along −v. Require the exact next 20 consecutive departures at first touch of the indicated strip. Increase j for each completed stage. There may be arbitrary gaps between stages.

**Geometric argument.** Suppose n > 0. Until a write violates the original length test, all entries from outside the original 9n sites have the following possibilities. Parity forces a heading parallel to u on even k = v−u and parallel to v on odd k. This holds at departure and both parities alternate. The near end is sealed because entering there would require a departure from (−1,0), (−1,2), (−1,4) or (−2,4) inside the protected patch.

* On lane 0 an arrival along −u turns outwards. The same holds on lane 8 along +u. Each requires R and breaks the test on old 3 or 6.
* At the far end a direct arrival on lane 2 or 4 along −u must read 2 and breaks the test immediately. On lane 5 along −v it reads B and exits in the +u direction, breaking the test only on 2.
* The other far-end arrival is lane 7 along −v. Old 3 or 6 breaks the test there. Old 1 or 2 turns onto lane 6 along +u, where 2 breaks the test and 1 exits along +v safely.

These are all exterior predecessors by the coordinate formula. Each surviving visit exits after one or two steps, so the enumeration applies afresh until first damage. This proves the restriction on location and heading. The frequencies and the absence of old 6 in the table are observations.

| Lane | Incoming | Old digit seen | First violations |
|---:|---|---:|---:|
| 0 | −u | 3 | 2,332 |
| 2 | −u | 2 | 272 |
| 4 | −u | 2 | 346 |
| 5 | −v | 2 | 5,252 |
| 6 | +u | 2 | 2,788 |
| 7 | −v | 3 | 1 |
| 8 | +u | 3 | 1,925 |

Of 129,426 turn preparations, 94,038 leave the exact patch. Exclude 2,951 without a recorded contact. Of the **91,087** completed intervals, 68,928 start positive and 22,159 empty. There are 77,563 unchanged, 608 gains and 12,916 losses. Every gain is in the stripe sample. In this wider population a first violation occurs exactly for the final losses. Only 4,257 start on the outside lanes, though 8,107 eventually show the outside 3 → 4. This is why the two-observation test needs the stripe restriction.

The sole lane-7 case starts at 8,131,039,682 with seven blocks and last layer `222222132`. At 8,204,021,623 lane 7 on layer 6 changes 3 → 4. Lane 8 suffers the outside change 2,305 moves later. Contact at 8,293,439,404 leaves three blocks.

## 4 · Where the direct launches get their supply

The 526 literal 92-move approaches of note 46 use a short connection. Their supply is already present. For each one, take every earlier departure on the 9n supply sites from blank to t, in order. Compare layer, lane, incoming heading and old colour with an advancing family of 20-move crossings, retaining only events on those sites. Include both directions for each axis. These are projections, so elapsed time and all intervening exterior moves are unconstrained.

| Projected history | Cases |
|---|---:|
| Exact U increasing | 315 |
| Exact U decreasing | 15 |
| Exact V increasing | 16 |
| Exact V decreasing | 168 |
| U increasing with one missing write | 7 |
| Exact order with extra lane-8 writes | 4 |
| One short detour | 1 |

Across 586,729 departures, **514 of 526** histories match in full, with two visits per site. All seven short histories omit the same tuple (n−1, 5, −v, 1). The last-layer test admits the resulting 1. The extra writes only make 2 → 3 on lane 8. The detour at 91,829,073,779 replaces three events by four on a length-12 supply. The exact replacement is in `origins.py`.

Of the seven direct launches at length at least 1,000, six match exactly, including the 5,155-block case. The seventh, starting preparation at 23,142,303,630, omits that same write. This connects long direct launches and replenishment to the same local crossing pattern on different time scales.

## 5 · What remains to prove

The next target is a condition that survives a complete circuit. Compare the two site-12 gains that damage the launch cell first. In one case the ant returns along −u after 68 moves and uses 1,108 blocks. In the other it reaches the ordinary pose only 16 moves after damage with a failed core. Trace the eight core sites and the other eight lanes of layer zero between damage and return. A useful induction needs the ant to preserve the remaining supply, finish the core and choose the matching heading before it destroys a second required digit.

Neither the observed absence of full repair nor the two-observation rule is a theorem about all future blank preparations. A passage of arbitrary length on a suitable tape still leaves the question of unbounded regeneration from blank open. This study concerns the seven-letter rule. The square-growth and no-infinite-highway conclusions for `LRRRRRRLLLLLRRLR` are separate.

## Evidence and reproduction

The [published starting point](https://github.com/lcww1/turmite-field-atlas/tree/83cedd8cb03c70e67af6182ded2731e0b716a438/studies/corridors/launch) supplies the preparation records, launch census and earlier proofs. This directory includes the required inputs. `check.sh` recomputes all six data tables and compares the receipt from the compressed traces. Use Bash, Python 3.10 or later and the zstd command. Add `--lean` with Lean 4.34.1 for all six modules and exact kernel replay. `verification.log` records that run. The geometric enumeration above is a written proof. The census is computational evidence.

    bash check.sh
    bash check.sh --lean

For a much longer independent regeneration of the new traces, run `bash rebuild.sh NEW_DIRECTORY` on a 64-bit Linux system with a C++17 compiler and libzstd headers. This starts from blank, checks billion-move anchors, then replays four instrumented scans against the supplied preparation and run indices plus two focused searches for damage after contact. An optional second argument names an existing compatible snapshot directory. The traces were generated in segments. The serial driver is supplied for reproduction and has not itself been run end to end. To rebuild this page use `python3 page.py` with Python-Markdown.

[Preparation table](competition.csv) · [Opposite entries](reversed.csv) · [Direct histories](origins.csv) · [Site 12](site12.csv) · [Parallel passages](parallel.csv) · [Damage before entry](before.csv)

* `competition.csv` gives the 1,785 intervals. Clocks are absolute. “Final” is capacity at contact. “Peak” and “low” include both endpoints. First event codes are cross, return, damage and other. Route is a recognised path or a dash. First pose records launch, failed core, empty supply or unseen. Launch and length refer to the first subsequent ordinary maximal run at the proposed pose. Opposite starts are listed only when the ordinary search failed. Empty fields indicate no recorded match.
* `reversed.csv` lists all 3,620 opposite entries with an ordinary tail. Coordinates are absolute, x east, y north. Ordinary headings count clockwise from north starting at zero. The actual first heading is two quarter-turns away. Length includes the opposite block.
* `site12.csv` gives first damage after contact in the 25 site-12 gains. The phase column is populated when the write falls inside a maximal ordinary run. `parallel.csv` gives the eight parallel passages. `before.csv` times the first violation and the wait before each opposite-only gain.
* `origins.csv` lists every direct history by preparation time, length, axis, match type and number of prior departures. `data/` holds the chronological evidence, `base/` the earlier inputs, `work/` the scans and audits, and `proof/` the Lean sources.
