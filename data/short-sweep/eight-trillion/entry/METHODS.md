# Prospective 272-turn comparison

This experiment concerns one ant on a square lattice. Its estimates apply to the sampled rules. The [registration](REGISTRATION.md) was fixed before looking up a new sampled outcome. The [prior comparison](https://github.com/lcww1/turmite-field-atlas/tree/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion/entry) suggested that the number of required site changes might be more informative than the length of a failed approach. That was a retrospective observation on single-letter variants of successful 188-turn or 252-turn rules. The target and the method of sampling are different here.

## Reference and sampling

The measured [period](data/period.csv) and [prepared start](data/entrance.json) come from the [Field Atlas comparison](https://github.com/lcww1/turmite-field-atlas/tree/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion/archive). The eleven-letter word LLRLRRLRLRR was previously confirmed to enter this order from blank. Its maximum site departure count on the developed strip is nine, fixing the prefix LLRLRRLRL. The 40,724 archive replays were selected on period, drift, winding and compatible prefix. Their fraction of ordered matches does not estimate the entry frequency among all compatible words.

The frozen sample uses 48 deterministically hashed 32-letter parents, each extended by every three-letter suffix. Parent is the unit for clustering. The 35 letters are cyclic colour instructions. The first turn is L. No starting colour rotation was applied to a recorded walk. The uniqueness check treats repetitions, cyclic shifts and global L/R swaps as related. The latter operation reflects the physical grid across the initial north axis. It never reverses time. The [identity audit](data/sources.csv) used the specified word fields or decoded the number into a word. After reduction of any repetitions none of the earlier control identities had length 32 or 35. All first 48 parent draws passed the declared exclusions. No sibling was selected by its outcome.

The number column follows [Langton’s Ant Project](https://langtonsant.es/) conventions for identification. For numbering alone, complement all letters if the last letter is L, then encode R as 1 and L as 0, first letter least significant. The project and its volunteers provided the earlier search records. The present numbers are beyond the earlier 510-million map. No prior assignment or discovery priority is implied.

## State and clocks

A blank walk starts at the origin on colour zero, facing north. Read the old colour, turn by that letter, increment the colour modulo 35, then move one unit. East and north are positive. Headings 0, 1, 2, 3 denote north, east, south, west. Clock t is after t completed moves. The next turn occurs on move t + 1. Area counts distinct occupied cells, including the origin and the final arrival. Colour zero on a previously visited site does not erase that visit.

For every sampled word the [design script](src/design.py) independently checks one period from a finite prepared state, with the supplied heading and counts at 54 sites. Translate the reference positions so that the first one is at the origin. The nonzero initial counts are colours modulo the rule length. For the initial field B, the field F after one period, the drift D and the departure set S, check

    F(z + D) = B(z) for every z in S + kD and every integer k ≥ 0.

Only a point from one of the two finite nonzero supports can fail. The equality and transported pose imply the same conditions on each later copy. This establishes that the word can follow the order from a constructed state. All entry measurements start separately from blank.

## Failed attempts

Among cyclic shifts and both turn mirrors of the 272 steps, 29 is the smallest common length that distinguishes all 544 phase and orientation combinations. A failure is the first disagreeing turn after a contiguous match of at least 29 turns. The longest such suffix at that moment is logged. Overlapping matches can lead to later failures. A run still open at the cutoff has not yet failed and does not replace an earlier completed failure. Open lengths below 29 carry no identified phase.

The primary predictor uses the **longest completed failed match by one billion**, with ties settled by the earliest wrong turn. Its length and its edit count are measured on that same attempt. The calculation imagines a prescribed continuation from the pose immediately before the wrong turn. It does not actually change the measured board.

At any physical site, list all the turns demanded by this infinite continuation in chronological order. There are finitely many at any one site because the target translates. A starting colour is admissible there precisely when its successive letters spell the list. Each incompatible site needs a change. Choosing an admissible colour at each such site is sufficient by induction over future moves. For the direct orientation the finite prepared start guarantees local feasibility. For the reflected orientation the first turn in every fully developed fresh list is R, whereas each virgin site supplies L. Finitely many recolourings cannot resolve that conflict. These failures are marked blocked. The exact minimum counts concern a fixed phase, pose, route and orientation. A later return after a deviation is another question.

The cost calculation uses a finite overlap followed by 44 translated site classes. The primary engine orders the stored colour codes by how many consecutive required letters they match on a fresh track. Each fully developed site then needs only a threshold comparison. For initial overlap sites the engine checks a separate finite set of admissible colours. Computational tiles are 512 × 512 cells. The implementation never wraps the board. The Arm build uses byte-vector comparisons, with an equivalent scalar branch for other hosts.

The independent engine reads ordinary colours in an independently allocated contiguous plane. Exact rolling 29-bit words identify phase, with explicit equality after hash lookup. It constructs the overlapping turn lists by simulating copies in chronological order and checks counts against the primary stream event by event. It checks coordinate, incoming heading, current colour, phase, mirror and matched length. For a retained best it also reconstructs all site sequences by level and time from the actual board. The compact witness lets the offline verifier recompute the count again. The computational approach builds on [chronological visit and first-contact arguments](https://www.kehao.me/papers/langtons-ant-four-cell-port/paper-v0.2.1-reading-20261101.pdf), [McNamara’s multicolour experiments](https://github.com/timClicks/turmite-autoresearch/tree/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/experiments/active/2026-12-highway-exact-footprint) and the [Lean finite-change tests](https://github.com/lcww1/turmite-lean).

## Highway detection and independent proof

At each scheduled sample, at intervals of at most 20 million additional moves, and when a bounding side grows by 1,024 cells (checked at intervals of up to 250,000), the primary engine probes forward on a private overlay. It finds a possible least period through 65,536 using a prefix function on up to 196,608 incoming headings. A match needs nonzero drift and equality of translated colours along every future read ray. Rays are finite to check because outside the enclosing rectangle both fields vanish. Only a successful all-future check allows an early highway stop.

At a certified stop the primary engine undoes moves and compares each earlier state with the state one period later. Position onset is the first permanently translating position. Pose also requires the incoming heading. Full also requires the old read colour. Use position onset for horizon membership. Physical area and head samples remain at their actual probe clocks. For an exited word the stream extends to the probe, sometimes after the onset. No post-exit measurement is used to score that word at the landmark.

The forward verifier starts from time zero. It directly checks both sides of the three onset boundaries, reproduces the full period and requires the heading cycle to be primitive. For every phase at a site z and every future copy k it verifies

    B(z + kD) + Σ M(z + jD) ≡ B(z) mod 35, j = 1,…,k.

Here B is the field at the proposed full onset and M counts departures in one period. At fixed phase the earlier departures in the same copy are the same on both sides. Beyond the prefix and period box no new term is nonzero. The check therefore proves the entire future symbol stream. The Golly bridge is limited to eight-letter words. Neither long-word engine relies on it here.

A storage stop is an observation limit. For exceptional extents the first attempt is preserved and the word is restarted from blank with a larger allocation and a 262,144-period screen. The [197,076-turn competitor](long-period/README.md) details a particular trigger and has a third verifier. The independent engine also screens the final 786,432 incoming headings for periods through 262,144 at every full one- or ten-billion sample. These additional endpoint checks are narrower in time than a whole-trajectory search at that ceiling. No screen rules out a future transition, a false negative or a longer period.

## Order, drawing and competing events

The ordered target requires identical turns up to phase and global reflection. The same drawing can arise with another order or speed. In that comparison use all undirected unit edges on the infinite strip, forgetting traversal counts and allowing square-lattice isometries. A candidate diagonal of absolute displacement components g is put along the main diagonal. Represent each edge by its axis and the lesser endpoint (x, y) via (y − x, x modulo g). A drawing equal to the target must admit period one or two along that diagonal. Test those shifts, reduce to the least translation, normalise the transverse offset and try every longitudinal phase. A different drawing or non-diagonal direction is a separate competing exit. The comparison follows the [Highway Atlas conventions](https://github.com/lcww1/turmite-highway-atlas/blob/14705a7e0bfbdb16256585941dc7cf4a8cee1c82/METHODS.md).

## Timing and statistics

The first 384 walks were measured independently to their landmark stops. The scored table, proof digests and model code were frozen before follow-up. For every survivor, follow-up ran again from time zero and checked the full earlier event stream byte for byte after decompression. It also reproduced the earlier state samples. Follow-up does not substitute its own predictor values.

The primary pair compares a later target entry with a walk still finite at ten billion, in the same parent block and with both predictors available. Larger length or fewer edits wins. Each tie contributes one half. Divide the summed difference in wins by the total pair count. The 48 parent groups, including empty contributors, are the resampling units. Report the registered whole-parent percentile interval and omit-one-informative-parent range. The label is inconclusive unless every condition in the [registration](REGISTRATION.md) passes. The observations are dependent and deterministic. The interval describes resampling those blocks, without a population or asymptotic claim.


## Reproduction environment

The retained run used arm64 macOS 27.2, Apple Clang 21.0.0, Python 3.13.12 and zlib 1.2.12. Figures used Matplotlib 3.11.2 and NumPy 2.5.5. The [dispatch table](dispatch.csv) gives the actual primary and audit binary hashes. The wider retry is generated by changing the screen bound in the same search source, as shown by [retry.py](src/retry.py). Check the interpreted tables and proof conditions on another platform. Recompiled binary hashes and gzip headers can vary.

The pilot used suffix LLL of each of the twelve preselected verification parents at up to 50 million moves. It was run after the identity freeze and before the main landmark phase. All official measurements restart at zero. Primary and independent evidence is reported for the accepted stage runs. The pilot, resource-limited first attempt and edited boards add no records to those totals.
