<section id="entry">

<div class="kicker">02 &nbsp; / &nbsp; Entry from blank</div>

## What counts as the same highway?

A highway has a period, a drawing made from the edges it traverses, and an ordered sequence of turns. These three descriptions can disagree. In this test only a match to the prescribed turn cycle counted, allowing a shift of phase and a mirror reflection, with time running forwards.

We selected 48 distinct 32-letter parent words by a fixed hash. Each carries the first nine letters needed by the [272-turn target](https://lcww1.github.io/turmite-highway-atlas/sweep.html#LLRLRRLRLRR). We attached every three-letter ending to each parent and followed all 384 resulting rules from blank. We held the eight siblings together when making comparisons.

| Observation window | At start | Target order | Same drawing, other order | Other drawing | Still finite |
| --- | ---: | ---: | ---: | ---: | ---: |
| Through 1 billion | 384 | 2 | 10 | 185 | 187 |
| 1 to 10 billion | 187 | 0 | 12 | 60 | 115 |

**The ranking test was inconclusive.** For every eligible walk we froze two predictions at one billion moves. One used the length of the longest completed failed match. The other used the fewest sites that would have to change at that failure to continue the target forever. With no later target entry there are zero eligible sibling pairs. The concordance difference and its interval are undefined. All 571 stage records were independently replayed.

Of the 72 later exits, 21 had period 272. Eleven of these also had the target drawing. The twelfth drawing match took 296 moves. Reclassifying any of them as successes would change the question after seeing the outcomes.

DRAWINGFIG

### A one-cell intervention

Two walks, 07-5 and 41-5, arrived at the same relevant coloured strip up to translation. In each, changing the cell under the ant from colour four to zero sufficed for a permanent launch. In contrast, two approaches matching 251 turns required two and seven changes. For the latter, changing six of the seven sites gave two complete periods, then failed on turn 545. With the seventh change the continuation is permanent. A short replay can therefore make an insufficient repair look successful.

These interventions change the board. They demonstrate how to launch a route and cannot turn the unchanged blank walks into predictive successes. The method checks every future read on the prescribed path, building on [Hao Ke’s work](https://github.com/kehao95/langtons-ant-core) and [Tim McNamara’s exact-footprint study](https://github.com/timClicks/turmite-autoresearch/tree/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/experiments/active/2026-12-highway-exact-footprint).

### An exit 197,076 moves long

Trial 21-3 exposed a blind spot. Its displacement is (−192, 192) in a least period of **197,076** moves, beyond the original 65,536-period screen. Repetitions among the failed attempts suggested the longer candidate. An independent blank replay and a check of all future reads then established the highway. Its positions translate from move 23,377,535, with heading and colour joining one move later.

LONGFIG

The drawing itself repeats every four cells west and four north. A complete turn cycle spans 48 of these repeats. The future uses at most 16 departures at a site. The sixteen-letter rule `LLRLRRLRLLLLRRRR` can therefore reproduce it with 1,936 cells marked initially at the best phase. From blank that same shorter word takes a 1,392-move route.

A separate transfer study checked **695 prepared launches** across seven rules and 166 distinct orders. They came from the first-billion exits, two controls and an [earlier archive comparison](https://github.com/lcww1/turmite-field-atlas/tree/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion/archive). This selected library measures what can be constructed. The two retained [Langton’s Ant Project](https://langtonsant.es/downloads.php) descriptor tables had no matching positive period and displacement, even allowing integer multiples. The search is limited to those snapshots and cannot establish priority.

</section>
