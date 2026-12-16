# Can a compact walk give advance warning of a highway?

**There is a small timing signal and a much stronger signal for leaving the compact class.** The richer model reduced mean squared probability error by 0.016% for highway timing compared with elapsed time. For two consecutive failed grades, the reduction relative to training prevalence was 13.4%. Fifty-seven phases passed again even after failing twice in succession. A failure of the compact grade need not be permanent.

[Design](plans/protocol.md) · [Cycle assignments](plans/panels.csv) · [Locked coefficients](plans/models.json) · [Held-out scores](output/test-brier.csv) · [Certified onsets](output/test-proofs.csv) · [Independent audit](checks/independent.log)

![Forecast error reduction and flags at matched times for 5,136 compact starts.](forecast.png)

## What was predicted

The experiment used a fresh panel of **704 cycles of length 17**. Each contributes 17 literal starts, with starting phase and reflection recorded. The deterministic ordering excludes the earlier 384 cycles and any cycle containing the opening LLRLRRLLL in the chosen orientation. Training used 192 cycles and testing used 512. In total, 11,968 starts ran to their baseline assessment. Of these, 1,901 training and 5,136 test phases met the compact grade at T = 100 million moves.

At a grading time the territory is the set of all head positions through that time. A compact phase needs a doubling exponent in [0.58, 0.76] and a fill of at least 0.45. A certified highway or a square flag excludes it. The [design](plans/protocol.md) specifies the additional shape tests, 50-million-site guard and coordinate guard. The two baseline test guard stops are outside the follow-up cohort. No claim about them is needed to score that cohort.

The test cycles were followed through 1.6 billion moves, including after a temporary loss of the compact grade. The model coefficients and code were locked before starting any test follow-up. Predictions were calculated after running the trajectories, applying the frozen model only to samples available at each forecast clock. The independent audit reconstructs these inputs and checks every probability. The locks record local provenance, without external preregistration. A training convergence problem was fixed by damping the Newton step before the lock. The loss, features, weights and tolerance were unchanged. [Optimiser record](checks/optimiser.txt).

At each of the 15 forecast clocks from T through 15T, the event was the **first positional onset** of a certified highway more than 10 million and at most 100 million moves ahead. A later certificate can place onset earlier than the verification clock. An onset within the first 10 million moves of the window earns no warning credit. The test concerns highways certified by the follow-up horizon. An undetected later certificate could change a retrospective label.

## Main result

The Brier score is the mean squared error of a probability against the zero-or-one outcome. Lower is better. Each represented cycle has equal weight, then all its eligible rows have equal weight within that cycle. The first two columns below count individual phases or windows. The ranges are descriptive central 95% ranges from 10,000 paired resamples of the 488 represented test cycles. Sampling a cycle retains all its phases and windows together.

| Target | Known | Positive | With physical features | Reference | Difference and resampling range |
|---|---:|---:|---:|---:|---:|
| Timed highway, primary | 75,496 | 128 | 0.002027633 | 0.002027966 | −3.34 × 10⁻⁷ [−5.62, −1.28] × 10⁻⁷ |
| Any failed grade | 5,131 | 472 | 0.063088 | 0.092622 | −0.02953 [−0.03558, −0.02402] |
| Two consecutive failures | 5,128 | 223 | 0.040774 | 0.047067 | −0.00629 [−0.00899, −0.00366] |

Elapsed time alone is the primary timing reference. The two grade predictions are made at T against their separate training prevalences. Their grades are observed at 2T, 4T, 8T and 16T. Highway confirmation is absorbing from the confirmation clock. A pair means two consecutive failed observations. The [per-phase results](output/test-events.csv) distinguish a single failure at the horizon from a pair. Of the 472 known first failures, **248** had a later compact observation. Of these, 57 returned after a pair. Thirteen more had the sequence failure, pass, failure, failure. Their return preceded the pair.

The primary improvement remains positive after dropping any one test cycle. Its size is small. Including short leads gives a difference of −4.43 × 10⁻⁷ against the same timing reference. Comparing the buffered target with a constant gives −1.64 × 10⁻⁶. See [cycle contributions](output/test-cycle.csv), [omission and guard sensitivity](output/test-brier.csv) and [the locked score log](checks/score.log).

## How often would the warning sound?

There were 146 certified highways, 128 with sufficient lead and 18 with short lead. The historical alarm uses an eighth-doubling slope outside [0.50, 0.85] or fill below 0.55. The risk flag uses the training 90th percentile of the richer model's probabilities. The following numbers count windows without cycle weights.

| Flag | With sufficient lead | Credit across all 146 | Controls flagged | Time-matched control rate |
|---|---:|---:|---:|---:|
| Historical alarm | 11/128 (8.6%) | 11/146 (7.5%) | 3,120/75,368 (4.1%) | 5.1% |
| Risk flag | 44/128 (34.4%) | 44/146 (30.1%) | 8,179/75,368 (10.9%) | 29.8% |

The risk flag fires mainly early, when the event is more likely. To compare at the same times, weight each clock's control rate by the share of the 128 events at that clock. The gap drops to **4.55 percentage points** for the risk flag and 3.47 for the historical alarm. A supplementary whole-cycle resampling analysis gives ranges of +0.24 to +9.25 points and −1.00 to +8.38 points respectively. Only 44 of 8,223 flagged windows with known buffered labels were positive. This limits practical use as a trigger for expensive simulations. [Counts by clock](output/test-alarms.csv) · [All scored windows](output/test-windows.csv.gz) · [Supplementary analysis](checks/diagnostics.log).

## Missing outcomes and follow-up

Fourteen eligible phases reached the site guard. Ten windows were unresolved at their guard. Four more phases stopped exactly on a forecast boundary, having completed that interval. Windows starting after a stop have no prediction. A later censor does not erase a known positive grade outcome. The primary score table bounds different assignments of the unknown outcomes on existing predictions. It cannot bound unobserved later windows.

We subsequently replayed all 14 phases from blank with the same models. A [900-million-site limit](supplement/test-brier.csv) left two coordinate stops. [Doubling the grid width](wide/expanded.csv) allowed all 14 to reach 1.6 billion steps. They agreed on 919 earlier physical samples. At the last clock none met the compact grade or had a certified highway. The [complete follow-up](wide/test-brier.csv) has 75,621 buffered windows, still 128 onsets, 477 first failures and 231 pairs. The three model-minus-reference differences are −3.19 × 10⁻⁷, −0.02945 and −0.00622 respectively. This supplementary run keeps the primary evaluation intact.

## Area on uninterrupted survivors

Among the 4,791 phases still compact at both 200 and 400 million moves, the mean absolute percentage error at 400 million was **2.107%** for the pooled training exponent 0.673036, 2.217% for a fixed 2/3 and 4.009% for each phase's own baseline exponent. The 487 represented cycles have equal weight. The pooled minus fixed error difference was −0.111 percentage points, with a supplementary resampling range of −0.139 to −0.082. This reproduces the earlier ordering on fresh cycles. It is conditional on survival. [Areas and errors](output/test-area.csv) · [Summary](output/test-area-summary.csv).

## Reproduction

Run these quick checks in a scratch copy. The independent audit uses Python 3.11 or newer and only the standard library. NumPy and Matplotlib are needed for the model scores, diagnostics and figure.

~~~sh
set -euo pipefail
shasum -a 256 -c plans/lock.sha256
python3 -B source/draw.py | cmp - plans/panels.csv
python3 -B verify_forecast.py
python3 -B source/models.py test
python3 -B source/score.py test
python3 -B diagnostics.py
python3 -B forecast_chart.py
~~~

For the full dynamical run use an empty directory containing the source folder, the three analysis scripts above, supplement.py and a plans folder containing only previous.csv, panels.csv, start.utc, protocol.md and design.sha256. The native build uses C++17 with Homebrew zstd and zlib on macOS. The launcher checks macOS memory pressure. This is a multitrillion-move experiment. Use the same Python and NumPy if comparing fitted coefficients byte for byte. Lock timestamps and gzip headers can differ. The supplied digests bind the original run.

~~~sh
mkdir -p checks work/{baseline,train,test} output/{baseline,train,test}
bash source/build.sh trial frontier64 certificate follow
python3 -B source/run.py baseline 4
python3 -B source/observations.py baseline
python3 -B source/proofs.py baseline
python3 -B source/launch.py train 5
bash source/freeze.sh
python3 -B source/launch.py test 6
python3 -B source/collect.py test
python3 -B source/models.py test
python3 -B source/score.py test
python3 -B verify_forecast.py
python3 -B supplement.py
python3 -B supplement.py --wide
~~~

A certificate is independently replayed from blank. The five lines give the checked physical state, earliest onsets and comparison count, followed by turns, read colours and first-arrival bits for one period. The [checker](source/certificate.cpp) compares the forward translated cells, including departure history, and excludes proper divisors. An absent certificate is a finite observation. All [baseline proofs](output/baseline/), [training proofs](output/train/) and [test proofs](output/test/) are included.
