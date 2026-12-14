<section id="forecast">

<div class="kicker">04 &nbsp; / &nbsp; Depth forecasts</div>

## What survives two more doublings?

We selected one word from each of the 22 cycles still compact at two trillion moves. Within a cycle the smallest SHA-256 digest of the uppercase word determined the choice. This rule was fixed before the continuations. The other 69 phases remain available as a separate check.

All 22 walks completed eight trillion moves, a total of 132 trillion additional moves from the two-trillion states. All remained compact at both new checkpoints by the frozen criteria. Areas ranged from 485,968,070 sites for `LLRRLLLR` to 1,438,982,360 for `LRRLLR`. The survivor scores and all-start scores therefore coincide. No warning fired at any of the 374 scheduled checks. With no observed exits, warning sensitivity cannot be estimated.

DEPTHLAB

### Forecasts made at two trillion

Each forecast starts from the same measured area and uses a fixed growth exponent. The pooled estimate uses the mean previous doubling exponent of every compact word outside the target cycle. The older pooling method uses the previous full decade from 100 billion to one trillion. The other choices use the walk’s own previous doubling or simply ⅔. We kept all four forecasts unchanged at four trillion.

Mean absolute percentage error in predicted area, weighting each cycle equally. Lower is better.

| Forecast | At 4 trillion | At 8 trillion |
| --- | ---: | ---: |
| Fixed ⅔ | 0.296% | 0.401% |
| Outside-cycle pooling | 0.341% | 0.461% |
| Earlier decade, pooled | 0.362% | 0.523% |
| Own previous doubling | 0.498% | 0.885% |

The primary prediction held. Pooling beat each word’s own previous slope on 17 of 22 cycles at eight trillion. The simpler ⅔ estimate did better still. It beat pooling on 13 of 22 cycles and by 0.0601 percentage points on average. Dropping one cycle at a time leaves its lead between 0.0419 and 0.0854 points. The [earlier comparison](https://github.com/lcww1/turmite-field-atlas/blob/1506f68a20a89278f59c2d172ec7a8661a548bd4/data/short-sweep/two-trillion/forecast/analysis/tables/scores.csv) favoured pooling on a larger panel with different time windows.

### Does scaled area settle?

If the area grows exactly as a constant times t raised to ⅔, the scaled area A(t)/t<sup>2/3</sup> stays constant. We saw a narrowing spread around that growth rate, with a small positive average change in scaled area in each doubling.

| Doubling | Mean β | Mean absolute distance from ⅔ | Mean scaled change | Rising |
| --- | ---: | ---: | ---: | ---: |
| 1T to 2T | 0.67160 | 0.00643 | +0.344% | 18/22 |
| 2T to 4T | 0.66735 | 0.00428 | +0.048% | 11/22 |
| 4T to 8T | 0.66845 | 0.00298 | +0.124% | 17/22 |

From the first doubling to the second, the mean slope fell by 0.00425 and 15 individual slopes fell. From the second to the third it rose by 0.00110 and 13 individual slopes rose. Ten cycles increased their scaled area in both new intervals, four fell in both and eight changed direction. So the mean absolute distance from ⅔ shrank twice, even though the slope did not move steadily towards ⅔ for each word.

These windows cannot establish a limiting exponent or a limiting scaled area. The [random rotor-walk result of Bou-Rabee and Peres](https://arxiv.org/abs/2608.23545) motivates this measurement, but its assumptions differ from the deterministic blank starts here.

<details><summary>Measurement, controls and search limits</summary>

The classification uses the last doubling’s exponent, fill and a square veto from the earlier study. The programme samples eight geometric intervals per doubling. A warning requires a short slope outside [0.50, 0.85] or fill below 0.55. Only warnings strictly before a later onset could earn predictive credit.

The fast engine was compared with literal stepping on all 255 L-first words through eight letters, and on restarts. A separate checkpoint decoder counts visited sites and checks departure totals in the four coordinate parity classes. Each comparison uses the exact physical phase, position and heading.

At each main endpoint, 16 Golly 5.0 and CPU comparisons per rule check local continuations up to 4,096 moves. The finite seeds preserve every site read along each short continuation. The visited totals come from the full departure grid plus the endpoint. Nonzero Golly population cannot measure that history.

During each run the ordinary translation search tested periods up to 65,536. After the 197,076-step exit in the entry study, we added an independent check of the next 2,097,152 outgoing headings at 2T, 4T and 8T. For these starts, this excludes a translation of period up to 1,048,576 already under way at the checkpoint. The extra probes do not enter the forecasts or the move count. Longer or later exits remain possible.

</details>

</section>
