# Entry into the 272-turn highway from blank

**The comparison is inconclusive.** Two of the 384 words found the exact route before one billion moves. None of the 187 still at risk found it during the next nine billion moves. Although 72 of those walks entered other highways, none supplies a positive case for the registered ranking test.

The experiment asks whether a failed approach is better ranked by its length or by how many sites on the board would need a different colour to sustain that particular continuation. All 384 words passed a finite prepared-start test for the same 272 turns. The observed entries below all start on a blank lattice.

## The two observation windows

| Observation | Words entering window | Target order | Same drawing, different order | Different drawing | No certified exit at cutoff |
|---|---:|---:|---:|---:|---:|
| Through one billion | 384 | 2 | 10 | 185 | 187 |
| After one billion through ten billion | 187 | 0 | 12 | 60 | 115 |
| Final status across both windows | 384 | 2 | 22 | 245 | 115 |

[03-5](traces/03-5.csv) first translated permanently at move 36,027,059 and [32-6](traces/32-6.csv) at 869,556,924. Both followed the prescribed order. The later competitors appeared between 1,024,397,516 ([05-5](traces/05-5.csv)) and 9,621,860,687 ([16-7](traces/16-7.csv)), across 32 parents. The [chronological table](exits.md) links each full period and separates position, incoming heading and read-colour onset.

![The eight suffixes for each of the 48 sampled parents, coloured by outcome and shaped by time of first entry](panel-272.png)

## Why the test cannot choose between predictors

The [registered design](REGISTRATION.md) took the first 48 eligible hash-drawn 32-letter prefixes beginning with LLRLRRLRL. Each parent contributed every three-letter suffix. Every word read its 35th letter by move 6,107. The 187 survivors came from 42 parents. Every survivor had a completed, phase-resolved failed attempt and a finite edit count on its longest such attempt. None had a uniquely identified open attempt at the cutoff.

The survivors had made 11,289,940 qualifying attempts ending in a mismatch by the first cutoff. Of these, 1,418,993 had a reflected continuation that would require infinitely many changes. Among the selected attempts, matches ranged from 69 to 147 turns and costs from 1 to 26,708 sites. The follow-up supplied 30,164,305 further recorded failures, including events up to the stopping probe for competing exits. All predictive scores remained frozen. In 83 of the 187 walks even the longest completed failure by the later stop came from the earlier record.

The primary test compares an exact later entrant against a sibling still without a certified exit at ten billion. There were 115 such potential controls in 27 parents and **zero case–control pairs**. That leaves no concordance, difference, equal-parent estimate or omit-one-parent range. All 20,000 parent bootstrap draws had no pairs. The two [sensitivity checks](score.csv) also have zero pairs. Including competitors as negatives cannot supply a missing case. The registered minimum of 16 paired cases across 12 informative parents was missed. Neither predictor wins and even a tie cannot be estimated.

## Why period and shape are insufficient

Of the 18 earlier highways with period 272, only two had the assigned order. Six more shared its drawing. Of the 21 later highways with period 272, eleven shared the drawing and ten did not. Every one had a different order. The twelfth later drawing match was [32-5](traces/32-5.csv), a sibling of 32-6 with period 296.

Across both windows the 39 highways of period 272 reduce to [15 turn cycles on two drawings](examples/orders.csv). The two drawings share at most 78 of 81 edge classes per diagonal repeat. The two longest failed matches among the 187 survivors both reached 251 turns. Both walkers settled into the same rival order. [Four replayed interventions](examples/README.md) show how one, two or seven site changes can instead sustain the target. These mechanistic examples were chosen after follow-up and lie outside the evaluation.

![An overlay of the two diagonal strips and the 14 turn differences between the target and the order followed by 10-3](examples/two-drawings.png)

A separate early competitor, [21-3](long-period/README.md), has a verified least period of 197,076 and drift (−192, +192). Its first permanent position occurs after 23,377,535 moves. It also demonstrates a limitation of a finite period screen.

## Verification and scope

The protocol was recorded locally at 20:04:14 UTC on 13 December 2026 and the roster at 20:05:01. Twelve of the frozen words were used to check implementation costs before the full run. No member was replaced. The first stage ran from 20:08:28. The [landmark evidence](LANDMARK.sha256) and scoring code were fixed at 20:26:09, before follow-up dispatch at 20:26:11. [Supervisor times](dispatch.csv) and per-word [timing](timing.csv) accompany the files.

A second implementation replayed all 384 landmark records and all 187 follow-ups from blank, including the 46 survivors in the preselected verification blocks. It checked every logged mismatch and site cost, reproduced the samples and certified the 269 exits by future-colour transport. Counting the shared prefix only once, the accepted records cover 1,491,156,520,000 physical moves and 45,653,318 failures, of which 5,644,199 were blocked. The longer runs also reproduced the original landmark event streams exactly after decompression.

The usual screen considered periods through 65,536. Only 21-3 reached a storage guard. Its original run stopped at 688,375,405. A fresh run from blank with a ceiling of 262,144 certified the earlier exit at probe 24,250,000. The original stop and the retry remain in [the exposure table](exposure.csv). No guard remained unresolved. A supplementary check of the final 786,432 incoming headings at each completed billion or ten-billion endpoint found no period through 262,144. This covers 302 distinct endpoints, 187 of them checked again in the follow-up. Longer periods, very recent onsets and future exits remain possible for finite records.

The bottleneck is the number of new exact entries. A future study could first measure entry timing on separate calibration parents, then freeze an earlier landmark and a fresh panel. A broader endpoint such as the drawing would ask a different question and needs its own prospective design.

[Methods and sources](METHODS.md) · [All words and outcomes](outcomes.csv) · [Parent comparisons](parents.csv) · [Evidence and reproduction](README.md)
