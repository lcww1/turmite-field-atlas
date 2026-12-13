# Changing the approach while preserving the highway

**13 December 2026.** Of 165 single-letter changes to rules known to reach a particular highway, seven reached the same ordered route from blank by ten billion moves. All seven entered after one billion. The strongest contrast came from two of the finite cases. A walk that matched just 102 turns was one recolouring away from permanent continuation. Another that matched 537 turns needed 12,537 recolourings to continue the prescribed route.

## Two attempts at the 252-turn route

![Two unedited ant boards. One projected route heads directly into blank territory and the other crosses a densely coloured part of the board.](two-approaches.png)

Both examples change the final letter of an earlier [Langton's Ant Project](https://langtonsant.es/) rule that reaches the 252-turn order shared with the short rule LRLRL. Both unmodified variants reached ten billion moves without a certified highway. The maps show their actual boards immediately before the first wrong turn following their longest matches.

| Variant | Parent | Completed moves | Matched turns | Sites needing correction |
|---|---|---:|---:|---:|
| 310716746 | 494589621 | 4,000,260,355 | 102 | 1 |
| 221959861 | 180693322 | 6,109,969,419 | 537 | 12,537 |

For **310716746**, changing colour 11 to 4 at (1176, −743) permits the desired continuation indefinitely. The route leaves the old territory. A direct edited replay checked the turns and established translation of all future reads after one intervening period.

For **221959861**, two entire periods plus 33 more turns had already matched. The projected path crosses old territory. Changing colour 1 to 0 at (−386, −1437) repairs the immediate mistake. The edited ant disagrees again on the eighth turn at (−387, −1437), exactly as predicted. The projected strip meets 14,654 sites with nonzero starting colours. At 12,537 of them the stored colour cannot supply the required future turns.

The number 12,537 is an exact minimum for this fixed head position, heading, phase and desired continuation. Each incompatible site must change. We independently constructed [a sufficient list of changes](repairs.csv.gz), ran 147,924 steps on the repaired strip and verified closure of the future reads. This leaves open what a different phase, a later return, or a different highway would require. [Method and orientation check](METHODS.md)

Among 409 distinct words still finite at their assigned endpoints, 383 had a qualifying completed mismatch and three could continue forever after one site change at their longest failed match. All three interventions were directly confirmed. The other two such words are **1345929** (186 matched turns of period 188) and **259708597** (107 matched turns of period 252). The edited continuations are kept separate from the blank outcomes. [Physical interventions](edits.csv) · [Strip checks](repair-checks.csv)

## Blank results

Each prepared seed was checked for infinite translation. Each walk was also run from a blank grid. The 184 selected words and 256 length-28 words overlap by nine, yielding 431 distinct walks.

| Cohort | Words | Target by one billion | Target by ten billion |
|---|---:|---:|---:|
| Known controls | 15 | 15 | 15 |
| One letter changed after the required prefix | 165 | 0 | 7 |
| Other short compatible spellings | 4 | 0 | 0 |
| Complete length-28 panel | 256 | 1 | Outside comparison |

The 15 controls were selected for success. The flips share parents and are not a random sample. Six of the 148 flips assigned to the 188-turn order reached it, as did one of the 17 assigned to period 252. The changes concern the written rule, unlike the cell interventions above. No competing certified highway or resource stop occurred. A finite result is a time- and detector-limited observation.

The complete length-28 group consists of all 128 pairs with the required first 20 letters of LRLRL's 252-turn order. Only pair 53 had a hit by one billion. The L arm, the previously known 180693322, entered at 5,106,466 moves. Its R counterpart 181741898 and both members of every other pair remained finite at that horizon. One discordant pair gives little reason to prefer either arm beyond this finite panel. [Pairs](pairs.csv) · [Complete outcomes](walks.csv)

### Seven returns to the assigned order

The table gives the first permanently translated position. Each variant and parent first disagree within 726 moves. Their eventual orders agree up to phase and reflection. Every variant here had ID 0 in the archived volunteer data. An earlier finite search can miss even a route the rule is known to sustain. No claim of discovery priority follows.

| Variant | Parent | Changed letter | First different move | Period | Parent onset | Variant onset |
|---|---|---:|---:|---:|---:|---:|
| 37451382 | 37713526 | 19 | 332 | 188 | 47,416,692 | 1,335,203,066 |
| 493541045 | 494589621 | 21 | 726 | 252 | 3,373,223 | 1,922,308,187 |
| 44791414 | 55871881 | 26 | 696 | 188 | 1,148,748 | 1,962,601,653 |
| 451245686 | 449148534 | 22 | 701 | 188 | 13,033,536 | 3,384,259,005 |
| 305432969 | 305564041 | 18 | 320 | 188 | 91,124,514 | 4,814,252,750 |
| 303134326 | 311522934 | 24 | 652 | 188 | 108,008,281 | 8,333,773,637 |
| 37647990 | 37713526 | 17 | 316 | 188 | 47,416,692 | 9,102,257,512 |

The variant onsets range from 28 to 1,708 times their parent clocks. For parent 55871881, a change to just the final letter delayed the onset by 1,961,452,905 moves. Variants of six distinct parents succeeded. [Grouped outcomes](parents.csv) · [Period traces](traces/)

## Can a near miss predict the outcome?

In the seven recoveries the last qualifying failed read before the path clock was only 5 to 116 moves earlier, measured from the state before that failed read. The required number of edits at that attempt was one in four cases, two in two cases and eight in one case. At each successful pose the same calculation required zero edits. These are retrospective comparisons selected around known successes.

At one billion moves the six eventual 188-turn recoveries had best completed failed attempts of 65 to 78 consecutive turns. The median was 65, compared with 66 for the other 142 variants. Comparing each eventual hit with each remaining finite variant gives a longer-match ranking fraction of 0.416, counting ties halfway. The corresponding fraction based on **fewer required edits** is 0.664. The apparently stronger length ranking of 0.838 at the terminal measurements includes attempts just before successful entry. The early comparisons are exploratory and based on six successes. The 252-turn flips supply just one success.

A useful next test would record the edit count at each attempt as it occurs, then measure subsequent entry over fixed intervals on previously unexamined words. Keep route, parent and horizon explicit. The two examples above show why matching many consecutive turns alone can be misleading. [Landmark measurements](signals.csv) · [Rank comparisons](rank-summary.csv)

## Checks and limits

The first pass took 1,898,550,000,000 physical moves, excluding detector lookahead. A separate forward engine reproduced all 431 trials through the same stops and all 2,737 physical samples. It independently located the longest qualifying failures, checked 1,076 distinct failure records and their previous writes, and made 17,964,130 future-symbol comparisons for the 22 highways. All three onset clocks agreed. No extra candidate appeared in 578 wider endpoint screens. The [independent table](independent.csv) records each result.

The short rules supply the reference orders from the [Field Atlas study](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/trillion/). These longer variants do not alter its denominator or highway count. See the [registration](REGISTRATION.md), [orientation diagnostic](METHODS.md), [exploratory intervention selection](EDIT-PLAN.md) and [reproduction instructions](README.md).
