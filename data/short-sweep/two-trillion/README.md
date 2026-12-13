# Four follow-ups to the short-rule survey

**13 December 2026.** Open [the illustrated report](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/two-trillion/) in a browser. The [offline download](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/two-trillion/evidence.zip) includes the illustrated report and its interactive periods. [Shared Lean geometry](https://github.com/lcww1/turmite-lean/blob/6254776975736038c92a657c4c858a9938028877/docs/ExpandingStrips.md) · [Highway coverage](https://lcww1.github.io/turmite-highway-atlas/coverage.html#LLRRRLRR). The external links point to sources. All four studies were run and checked locally. The original [trillion-move survey](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/trillion/) remains a separate public record.

| Study | Findings | Main records |
|---|---|---|
| Highway entry | [Frozen panels and subsequent interventions](entry/report.md) | [431 words](entry/walks.csv), [edited continuations](entry/edits.csv), [methods](entry/METHODS.md) |
| Background colours | [Family test and board repair](families/report.md) | [Phase chart](families/derived/backgrounds.svg), [family scores](families/derived/families.csv), [censoring](families/derived/selection.csv), [all stops](families/data/stops.csv) |
| Expanding squares | [Six-letter square and comparison cases](squares/report.md) | [Induction](squares/PROOF.md), [exact queries](squares/queries.csv), [Lean geometry](squares/StripGeometry.lean) |
| Two trillion | [Forecasts and highway exit](forecast/report.md) | [Frozen predictions](forecast/depth/predictions.csv), [actual stops](forecast/analysis/tables/stops.csv), [outcomes](forecast/analysis/tables/endpoint.csv), [verification](forecast/analysis/README.md) |

Two exploratory studies link these results.

- [A further twelve-letter square](crosscheck/report.md) emerged from the family test. [Four inequivalent paths from finite starts](crosscheck/controls/README.md) and [actual short seeds](crosscheck/seeds/) give a way to study the role of initial conditions. The bridge check is separate from the registered family analysis.
- [Comparison to the numbered volunteer archive](archive/README.md) includes [the combined table](archive/summary.csv), new prepared starts and independent tests of the required prefixes. The volunteer search is credited to Langton’s Ant Project and its contributors.

## How to verify this copy

From this directory in the repository or the extracted archive, run the following with a standard Python 3.11+ interpreter. Do not disable assertions. No download, GPU or prior checkpoint is needed for these portable checks.

~~~sh
python3 -B verify_all.py
~~~

This checks the supplied digests, schedules, statistics, selected finite dynamical witnesses and connections across studies. It includes the short twelve-letter blank replay to its proof entrance. It does not repeat every long simulation, invoke Lean or run Golly. Each study directory includes instructions for deeper checks and limitations. The high-cost, native live checkpoints remain separate.

An empirical result at a time limit leaves later transitions open. A translating path, an indefinitely expanding square, a sampled rate, a blank launch and a continuation from a prepared grid are different claims. The reports identify the evidence for each. The geometric theorems were checked in Lean. The new dynamical proofs use executable finite checks and written inductions open to independent review.
