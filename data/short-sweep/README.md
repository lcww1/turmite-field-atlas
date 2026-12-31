# The short-rule sweep

[Induction on LRL return radius](induction/) forces a nonzero return of radius at least five in every 280 moves from blank, six in 105,850 and [seven in 3,636,021](induction/six/). The [all-radius question](https://lcww1.github.io/turmite-highway-atlas/open-problems.html#OP-08) remains open.

[How far before the next visit?](excursions/) Nine short rules force infinitely many returns after leaving a 7 × 7 square. [Inspect the path](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/returns/) at departure, peak and return.

[How late could a short highway begin?](short-powers/) The four shortest open roots, their doubles and four five-letter phases still lack a highway classification. For the thirteenth spelling, [LLLRR](https://github.com/lcww1/turmite-lean/tree/9b4d631c229ab18913abc1131300162fc13b6da5/studies/lllrr), logarithmic growth rules out a highway and implies unbounded first-return ages and radii. The [latest observations](https://github.com/lcww1/turmite-lean/tree/031e0adfe74ab3852f39f6e265264e25cd15580e/studies/before-read) reach 24 trillion moves for `LLRRL` and 48 trillion for `LRRLL`.

**[31 December review](https://lcww1.github.io/turmite-highway-atlas/open-problems.html#OP-01).** Of the original 157 spellings, 148 remain open. The [logarithmic growth theorem](https://github.com/lcww1/turmite-lean/tree/a6182cffaedc56688d76156540d62d51bbbc6fb7/studies/delayed) covers `LLLRR`, `LLLLLRR`, `LLLLRRL` and `LLLRRLL`. These four exclusions join the five from 19 December. The original sweep labels and stops are preserved.

**[Five exclusions · 19 December 2026](exclusions/)**. Lean proves three expanding square walks and a widening westward strip from blank. Three independent runs establish the late entrance for `LRLRRR`, followed by a Lean continuation proof. The observations below describe the earlier sweep.

[Read the illustrated study](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/) · [Search by word or cycle](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/#lookup) · [Download the summary](rules.csv)

**[Why the forecast broke · 18 December 2026](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/#mechanisms)**. Two visits to one cell became visits to cells 49,152 rows apart. The following turn changed. The [reconstruction](mechanisms/columns/) accounts for all 34,188 extra moves. Compare the [six prepared walks](mechanisms/memory/), [LLRR through 16,777,215 gaps](mechanisms/gaps/) and [56 prepared entrances](mechanisms/entrance/).

[Interactive comparison](https://lcww1.github.io/turmite-highway-atlas/sweep-mechanisms.html) · [Evidence](mechanisms/) · [Lean proofs](https://github.com/lcww1/turmite-lean/tree/4b8b8e7e96eda1ac42ea5b54a083e0713ddb1173/studies/short-sweep/mechanisms) · [Download and checksum](https://github.com/lcww1/turmite-field-atlas/releases/tag/sweep-mechanisms-20261218)

**[Predicting crossings and choosing a highway · 17 December 2026](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/#decisions)**. A 19-letter walk matched 17,710 exact time predictions, then exposed the limits of the forecast. In a separate panel of 304 blank starts, 265 reached highways and 37 have verified expanding schedules. The two remaining starts are open. These longer words are outside the 236-word survey.

[Explore the clock](https://lcww1.github.io/turmite-highway-atlas/sweep-decisions.html#timing) · [Compare 265 switches](https://lcww1.github.io/turmite-highway-atlas/sweep-switches.html) · [Evidence and reproduction](decisions/) · [Lean proofs](https://github.com/lcww1/turmite-lean/tree/b540e60e23b4f4d7cb036508c5cb5b643829d8e8/studies/short-sweep/decisions) · [Download and checksums](https://github.com/lcww1/turmite-field-atlas/releases/tag/sweep-decisions-20261217)

**[Two nine-letter walks and a long wait · 16 December 2026](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/#advance)**. One rule fills an expanding triangle and another enters a highway of least period 452. The extension includes two counterexamples to a bound on LLRR, 13 discoveries after a long pause, and a forecast test on 704 fresh cycles. The new longer-word studies have separate populations. The original short sweep still has 50 highways in 236 starts.

[Illustrated results](https://lcww1.github.io/turmite-highway-atlas/sweep-results.html) · [Complete study](advance/) · [32 prefix cases](prefix/) · [Formal proofs](https://github.com/lcww1/turmite-lean/tree/c4ed13bae311e7c92715c306a3c8eda235ba4492/studies/short-sweep/advance) · [Download and checksum](https://github.com/lcww1/turmite-field-atlas/releases/tag/sweep-advance-20261216)

**[The 50th short highway · 15 December 2026](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/replication/)**. The blank walk of `LRRLRLLR` began translating at move 3,623,949,267,462. The 69 reserved phases produced one highway, 67 compact finishes and one site-limit stop. On the compact walks the pooled area forecast beat the fixed ⅔ forecast. A separate test of 21 starting colours led to three expanding-square proofs. [Read the evidence](https://github.com/lcww1/turmite-field-atlas/tree/main/data/short-sweep/replication) · [Find a word](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/#lookup)

**[Eight-trillion follow-up · 14 December 2026](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/eight-trillion/)**. One word per cycle continued to four and eight trillion moves. All 22 stayed compact. The [forecasts for the other 69](eight-trillion/depth/analysis/reserve/) are now accompanied by [their outcomes](replication/reserve/). Compare the [66 endpoints](eight-trillion/depth/analysis/tables/endpoint.csv), [115-phase census](eight-trillion/census/derived/census.csv), [269 highway exits in 384 trials](eight-trillion/entry/outcomes.csv) and [formal results](https://github.com/lcww1/turmite-lean/tree/b778a82591a37b917489a9938c323fc2fde68c0d/studies/eight-trillion). The 35-letter trials and finite starts have their own denominators.

[Browse the study files](eight-trillion/) · [Download the complete study](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/eight-trillion/evidence.zip) · [SHA-256](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/eight-trillion/evidence.sha256). Run `python3 -B tools/build_eight_trillion.py --check` from the repository root to compare the download, site and selection against those files. The [portable study checks](eight-trillion/#portable-verification) cover the numerical results.

**[Two-trillion follow-up · 13 December 2026](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/two-trillion/)**. The 49th highway has period 1,940. The remaining 91 members of the depth cohort stayed compact through two trillion. [Four studies and reproducibility guide](two-trillion/) · [92 outcomes](two-trillion/forecast/analysis/tables/endpoint.csv) · [Physical stops](two-trillion/forecast/analysis/tables/stops.csv)

**[Trillion-move follow-up · 13 December 2026](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/trillion/)**. Of the 95 words followed from 100 billion, 92 remained compact and three entered highways. This raises the total to 48 of 236. [Follow-up data and verification](trillion/) · [New onsets](trillion/late/highways.csv) · [Square proof](trillion/square/PROOF.md) · [22 longer-word checks](trillion/HIGHWAYS.md)

## Survey through 100 billion moves

The following maps and tables retain their original observation windows. The first survey classified 236 primitive L-first words. Eleven had a different label at their last observation. Seven started highways, two crossed the sprawl threshold and two reached a cell limit. **All 45 highway detections in this survey passed a separate blank-start propagation check.** The remaining growth labels describe finite observations.

[![Path onsets and eight periods of the seven later highways](../../studies/short-sweep/seven-highways.png)](highways.csv)

## Which clocks enter the map?

The December 2026 depth sweep revisited the September short-word survey. All runs start with one ant at (0, 0) facing north on a blank unbounded square lattice. Turn according to the old symbol, increment it modulo the literal length, then move one cell. East and north are positive. Time counts complete moves. A(t) counts distinct positions from time 0 through time t, including the terminal arrival.

1. **First survey.** Stage 0 repeated all 255 L-first words of length 1–8 with a budget of 10⁹. The 19 literal repeats of shorter words are omitted from the map because the turn sequence at every cell repeats with the shorter period. The [historical counts](../behaviour-cohorts.json) remain unchanged. Among the 236, the original stopping rule ended eight confined records early, including the four-cell cycle `L`. Highways also stopped early.
2. **Follow-up.** Stage 1 ran 106 compact, 53 confined and 13 square words from blank with a budget of 10¹⁰. Seven highways stopped. Of the original compact group, 98 were then compact and one, `LLLRRRRR`, met the square test. The slower 53 continued with the old confinement stop disabled.
3. **Last stage.** Stage 2 restarted the 165 survivors from blank with a budget of 10¹¹ and repeated `LRRRLRLR` as a control. Of the selected 172, 163 reached the budget. The two cell limits account for the shortfall alongside the seven earlier highways. The 99 continuing members of the original compact group gave 96 compact, two sprawl and one capped run. All 53 confined records and 12 of the 13 square records retained their labels. The other square run hit its cap.
4. **Other observations.** The map uses the control, two previous 10¹¹ runs (`LLRR`, `LRRRLR`) and four exact 10¹¹ frontier replays (`LRL`, `LRR`, `LRLL`, `LRRR`). These seven bring the number of exact 10¹¹ records to 170. For `LLLLRRRR`, the final measured scan before the cutoff was at 93,415,538,688. Using this directly avoids the original figure’s interpolation and its shape scan from after the cutoff. The class is unchanged. Two square records end at 10¹⁰, 13 squares and two sprawls at 10⁹, and `L` at 10⁶. With 45 highway stops and two caps, these account for all 236.

| Display label | First survey | Latest record | Interpretation |
|---|---:|---:|---|
| Compact | 112 | 102 | Includes three words with β near 0.586 |
| Highway | 38 | 45 | Seven path onsets between 10⁹ and 10¹⁰ |
| Confined | 54 | 54 | The cycle plus 53 still growing |
| Square | 30 | 29 | A shape criterion can override the slope |
| Sprawl | 2 | 5 | Two new threshold crossings and the provisional wedge |
| Filler | 0 | 1 | Provisional, missing shape scan |
| **Total** | **236** | **236** | |

A 10¹⁰-stage label exists only for the selected words. Twelve changed at some point, eleven from first to last. For the temporary switch in `LLLRRRRR`, the three fills are 0.871, 0.913 and 0.904. Its fourth-moment ratio goes from 1.9992 to 1.9961 to 2.0218. The two tests cross their thresholds in different decades.

## What the figures measure

[Growth and fill](../../studies/short-sweep/phase-1e11.png) · [Discovery rates](../../studies/short-sweep/novelty-1e11.png) · [Cycle matrix](../../studies/short-sweep/orbits-1e11.png)

- **Growth.** Fit log A against log time with an intercept and equal weight per scheduled sample over the final factor of ten, including the endpoints where available. Normally there are eight intervals per decade. Fill is A/(width × height). For the rate exponent x, set R = √(width × height)/2. Fit log(ΔA/Δt) against log of the adjacent arithmetic mean of R over the final 1.5 decades, using positive rates. Omit fits with fewer than four points or log input range below 0.3. This leaves 190 β measurements and 137 rate exponents. The fourfold shape plot uses 188 complete pairs. The seven orange rings in each panel use the first survey.
- **Labels.** A detector stop takes precedence. Otherwise β below 0.40 counts as confined. At β from 0.58 through 0.76, fill of at least 0.45 counts as compact. Above 0.76, fill of at least 0.90 gives filler and lower fill gives sprawl. Unmatched records would be other. For a non-confined growth fit the square test overrides these labels when ε₄ ≥ 0.10, fill ≥ 0.90 and circ4 < 2. Square therefore includes a wide range of growth rates.
- **Shape.** Outer cells have a four-neighbour in the unbounded unvisited exterior. Coastline ratio is their count divided by 2π times the mean boundary radius. ε₄ is the fourth Fourier amplitude of radius about the frontier centroid, divided by mean radius. The scan reports circ4 = (Σ dx⁴ + Σ dy⁴)/(2 Σ dx²dy²) over visited cells relative to the box centre. These are recorded scan summaries. The sampled areas alone cannot reconstruct the shape.
- **Discovery.** Rates are first differences of A divided by elapsed moves, located at geometric midpoints. Panel A uses the 96 compact, 53 confined and 12 square follow-ups ending in their starting group. It follows the 38 original highways only to the common sample at 10⁷ and the 15 short square/sprawl records to 10⁹. Bands join the 25th and 75th percentiles only where both are positive. Panel B stops each of the seven orange paths at the last complete interval before its highway, and includes actual cap endpoints for the wedge and square. Panel C begins at 10¹¹ and uses the four hunts’ recorded frontier times, excluding rounded heartbeat times.
- **Cycles.** The representative is the lexicographically least rotation or reflected rotation, with reflection swapping L and R. K rotates it left by K places. Prefer the unreflected match, then the lowest K. The rotation corresponds to starting the representative on a uniform background of colour K. Each distinct L-first primitive spelling appears once. Grey unoccupied cells within a row duplicate a spelling under reflection. The plate records highway periods directly.

### The two capped records

The classifier returned `large` in each case. The revised map preserves the provisional growth labels and the registered scheduled-sample fits, and uses actual terminal fill. The table shows the effect of moving the fit window to the last physical endpoint and including that point.

| Word | Last scheduled sample | Stop | Visited at stop | β scheduled | β through stop | Map |
|---|---:|---:|---:|---:|---:|---|
| LRLRRR | 17,782,794,100 | 20,647,503,732 | 2,000,250,177 | 2.274 | 3.043 | Sprawl |
| LRRRRLLR | 17,782,794,100 | 21,664,540,532 | 5,000,001,203 | 1.002 | 1.251 | Filler |

The caps were checked in batches, so the final counts slightly exceed two and five billion. Neither record has a terminal shape scan. The provisional labels survive the change of fitting window. An apparent β above one can occur during a switch, while A(t) ≤ t + 1 always holds.

A separate bounded-memory replay of `LRLRRR` from blank matched the billion and ten-billion samples. At 12,676,231,656 moves it reached (1530, 914) facing south with 9,510,245 cells visited. The draft wedge construction’s initial pattern matched all 783,153 tested sites in its specified region inside the grid. The local check took 2,446 moves and added 370 cells, with identical ordered lists of 18 crossings above and below a two-row strip. The general row-insertion argument awaits human review. This release reports those finite checks and does not present a formally verified wedge theorem.

## Registered questions and further checks

| Test | Registered result | Scope |
|---|---|---|
| At least two highways among the original 106 compact words | STILL LEAKING · 7 | All seven appeared in the first extra decade. The detector searched periods through 4,096 and required persistence for over 10⁷ moves. |
| Paired fall by ≥ 2 standard errors with remaining excess ≥ 2 standard errors | CONVERGING · 95 | The mean fell relative to 10⁸–10⁹. The final decade alone shows little change. |
| Median ρ interval inside 0.65–0.85 | LOGARITHMIC · 53 | Compatible with a power of log time on these windows. No escape under the registered test. |

The 95 are the 96 continuing compact words less the prespecified exception `LLLRRRRL`. Their mean excesses over ⅔ for the four decades from 10⁷ are 0.0111, 0.0115, 0.0060 and 0.0057. The last is 0.0057 ± 0.0006, with 73 of 95 above ⅔. The paired change from 10⁸–10⁹ is −0.0058 ± 0.0017. The last paired change is −0.0003 ± 0.0013. Errors use sample standard deviation divided by √n. An exploratory alternative first averages within each of the 22 cycles, then weights each cycle equally. It gives 0.0095, 0.0100, 0.0049 and 0.0060. The small final change reverses sign.

For the 53 confined words, ρ = log[A(10¹¹)/A(10⁹)] / log[A(10⁹)/A(10⁷)]. The median is 0.732. The 95% percentile interval is 0.699–0.760 using 10,000 resamples of words in cohort order with NumPy seed 20261211. A highway, a cell stop or final β ≥ 0.40 counted as an escape. All 53 were usable. Leaving out one of the nine represented cycles at a time gives medians from 0.714 to 0.751.

These summaries describe deterministic words selected at the first budget and, for the slope test, selected again by their final label. Related starting colours need not be independent. Zero further detections among 99 continuing words includes one truncated record. The experiment gives no model-free probability bound on future highways. The registered names describe threshold tests. They establish neither asymptotic convergence nor a unique growth law.

## Highway verification and credit

The [Highway Atlas checker](https://github.com/lcww1/turmite-highway-atlas/tree/901bd64bde359fea2e829d55aea178436f0924c6/tools) started each literal word from blank and used the recorded detection time as a candidate entrance. It compared the initial symbol at every point on each departure cell’s forward ray with the symbol one drift vector ahead after a period. Equality on this forward-closed set and closure of the head pose imply repetition by induction. It checked primitivity and reversed the walk to locate the last failure of each of three comparisons, then checked propagation again at the full-event onset. [Derivation](https://github.com/lcww1/turmite-highway-atlas/blob/901bd64bde359fea2e829d55aea178436f0924c6/METHODS.md)

The 39 overlapping illustrated entries agree on period, signed drift, all three clocks and every read in the archived trace. Six words had report status in the [pinned coverage ledger](https://github.com/lcww1/turmite-highway-atlas/blob/901bd64bde359fea2e829d55aea178436f0924c6/data/coverage/rules.csv). These are `LLLLRLRR` from the first survey plus five later cases. [LLLRL](https://github.com/lcww1/turmite-highway-atlas/blob/901bd64bde359fea2e829d55aea178436f0924c6/rules/05/LLLRL.md) and [LLRLRL](https://github.com/lcww1/turmite-highway-atlas/blob/901bd64bde359fea2e829d55aea178436f0924c6/rules/06/LLRLRL.md) already had illustrated proofs.

T. S. (Tim) McNamara’s *turmite-autoresearch* reported all seven late paths and the earlier [period-996 path](https://github.com/timClicks/turmite-autoresearch/blob/a9dfa4db41fd804621538207b652c955bd8db982/experiments/active/2026-11-late-highway-1e8-board-check/results/recheck_65536/RRRRLRLL.csv#L2). The [study table](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/#highways) links each late source row. The mirrored rule and east/south convention reverse both signed components. Periods, displacements after this fixed conversion, and path onsets agree. The addition here is the common replay and comparison across the sweep. [Earlier work and credits](https://github.com/lcww1/turmite-highway-atlas/blob/901bd64bde359fea2e829d55aea178436f0924c6/SOURCES.md) · [McNamara’s licence](https://github.com/timClicks/turmite-autoresearch/blob/a9dfa4db41fd804621538207b652c955bd8db982/LICENSE.md)

## Files and provenance

| Extract | Contents |
|---|---|
| [rules.csv](rules.csv) | One row per word. `baseline`, `stage1`, `final` preserve the observation labels, `display` assigns provisional labels to the two caps. `fit_to` gives the end of the scheduled fit. `cap_beta` includes the stop. Empty fields mean unavailable or outside the group. |
| [cohort.csv](cohort.csv) · [records.csv](records.csv) | Frozen order and groups, plus 583 stage and supplementary records with physical stops, last samples and available scans. Stage 0 in this extract includes primitive words only. |
| [samples.csv](samples.csv) | 13,857 unique word/time observations, merging concordant prefixes. `sample` denotes scheduled points, `frontier` an actual hunt scan, `end` an additional physical stop. |
| [highways.csv](highways.csv) · [periods.csv](periods.csv) | Least periods, drift, detector start and exact path, pose and full-event clocks. `catalogue` is membership in the pinned illustrated catalogue. The 11,406 rows of period data start at full-event onset, with incoming heading 0, 1, 2, 3 for N, E, S, W. |
| [long-hunts.csv](long-hunts.csv) · [shell.csv](shell.csv) · [later-square.csv](later-square.csv) | Four hunts beyond the cutoff, every thousandth shell record from 14,087,182,578 plus the last shell and stop for `LRRRRLLR`, and a separate `LRRRLR` heartbeat excerpt. For that excerpt repeat clocks were checked and merged. The printed signed 32-bit counter wraps. The smallest nondecreasing lift modulo 2³² is unique because each interval permits fewer than 2³² new cells. Clocks there are rounded. |
| [golly.csv](golly.csv) · [sources.csv](sources.csv) | Short state comparisons for the eleven net changes, and SHA-256 identifiers for the logs providing the extracts. |

The source is the *vant-hunts* depth sweep, plan v1 registered 11 December 2026, run 11–12 December on an M5 Pro Mac mini at revision `f1e3c985ffed6d2b41f368aa36265d9d1cbf862a`, using TurmiteCore tree `4f7db4f328a1`. The source register records early inspection of some completed stage 2 logs before its final checks. The plan, thresholds and readout had already been frozen. The review checked the 271 frozen entries, matched all 606 manifest files on both stored copies, reproduced the registered output byte for byte on a working copy and checked the 172 transcript rows. It did not rerun the entire sweep. The public extracts support reanalysis without access to the research checkout.

| SHA-256 identifier | Record |
|---|---|
| `a40f06912ab6822f457d76e7d995c6160fbdc0003700a89f3f8c1b047cecdf46` | Plan v1 |
| `1a8336ba319f9b4af2cea8db4694db93eb7d3601349b5ff77f7e92c3ac71ad43` | Frozen input manifest |
| `1d561cf141a9fdf993cfa67d82409bfa64d43978cca40ce734df55e0ded0f07a` | Output manifest |
| `b2771e829a48263efc2ac3c94844805393e0613f029bdba07e2045ac7a5b2c43` | Registered readout and rule transcript |

At 100,000 moves an independent literal replay matched all 255 original sample heads, visited counts and boxes and the Field Atlas survey’s poses, nonzero counts and visited counts. For the eleven changes, Golly 5.0 RuleLoader, the pinned Swift bridge and the literal replay also agreed on every nonzero symbol and the full head state. Golly’s vertical coordinate is negated once to give north-positive y. The canonical digest uses the exact word, clock, head and nonzero triples in increasing (y, x) order. The verifier rebuilds these digests. Visited history comes from the physical head path. Endpoint Golly population cannot measure it.

## Reproduction

Run from the Field Atlas root with Python 3.10+ and NumPy. Matplotlib is needed for rendering. The review used Python 3.13.12, NumPy 2.5.5 and Matplotlib 3.11.2.

```sh
python3 tools/verify_short_sweep.py
python3 tools/draw_short_sweep.py
```

The default [verifier](../../tools/verify_short_sweep.py) recomputes the labels, fits, bootstrap, short state digests and two translated copies of each supplied period. Pass `--write` to regenerate the summary. To repeat the full ancestry and forward-ray checks, compile the pinned companion checker with its adjacent `walker.hpp` and supply the executable. This longer test was also run for the study.

```sh
git clone https://github.com/lcww1/turmite-highway-atlas.git ../highway-check
git -C ../highway-check checkout --detach 901bd64bde359fea2e829d55aea178436f0924c6
c++ -O3 -std=c++17 ../highway-check/tools/replay.cpp -o ../highway-check/replay
python3 tools/verify_short_sweep.py --replay ../highway-check/replay
```

## Longer words and subsequent tests

The [pinned coverage ledger](https://github.com/lcww1/turmite-highway-atlas/blob/901bd64bde359fea2e829d55aea178436f0924c6/data/coverage/rules.csv) and its [evidence definitions](https://github.com/lcww1/turmite-highway-atlas/blob/901bd64bde359fea2e829d55aea178436f0924c6/coverage-notes.html) give a useful starting point. Selecting lengths nine and ten and removing exact repetitions gives the same 747 words as the earlier survey. These are the evidence categories **before** the 22 rechecks. They concern permanent highways. The original growth labels answer a different question.

| Length | Illustrated proof | External proof | Excluded | Report | Finite only | Total |
|---|---:|---:|---:|---:|---:|---:|
| 9 | 14 | 25 | 11 | 7 | 195 | 252 |
| 10 | 26 | 54 | 56 | 15 | 344 | 495 |
| Both | 40 | 79 | 67 | 22 | 539 | 747 |

The follow-up verified all [22 reports](candidates.csv) from Tim McNamara by two methods, giving 141 supported highways on this baseline. The 67 exclusions and 539 finite-only cases are unchanged. The two known controls are included in the earlier 119. [Exact onsets, signed displacements and traces](trillion/HIGHWAYS.md)

The other two proposed tests are also complete. The [square construction](trillion/square/PROOF.md) checks 19 circuits from a blank-start entrance, including the symbols needed in every future enlargement. The [paired comparison](trillion/depth/RESULTS.md) covers the 92 direct finishers. The [additional analysis](trillion/late/README.md) counts all 95 by extending the three highways exactly, including two paths beyond the physical cell ceiling.
