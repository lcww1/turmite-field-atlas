# Two-write crossings and the effect of starting colour

**13–14 December 2026** · [Design](PLAN.md) · [Checks and reproduction](README.md)

At two successive odd sides, one walk took exactly the predicted route and time even though the preceding wait made more than two departures on the route. Across 17 slow walks, the most recent earlier match supplied an inset for 11 walks. Only seven of those had any later crossing to test. **Two of 51 fixed predictions passed every check**, both on one walk. Four further crossings matched the full mechanism with a different inset.

In the complete census of two minority turns at lengths 11 and 12, three cyclic families have both slow and growing starts. One family still shows this difference when every start that would have left the older board is removed. The exception on the smaller board, `LLLRLLRLLLL`, came from a brief burst. When we extended it and a neighbouring starting colour to one trillion moves, both were slow in the new decade.

## What was predictable?

The [paired-growth study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/) proves a conditional crossing rule for words beginning LRR. Let T(s) be the first arrival at which the longer side of the visited box reaches s. The test uses odd s = 2n + 1, starting at 21. The preceding wait begins at T(s−1). Under the specified entry and colour conditions the ant takes 4s − 4d − 2 moves to reach side s+1. The inset d fixes where the crossing starts along the top edge in coordinates oriented by the arrival heading.

The test also required the predicted sequence of turns and raw colours, the prior corner, the visited span, the landing and the first arrival time. During the wait the ant had to depart from cells on the future route exactly twice, once at T(s−1) and once at T(s)−2. The required changes were 0 → 1 and 1 → 2. It could visit other cells freely. The proof establishes a crossing given local conditions. It does not give a return time or guarantee that the conditions recur.

The [17 words](data/crossing-candidates.csv) come from seven families in the previous 138-start study. They were selected for their already known slow side growth and LRR prefix. Their side lengths at 100 billion moves were known. The intermediate arrivals and write histories were the new observations. The [primary design](PLAN.md) was recorded before the new runs.

Through ten billion moves, all 868 eligible arrivals reached the next side. There were 99 full matches on 11 words and 71 links on seven words. A link requires full matches on consecutive odd sides, the same inset and heading, and a shift of (+1,+1) between the two entry poses. A streak of length one has no link.

We fixed the inset of each word's last match before starting a second run from blank. We scored only odd starts strictly after ten billion whose next side arrived by 100 billion. No earlier match meant no forecast. A walk with an inset but no subsequent odd arrival supplied no test.

| History at ten billion | Words | Words with new crossings | Complete new crossings | Fixed-inset hits | Matches at any inset |
|---|---:|---:|---:|---:|---:|
| At least one earlier link | 7 | 3 | 13 | 2 | 5 |
| Earlier matches, no links | 4 | 4 | 38 | 0 | 1 |
| No earlier match | 6 | 5 | 83 | No forecast | 0 |
| **Total** | **17** | **12** | **134** | **2 of 51** | **6** |

The 51 tests covered seven words in five families. The success rate was 3.9% per crossing, 14.3% when each scored word has equal weight and 10.0% when each scored family has equal weight after averaging within it. Four tests passed the duration, ordered turns, prior pose and landing checks. Only two also passed the raw reads, entry field and write history. There were four links among later observations, counting links from the early window.

All 17 walks had open waits at both cutoffs. No crossing straddled the ten-billion cutoff. Five words had no new odd arrivals. In particular, `LRRRRLLLLLLL` had 30 consecutive earlier matches. Its wait for side 81 was already 99,779,439,128 moves long at the endpoint. Of the five words whose last earlier match belonged to a linked streak, only one had later crossings. It passed both. The other six scored words had isolated last matches and passed none of their 49 tests. One exposed streak gives little information about persistence in the other four.

![Crossings in order, with separate strips for the primary and replication panels.](derived/persistence.svg)

Three examples show why the tests differ.

- **Persistence.** `LRRRRLLLLLL` kept d = 7. After 24 consecutive earlier matches, sides 69 and 71 took 246 and 254 moves respectively. Both extended the streak.
- **Same clock and turns, different preparation.** `LRRRRRRRRRL` also had d = 7. Sides 27 and 29 took 78 and 86 moves, followed the predicted turns and landed correctly. The preceding waits made 31 and four departures on the route. The entry fields disagreed in 11 and two cells respectively.
- **A new inset.** `LRRRRRRRLLL` had d = 14 at its last earlier match. At sides 53, 55 and 57 it passed the full test with d = 16. Each crossing arrived eight moves earlier than forecast. A fourth changed-inset match came from `LRRRRRRRRLRR` at side 115 with d = 30 after a forecast of 18. All four count as misses at the fixed inset.

[Predictions frozen at ten billion](data/predictions.csv) · [Every later test](derived/later-tests.csv) · [Separate checks](derived/conditions.csv) · [Rates by family and early history](derived/rates.csv) · [Open intervals](derived/censored.csv)

### The next four waits to resolve

Four walks ended the early run with a linked streak and never supplied a new odd arrival in the later run. A focused extension could retain these exact insets and stop at the first completed crossing or a common time limit. The clock lengths below are conditional on an arrival. They say nothing about the length of the wait.

| Word | Next odd side | Retained d | Predicted duration |
|---|---:|---:|---:|
| `LRRRRRRRRRRL` | 29 | 7 | 86 |
| `LRRLLLLLLLLL` | 37 | 2 | 138 |
| `LRRRRRRRRLLL` | 57 | 14 | 170 |
| `LRRRRLLLLLLL` | 81 | 7 | 294 |

## Separate replication

Among the ten additional LRR starts in the new census, four reached 100 billion with slow side growth. The separate replication rule was recorded during the census and before collecting the paired histories. It kept all four starts in three families, including the one without an early match.

There were 191 early odd arrivals, 190 completed crossings, 11 full matches and one link. One crossing from side 191 on `LRRLRRRRRRR` began before ten billion and finished later. It is excluded from both completed test sets. The three words with frozen insets supplied 22 later tests. A further 22 crossings lacked forecasts. All four walks were waiting for their next odd side at the end.

**One of 22 predictions passed**, an equal-word and equal-family mean of 8.3%. `LRRRRRRRRLR` crossed from side 55 in 162 moves with the predicted d = 14. At side 51 the same word made a full crossing with d = 15. Neither event extended the earlier streak. Four later tests matched the predicted duration and turns, but only one had the required field and write history. A prior link alone gave no guarantee that the next event would continue the sequence.

[Selection and rule](replication/PLAN.md) · [All ten possible starts](replication/eligible.csv) · [Replication scores](replication/rules.csv) · [Intervening writes and arrivals](replication/later-tests.csv)

## A complete census of two minority turns

An n-letter rule with two minority turns can be written with two R letters. The shorter cyclic distance between their positions is the gap g, with adjacent turns at gap one. At lengths 11 and 12 there are five primitive choices each. At length 12 the opposite pair would repeat a six-letter word. Each row in the chart shows a cyclic rule. Column K starts every site in the same colour K, represented by rotating the rule left by K places. When this starts with R we exchange every L and R and reflect the horizontal coordinate, preserving the clock and starting phase.

![All ten families, with slopes, highway periods and marks at the older board limit.](derived/phase-map.svg)

For direct finishers, S(t) is the longer side of the rectangle enclosing all positions through move t, counting both endpoints. Slow means log₁₀[S(100 billion) / S(10 billion)] < 0.20. A certified translating path is a separate outcome. Proofs excluding highways never substitute for a side measurement.

| Cohort | Starts | Slow | Growing | Highway |
|---|---:|---:|---:|---:|
| Reused from the 138-start study | 46 | 32 | 10 | 4 |
| New, previously finite evidence | 52 | 29 | 23 | 0 |
| New, square exclusions | 10 | 0 | 10 | 0 |
| New, supported highways | 7 | 0 | 0 | 7 |
| **Complete census** | **115** | **61** | **43** | **11** |

The 69 new starts took 6,200,288,903,329 physical moves. All completed at 100 billion or at a translating witness. The first twelve, length 12 and gap 2, all remained slow with final sides from 46 to 60. At length 11 and gap 2, ten remained slow and K = 9 grew as an expanding square. At gap 3 both lengths showed all three outcomes. At gaps 4 and 5 every direct finisher grew. The seven highway controls reproduced their known periods and drift. All 115 historical box comparisons agreed, 107 directly and eight after counting the earlier search's excluded out-of-board arrival.

Among the 104 direct finishers there are 498 unordered within-family pairs. Of these, 49 have opposite labels. Applying the previous 32,768-square board to the measured coordinate extrema removes 14 starts, exactly the 14 square exclusions. There are then 90 finishers, 382 pairs and seven disagreements. Every disagreement involves K = 4 of the 11-letter gap-3 family. Restricting the comparison to the 78 finite-status starts gives the same seven disagreements among 316 pairs. All 104 direct labels are unchanged at either 0.15 or 0.225.

[All phases](derived/census.csv) · [Families](derived/census-families.csv) · [Selections](derived/by-selection.csv) · [Historical checks](derived/anchor-agreement.csv) · [Periods and supports](data/period/)

## What happened to K = 4?

The 11-letter family `LLLLLLLRLLR` has one 18-move highway and two expanding squares. Among the other eight starts, K = 4 moved from side 272 to 469 in the final decade, a slope of 0.2366. K = 3 moved from 205 to 245, a slope of 0.0774. Both fit easily inside the older board. We selected the adjacent pair for an exploratory extension after observing that difference.

**The difference did not persist.** We restarted both walks from blank, measuring 5,401 matched clocks and every first arrival of a new side. All 12 overlapping power-of-ten checkpoints agree with the census. Both walks were slow over the decade ending at one trillion. K = 4 now grew by just five cells in side, compared with 25 for K = 3.

| K | Side at 100B | Side at 1T | Side slope | Area at 100B | Area at 1T | Area slope |
|---|---:|---:|---:|---:|---:|---:|
| 3 | 245 | 270 | 0.0422 | 54,090 | 61,219 | 0.0538 |
| 4 | 469 | 474 | 0.0046 | 165,057 | 168,176 | 0.0081 |

For every integer start u from 100 million to 100 billion, we compared the side at u with the side at 10u. K = 3 stayed below the 0.20 cutoff throughout. K = 4 crossed the cutoff for windows ending from 31,375,900,420 to 313,754,983,670 inclusive, in steps of ten moves. That is exactly one growing episode in these rolling windows. The windows overlap heavily. This follow-up leaves the original 100-billion labels unchanged.

![Rolling side slopes for the selected gap-three pair.](followup/rolling.svg)

[Exploratory protocol](followup/PLAN.md) · [Common endpoints](followup/endpoints.csv) · [Exact rolling intervals](followup/decades.csv) · [Label episodes](followup/episodes.csv)

## What caused the 100-billion difference?

The K = 4 walk reached side 273 at move 31,375,401,322 and side 468 at 31,376,805,588. That puts **196 of its 197 new side arrivals** inside a 1,404,266-move burst. It reached 469 at 32,013,263,866. An independent blank replay matched every arrival through side 469, and a separate dictionary walk checked every departure in the burst from a retained field.

Across sides 333 through 406 the clock and visited area at first arrival had constant second differences of 432 and 36 when measured four sides apart. All 66 overlapping comparisons agreed. At side 407 the time difference changed to 440. At 411 both the area pattern and the pose shifts failed. The area pattern alone cannot persist forever. Along each four-side subsequence, its quadratic coefficient would be 18, greater than the enclosing square's 16.

![The burst from side 273 to 468, and the four-side differences.](followup/burst.svg)

A rule for extending the colour sequence from four sides earlier reproduced every read in 65 consecutive intervals. This rule was fitted after observing the burst. At side 404, three reads of cell (97,33) differed from the fitted sequence without changing a turn. At side 406 a later read there did change a turn. It sent the ant round two small squares. The walk then rejoined the projected route exactly eight moves late.

![The extra loops at one position before the walk resumes its projected route.](followup/detour.svg)

Changing just (97,33) from 9 to 8 on a copy of the state at side 404 removed both loops. Three specified cell changes reproduced the entire projected path through side 412. These are edited starts, distinct from the blank walk. Even an arbitrary starting field cannot support this particular extrapolation forever. At one site it eventually requires three successive reads of 7, 8 and 0, where the third must be 9.

[Read the exact extension rule, edited-state tests and obstructions](followup/MECHANISM.md)

## Does a simple separation rule extend to shorter words?

After seeing these patterns we compared the descriptive split **slow when n ≥ 4g − 1** against the earlier two-minority walks. The distinction between a physical endpoint and prior proof status matters. We enumerated every primitive L-first word with two minority turns at lengths 5 through 12. An independent rotation and reflection construction gave the same 258 words. Eighteen antipodal repetitions are excluded from this number.

![Counts of slow measured starts by length and minority separation, filtered to finite evidence.](comparison/boundary.svg)

Of the 171 words listed with finite evidence at the pinned ledger revision, 170 have both endpoint measurements. The split agrees with all 92 measured shorter starts and 77 of 78 at lengths 11 and 12. The exception is K = 4 above. The comparison includes 89 finite entries from Tim McNamara's earlier 702, three repaired board exits, 26 from the previous full-family panel and 52 measured here. The reflected subset contributes 43 measured cases and no exception.

The one missing finite endpoint is the six-letter `LRLRRR`. The short sweep recorded side 3,377 at ten billion and 80,538 by move 20,647,503,732, when it hit its resource limit. Its side cannot shrink. Were it to finish directly, its slope would already have to exceed 0.20. We retain that fact as a bound, without scoring a missing endpoint or ruling out a highway.

Across **all 223 measured pairs** regardless of proof status, the split agrees in 217 cases. Five additional exceptions come from expanding squares. This broader comparison retains 51 measured exclusions and two five-letter starts that later formed highways. Thirty-five starts lack paired measurements. The finite-status subset spans 24 cycles and the broad subset 28, so the individual starts do not provide independent trials.

Only gaps 2 and 3 provide measured transitions between the two sides of the proposed line. Many other boundaries could describe this small sample. The next discriminating test is a prospective census at **gap 4 and lengths 14 and 15**, keeping exclusions and translating paths distinct. The proposed line places these lengths on opposite sides. No such runs were used here.

[Exploratory note](comparison/NOTE.md) · [Per-start comparison](comparison/all-starts.csv) · [Cycle denominators](comparison/by-cycle.csv) · [Source and reflection checks](comparison/by-selection.csv)

## Checks and limitations

Separate early and long implementations agree on the observed arrivals, shared pose and area checkpoints, crossing reads and short-route departure ledgers. All 102 primary state comparisons with the earlier six checkpoints per word agree. The prior persistent control `LRRRRLLLLL` reproduced its 42-crossing streak and all 16 later hits. The isolated control `LRRLLRR` reproduced its single earlier match and no hit among 57 completed later crossings, with one further crossing open. Neither control enters the reported test rates.

The independent Golly bridge supports shorter words. Native Golly 5.0 agreed on all 73 checked states across two small controls. A separate dictionary walk checked the wait departures. Every new census start was also replayed independently to one million moves or through the translating witness. The [portable check](README.md) verifies the archived observations and the future fields of all eleven translating witnesses. Repeating the large blank-start walks requires the native programs.

A finite slow label says nothing conclusive about boundedness. A detector miss can leave a long period or a later transition unseen. The forecast comparisons are conditional on observing a new crossing, and a small number of walks supply most opportunities. The two-write mechanism, slow side growth and absence of a highway are different claims.
