# One family, three outcomes

**One of the 12 tested cyclic rules breaks the pattern seen in the older survey.** At 100 billion moves, nine backgrounds of `LLLLLLLLRLLR` grew slowly, two expanded into large squares and one had entered a highway. Restricting the same walks to those that would have fitted the earlier census board removes both squares. All 12 families then agree internally on the two growth labels.

The [protocol](PLAN.md) fixed the 138 starts and the scoring rule before opening the selected records for this test or running to 100 billion. This was a stratified test, with six pairs matched on length and letter counts. Published shorter runs already existed, and the earlier design work had inspected examples including 100-million box sizes for single blocks of two R turns. Earlier results informed the choice of strata. The rates describe this panel. The separate 38-walk repair and the board comparison address selection effects.

![Measured outcomes by rule and background](derived/backgrounds.svg)

[Exact values, literal words and reflections](derived/backgrounds.csv) · [Predictions](derived/predictions.csv) · [Full measurements](data/samples.csv)

## The decisive comparison

K is the starting colour. The equivalent blank-start word is obtained by rotating the cyclic rule left by K letters and complementing turns if needed. The four examples below need no complement. The side is the larger dimension of the visited box. A slow label requires log₁₀ of the side ratio over this decade to be below 0.20.

| K | Blank-start word | Side at 10 billion | Side at 100 billion | Result |
|---:|---|---:|---:|---|
| 4 | LLLLRLLRLLLL | 112 | 128 | Slow reference, exponent 0.058 |
| 6 | LLRLLRLLLLLL | — | — | Translating highway, period 18 |
| 9 | LLRLLLLLLLLR | 40,829 | 129,103 | Growing, exponent 0.500 |
| 10 | LRLLLLLLLLRL | 49,960 | 158,104 | Growing, exponent 0.500 |

K = 9 was already in the [east-square register](https://github.com/lcww1/turmite-highway-atlas/blob/14705a7e0bfbdb16256585941dc7cf4a8cee1c82/data/coverage/evidence/non-highway-roster.csv#L47). K = 10 was a finite record in the pinned ledger. Its box went from 56 × 56 at ten million to 4,544 × 4,542 at 100 million. The two starts had visited 16,667,051,072 and 24,996,125,552 cells respectively at the last clock. Their areas per move are close to 1/6 and 1/4, respectively. The separate square study investigated a recurrence for K = 10 after it was noticed here. Its proposed proof and independent checks are reported separately from this measurement. We have kept the original prior status and registered endpoint label.

The [independent comparison](data/pair.csv) covers all six sampled clocks on K = 4, 9 and 10. The blank replays used a reflected coordinate system, a different grid representation and a rule forbidding reads from discarded tiles. All 18 observed states agreed on visited area, four box limits, both side lengths, head position and heading.

## How much does the family predict?

Of 138 starts, 13 entered certified translating highways and 125 reached 100 billion directly. Of the latter, 77 were slow and 48 were growing. The reference was the first surviving start in a fixed hash order within each family. The other 113 were targets. Each family has equal weight in the final column.

| Predictor | Correct targets | Mean within-family accuracy |
|---|---:|---:|
| Reference from the same cyclic family | 111/113 | 98.33% |
| Reference from the matched family | 56/113 | 48.33% |
| Always growing, the majority in the earlier survey | 43/113 | 43.33% |

The within-family predictor got all 70 slow targets and 41 of 43 growing targets right. Both errors were the two large squares above. The matched control was poor on the six 11-letter families and strong on the six 12-letter families, so its pooled score alone should not be generalised. An always-slow rule chosen after looking at this panel scores 56.67% by family.

In the complete late sample 18 of 597 within-family pairs disagreed, all from the same family. The result remains one mixed family at thresholds 0.15 and 0.225. Among these same late finishers there were two mixed families in the decade ending at one billion moves and one in the next decade. The starts and pairs are dependent. We make no inference of an invariant or a population-wide accuracy.

## What the board leaves out

After the mixed family was observed, we applied the older 32,768-square board to the measured coordinate extrema. A start fits if both coordinates remain between −16,383 and +16,384 inclusive in our reflected, north-positive convention. A staged comparison using the earlier smaller boards gave the same final selection. Eight growing starts would have exceeded the bound by ten billion, and one more by 100 billion. Four were still finite in the prior ledger and five had square exclusions.

| Selection after highway exits | Walks | Slow | Growing | Mixed / eligible families |
|---|---:|---:|---:|---:|
| All direct finishers | 125 | 77 | 48 | 1/12 |
| Fits the old final board | 116 | 77 | 39 | 0/12 |
| Previously listed as finite | 96 | 53 | 43 | 1/10 |

The third row keeps K = 10. Removing only previously known exclusions therefore does not recover exact agreement. Board geometry can conceal a counterexample. This does not establish that censoring explains every instance of agreement in the older data. The [methods](README.md) and [per-word board checks](derived/board.csv) document the comparison.

## The three additional blank-start highways

The ten previously supported paths all reproduced their recorded period and displacement. Three 11-letter words listed as finite also passed a forward-ray check, then an independent direct replay from blank with a separate all-future colour test. The onset below is the first repeating position at the certified least period. It may precede a stable heading and read colour.

| Word | K | First repeating position | Period | East, north | Witness clock |
|---|---:|---:|---:|---|---:|
| LLLRLLLLRLL | 2 | 4,533,001,697 | 1,152 | +4, +4 | 4,600,000,000 |
| LLRLRRLRLRR | 7 | 9,824,975,249 | 272 | +2, +2 | 9,900,000,000 |
| LLLLRLLLLLR | 6 | 53,130,352,497 | 396 | +2, -2 | 53,200,000,000 |

The period-1,152 and period-396 starts share the cyclic rule LLLLLRLLLLR. The period-272 route has an earlier match among longer volunteer words. The period-396 route shares a drawing with other orders. The separate archive comparison treats the path followed by a literal word, the order of turns and the shape as different claims. No priority claim follows from these results.

[All detection and onset clocks](data/stops.csv) · [Period traces and finite supports](data/period/)

## Recovering the 38 board exits

All 38 earlier escaped nine- and ten-letter starts reached 100 billion moves directly. All were growing, in 32 families whose earlier survivors were also growing. All 256 historical comparisons agreed on both box dimensions. In 51 escape records the earlier implementation excluded the final out-of-board arrival. Each restored arrival extends the box by one cell along the escape axis. The 205 other records agreed directly.

The two larger-board controls reproduced the earlier 12,831 × 11,947 box at move 922,854,955 for `LRRLLRLRL` and the 22,306 × 24,542 box at six billion for `LRRRLRLLL`. The two previous extended detector windows for `LRRRLLRLRL` and `LRRRRRRLL` ended at ten and 55 billion. Both starts now have direct 100-billion measurements. Each window remains finite evidence.

- Augmenting the earlier 702 with these 38 gives **740 walks, 143 slow and 597 growing**. All 114 families with multiple surviving starts agree in the final decade. The number of within-family pairs rises from 2,012 to 2,228. Looking back at the decade ending at one billion, the number of mixed families rises from one to two.
- The pinned 747 primitive nine- and ten-letter words comprise 141 supported highways, 67 exclusions and 539 finite cases. The finite group now has 100-billion measurements for all 539, with 60 slow and 479 growing in 76 represented families.
- A further 30 earlier survivors are even-run exclusions and were all slow. The remaining 37 exclusions comprise 30 clockwise squares, six east squares and one widening strip. These were outside this repair. The 740 include shorter words and are a historical comparison at a fixed clock.

[Coverage by word](derived/coverage.csv) · [Historical checks](derived/anchor_check.csv) · [Selection summary](derived/selection.csv)

## How slowly do the slow walks grow?

For the 77 slow cases in the prospective panel, median increments in maximum side were 6, 6, 8, 8 and 6 cells over successive decades from one million. We fitted through ten billion and scored each prediction at 100 billion. The curves all have a free intercept and a nonnegative slope in the chosen coordinate.

| Forecast of the next side | Mean absolute error in cells | Median | Mean by family |
|---|---:|---:|---:|
| Straight line in log time | 2.68 | 1.20 | 2.69 |
| Offset power, exponent +0.05 | 6.05 | 4.00 | 6.15 |
| Saturating curve, curvature −0.05 | 4.84 | 2.42 | 4.95 |

The log-linear model also had the smallest mean absolute error on the earlier 143 slow cases, at 6.15 cells versus 7.45 and 6.63. Only three pre-endpoint measurements were used in that older comparison. Both selections use the outcome to define slow. A small change in curvature could remain undetectable, and eventual saturation or a later change of regime remains open.

[Forecasts and increments](derived/slow_forecasts.csv) · [Scoring details](derived/forecast_scores.csv)

## Scope

The main experiment used 16,367,756,587,824 physical moves, excluding separate checks. All runs started from blank. A finite detector screen can miss an unusually long period or a late transition. None of these words falls within the independent Golly bridge’s supported lengths of one to eight, so the audit used separate native implementations. The [reproduction guide](README.md) includes the experiment design, source credits, checksums and limitations.
