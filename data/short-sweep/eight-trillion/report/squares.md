<section id="squares">

<div class="kicker">01 &nbsp; / &nbsp; Switching the background</div>

## A square after 124 million moves

At 100 million moves, `LRLLLLLLLLLLLLRL` had visited only 1,276 cells. Its last visit to the origin came at move 124,245,760, after **10,412,132 returns**. Just 10,180 moves later, we can certify that it will keep expanding forever. It eventually adds one new cell for every four moves on average.

This was the first prediction in the plan. The [earlier screen](https://github.com/lcww1/turmite-highway-atlas/blob/7bd5d410a97c5b744ceac8c4ace1e883a9a2044d/data/coverage/rules.csv#L49150) had followed the ant for ten million moves. We recorded the prediction before advancing it further. The entrance clock and the growth rate came from the new work.

SQUAREFIG

### Three colours on the same blank lattice

Take the cyclic word with n−4 copies of L followed by RLLR. Choosing uniform colour K is equivalent to rotating the word K places left and starting on zero. Throughout, A(t) counts distinct head positions up to and including move t. Each head starts at the origin facing north unless a preparation is specified.

| Colour at n = 16 | Word after rotation | Long-run outcome |
| --- | --- | --- |
| 10 | `LLRLLRLLLLLLLLLL` | [Period-18 highway](https://github.com/lcww1/turmite-lean/blob/a00e6b68752959d9ab8b95544621697a3939b6f7/docs/llrllr_prefix_highway.md) |
| 13 | `LLRLLLLLLLLLLLLR` | [East square](https://github.com/lcww1/turmite-highway-atlas/blob/7bd5d410a97c5b744ceac8c4ace1e883a9a2044d/data/coverage/evidence/non-highway-roster.csv#L21), A(t)/t → ⅙ |
| 14 | `LRLLLLLLLLLLLLRL` | New clockwise square, A(t)/t → ¼ |

At move 124,255,940 the head is at (−28, 32), facing north. The proof checks a block of two laps and all sites whose colours or visit histories can affect a later copy. Every new block lengthens four straight strips. The corners still join, and the interior that the argument ignores keeps growing. A central choice of cuts failed 16 checks. Moving the west cut to the correct place closed all 1,178 comparisons.

<details><summary>Check the clock, area and proof boundary</summary>

For the first arrival at north coordinate h ≥ 30, put r = h mod 2. The head faces north at (4 − h + 2r, h). The clock is 16h² − 50h + 124,241,156 − 8r and the area is 4h² − 6h − 20 − 6r. The two leading coefficients give the ratio ¼. Consecutive arrivals differ by only O(h) moves, so monotonicity gives the same limit between arrivals.

The induction starts at h = 32. Direct replays supply h = 30 and 31. This is a sufficient starting point for the proof. Earlier entrances using other cuts remain possible. A further literal replay for this figure matched all 3,883 departure counts and every move in the 2,012-step block.

Lean checks the full approach from blank at both lengths 12 and 16, including 17,582,860 and 124,255,940 moves respectively, and the infinite continuations. The six-letter control passed 2,365,613 numerical comparisons from its [archived rim](https://github.com/lcww1/turmite-field-atlas/blob/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion/squares/PROOF.md). Its long blank ancestry was retained from the earlier study.

</details>

### Approaching ¼ from either side

The twelve- and sixteen-letter squares have the same limiting rate. At eight trillion moves one has already crossed above ¼ for good. The other remains below it. The table gives exact results after each certified entrance. A switch means that the answer to “is 4A(t) greater than t?” changes on the next move.

| After entry | 12 letters | 16 letters |
| --- | ---: | ---: |
| First above ¼ | 7,292,576,027,455 | 365,346,372,209,171 |
| Last at or below ¼ | 7,292,586,829,460 | 365,346,372,209,181 |
| Switches | 2,025,375 | 5 |
| Sites at eight trillion | 2,000,000,207,916 | 1,999,973,535,855 |

Each added straight segment takes 16 moves and finds four sites. Its net effect on 4A(t) − t is zero, but it can change that expression’s sign several times along the way. This is how a single block can contain millions of switches. The proof checks the intervening moves as well as the corners.

### Two ways a finite screen can mislead

**A long pause.** For the two square phases set K = n−1−p with p = 1 or 2. Lean proves that a length n ≥ 8 and any longer word in the same phase first take different steps on move 4n + 32p + 1. For every n ≥ 32 there is also an interval of at least n² moves on exactly 52 sites. For example, when n = 1,000,000 and p = 1, this lasts from 8,000,152 through 1,333,340,000,005 moves. Those clocks follow from the theorem.

**A long approach to the same path.** At lengths n = 6k + 3 for every integer k ≥ 9, the east phase K = n−3 first reaches y = 10 after exactly **48k³ + 120k² + 264k + 2,184 moves**. At that instant the head is at (−6, 10), facing north, with 403 visited cells. From there, the positions and visited sets agree at every elapsed time with those of a fourteen-letter reference. At k = 8 the formula is 24 moves too early. Lean proves the whole result from blank, including all small cases and the limit A(t)/t → ⅙. The calculation uses the periodic visits to four central sites and twelve surrounding sites to verify many left turns at once.

Both square phases have blank-start certificates at every length from 10 to 22. At length 23 the clockwise phase had visited just 1,858 sites at two trillion moves. Its eventual behaviour is open.

### How many different squares?

The 83 verified blocks split into **43 eventual head paths** after allowing a change of starting time and a square-lattice isometry. All 28 clockwise examples are distinct. The 55 east examples give 15 classes. Equal visit rates can hide different corner turns. Even matching every gap between the chosen markers would merge the east examples of lengths 13 and 14 incorrectly.

With finitely many prepared cells the scope widens. Each of these two phases at every length n ≥ 10 admits infinitely many inequivalent expanding paths. Stretching the horizontal strips changes a persistent difference between width and height. The kernel proof separates an infinite sequence of stretches. This says what a rule can do given a suitable start. Its blank trajectory remains unique.

</section>
