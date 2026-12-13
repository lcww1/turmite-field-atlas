# One more highway after a trillion

**LLRRRLRR reached a translating highway after 1,526,265,038,883 moves.** Of the 92 previously compact short walks followed from one trillion, the other 91 were still compact at two trillion. The [earlier survey](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/trillion/) had 48 supported highways among 236 short spellings. This case brings the total to 49. This horizon applies only to the selected 92. Acquisition took 91,526,269,720,976 additional physical moves, excluding verification and detector lookahead.

## Exit clocks

| Event | Move |
|---|---:|
| Last position inconsistent with the repeating path | 1,526,265,038,882 |
| First repeating position | 1,526,265,038,883 |
| First repeating position and incoming heading | 1,526,265,038,884 |
| First repeating position, heading and read colour | 1,526,265,038,884 |
| Physical detection and stop | 1,526,269,720,976 |
| Two billion visited sites by exact continuation | 1,552,929,505,917 |

The first full event is at (4,524, 7,602), heading north and reading zero. The [primitive trace](analysis/late/LLRRRLRR.csv) takes 1,940 moves, with displacement (+10,+10). The ant had visited 240,694,954 sites at that event and 241,003,881 by the detector stop. The [independent forward check](analysis/late/LLRRRLRR.check) starts again from a blank board. The [scalar replay](analysis/late/LLRRRLRR.prefix) from one trillion verifies the actual pre-period bounds and every stopped cell. [Golly and CPU comparison](analysis/late/golly/LLRRRLRR/matched.csv) gives 42 matching finite states over eight periods at the full entrance.

The initial allocated square alone was too large to prove separation between the earlier path and the new leading cells by projection. The scalar replay gives the actual [−8,514, 8,474] × [−8,286, 8,302] prefix box at full onset. Using that box verifies the separation. The independent visit-flag test at the stop and the arithmetic of drift classes agree. Each period after detection adds 128 visited sites. Area at two trillion is **31,497,434,660**. The head is at (2,441,937,316, 2,441,940,390), heading south. This calculation uses exact integer translations and includes the final arrival. The two-billion-site guard remains visible in the [tail table](analysis/late/LLRRRLRR.tail.csv).

The other two known highways in this family are LLRLLRRL (path 38, period 18) and LRRRLRRL (path 9,528,886,230, period 564). In the coverage snapshot the new word was number 220 with no volunteer assignment. The most heavily used sites force 44 letters. See the [order comparison](../archive/README.md) for the scope of the search for earlier records.

## Forecasts fixed before starting

| Exponent | Mean absolute percent error, 91 compact words | Mean absolute percent error, 22 families |
|---|---:|---:|
| Prior slope of each word | 0.470498% | 0.445375% |
| Exactly ⅔ | 0.407056% | 0.410255% |
| Mean prior slope outside the target family | 0.370268% | 0.361177% |

The pooled forecast gave smaller absolute error than carrying forward each word’s slope on 61 of 91 words and in 16 of 22 family averages. Against exactly ⅔ it won on 53 words and in 14 families. Its mean error advantage remained positive after omission of any one scoring family. This is one prospective horizon on a selected cohort. None of the models predicts exits from the compact regime. Including the analytically completed exit raises pooled mean absolute error to 1.443258%. The all-word mean slope is 0.743416, strongly affected by the 7.443056 transition slope on the exit. Compare [all 92 and the compact survivors](analysis/tables/scores.csv).

The mean doubling slope was 0.669793 by word and 0.670217 by cycle. Normalised area A/t^(⅔) rose by 0.218% on average across words and 0.248% across cycles. The change was positive for 65 of 91 words and 19 of 22 family averages. Across matching adjacent quarter decades the mean slope changed by +0.0003405 ± 0.001267 by word and +0.000776 ± 0.001443 by cycle (descriptive standard errors). These intervals provide little evidence for a renewed decline or an increase. They cannot establish convergence.

The three other short walks of particular interest, LLRLR, LRLLR and LRLRR, remained compact. The earlier temporary shape switch LLLRRRRR also remains compact under the frozen classification. Its fill is 0.92748 and its fourth-mode amplitude 0.10650, but the moment ratio 2.01871 remains above the square threshold. This borderline result illustrates why the continuous measurements are supplied.

[Methods and reproduction](analysis/README.md) · [Forecast freeze](depth/REGISTRATION.md) · [Predictions](depth/predictions.csv) · [Unmodified physical stops](analysis/tables/stops.csv) · [Endpoints](analysis/tables/endpoint.csv) · [Growth estimates](analysis/tables/growth.csv)
