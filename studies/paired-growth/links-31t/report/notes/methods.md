# Why a winning pass is predictable

Liam Welsh (lcww1) · 25 December 2026

## Conventions and evidence

The trajectory of RLLLLRRRRR starts on a blank square grid facing north. Clock t denotes the instant before read t after t physical moves. H = (0,0,N) and a home trip runs between consecutive visits to that pose. A site is an (x,y) cell. A pose also specifies its incoming heading. Current digits are departure counts modulo ten. The old digit determines the turn. Writing 0→1 or 4→5 switches the turn for a later read. A frozen circuit follows the current headings without writing. A link means membership on the frozen home circuit at a specified instant.

The Ryzen performed the physical simulation from the [30 trillion checkpoint](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/outer-cells-30t/). The Mac mini used independent replays and checked both departure counts and last departure times at ten-billion-move intervals. Its additional vector implementation compares selected boards at the start and end of the relevant home trips. None of these simulations skips physical moves. The examples are short, selected replays from this walk.

## Three exclusions

1. On a detached, protected circuit a site with one protected heading has just one remaining legal arrival heading. Call this pose a port. Before the first switch in the protected family, draw an edge U→V when the old turn at U steps directly to another port V. Cut edges into the home cell. The frozen move is injective. Each connected component is a path or an inaccessible cycle away from home.
2. Count prior departures by site. Every departure at U contributes exactly one arrival at V, including the pose poised to read now. No other departure could feed V while the restrictions hold. Thus the first port visited must be a root. At the first switch, all upstream sites have already been charged for the current pass, and all downstream sites have been charged for the same number of prior passes as the switching site. With initial digit v, the first turn change costs 1 if v = 0, 5 − v for v = 1…4, and 11 − v for v = 5…9. Only the **earliest minimum** on each path can switch first. The earlier rule used upstream comparisons only.
3. Once the first switch is reached, the ant still steps in its old direction. Along a simple suffix of distinct cells, every site with that same minimum cost switches on this pass. The remaining sites keep their old turn. These constraints do not identify which path will win or when.

The Lean files [Chains31](../lean/Chains31.lean), [FirstRead31](../lean/FirstRead31.lean) and [Pass31](../lean/Pass31.lean) establish these implications from explicit hypotheses about the prefix, legal arrivals, unexpired counts and path. The path search and the physical trajectory are evaluated by code, outside Lean.

## Additional route tests

Use a directed graph of legal poses near the protected circuits and home. Exclude protected headings. Preserve the turn at ports, permit both turns elsewhere, and collapse the unrestricted exterior beyond two layers to a single vertex. This deliberately adds possible walks. Exclude unreachable sites and first visits that already require another port. To switch at a site of cost n, the ant needs n entries and n−1 previous completed returns. A legal pose is visited at most once per home trip under the hypotheses in [Excursion](../lean/Excursion.lean). Check whether all these paths require more departures at another port than its cost minus one. Verify each extra compulsory vertex by removing it and retesting reachability.

For a set separating the source and target, sum the remaining safe departures at its members. Reject only when this is strictly below the required count. A flow search proposes cuts and ordinary graph traversal verifies the certificates. [Cuts31](../lean/Cuts31.lean) proves the counting inequality given the separating paths and departure bounds. The proof does not certify the graph construction or the search. Surviving any exclusion gives no sufficiency guarantee. We stop applying a family's exclusions at its first switch.

## Immediate connection and eventual survival

At the forecast board, keep the two detached circuits. For each possible winning path, add the path and a single vertex for the remaining home circuit. On each minimum-cost read, swap the two outgoing arcs at opposite headings. Predict which of the tracked poses are connected after each swap, conditional on that path winning. Compare the entire ordered list against replay through the last switch on the path. [Collapse31](../lean/Collapse31.lean) proves that compressing finite exterior runs preserves reachability after rewiring within the retained vertices **provided** the proposed reduction is valid. This is a conditional theorem. The physical applicability of that reduction is separately evaluated in [test31](../code/test31.py).

[Square31](../lean/Square31.lean) and [Eight31](../lean/Eight31.lean) prove local disconnection for the single-move and eleven-move losses given the specified turns. See the [seven example boards](../examples/README.md). Later writes can still alter the tracked circuits. At the closing home we score the original zero-cost prediction separately against always predicting lost. The six-move observation uses additional information and excludes trips that have already closed.

## Sampling and scoring

The [original protocol](../input/protocol.md) fixes the forecast calls. The [additional connection comparison](holdout.md) uses placements from 30.30 trillion onwards for its later test. The [ranking refinement](refinement.md) uses placements from 30.50 trillion onwards. Each file and its code have a local SHA-256 manifest and collection record in [reference](../reference/). These local records document the order of work. They are not an external preregistration.

For each placement, O is the first home after opening. If the two tracked headings start out on a shared circuit, S is the first observed separation. C is the first ordered circuit change at home while the two digits agree before a solo trip. The main question uses C following an observed separation. Controls already apart at O are separate. Only distinct, detached circuits qualify for site scoring. At each stage the earlier board is used to generate calls before revealing that stage's future in replay. The physical walker can be ahead of this calculation.

The primary sample excludes (x,y,rotation) keys used in the main and supplementary searches from 21 to 30 trillion. Inclusive main counts already include primary. Supplementary placements exclude historical and current main keys. The placement search uses four rotations and a billion-move window. Any longer follow-up is kept separate. Outcomes can be missing. Counts pooled across stages are **case counts**, with overlapping time windows and sometimes identical physical events. This is one trajectory. Use separate denominators for visits, switches and completed trips. No independent-trial significance claim is intended.

The original census by [Tim McNamara](https://github.com/timClicks/turmite-autoresearch) motivated this investigation. Liam Welsh is responsible for these computations and claims.
