# Turmite sweep · Four advances from blank and painted grids

16 December 2026 · [File checksums](SHA256SUMS) · [Explore sixteen highways](explore.html) · [Test the LLRR site assignments](joint/packing.html)

Two nine-letter rules now have full proofs from a blank grid. **LLRLRRLLL** fills an expanding triangle forever. **LLLLLLLRL** begins a highway after 756,289,068 moves. The same research also found two counterexamples to a conjecture about the four-letter rule **LLRR**. The proposed proof of the square estimate cannot work for every gap. Its intended linear consequence still passes throughout the new interval.

A *rule* is a list of turns indexed by a cell's current colour. The head reads the old colour, advances it cyclically, turns left or right and moves one unit. Starts here are blank and north-facing unless a prepared grid is specified. A highway repeats the path after a fixed number of steps, translated by a nonzero vector. A discovery is the first arrival at a position, even if its colour later returns to zero.

| Question | Main finding | Go to |
|---|---|---|
| Which travelling orders can one palette support? | A single 12-letter rule admits every multiple of four from 872 onward as a least period with diagonal displacement of two cells per coordinate. | [Highway periods](routes/README.md) · [New blank starts](growth/README.md) |
| Can we prove two full blank trajectories? | A triangle of limiting fill 1/2 and a highway of least period 452. | [Triangle](triangle/README.md) · [Single-right classification](nine/README.md) |
| What controls waits and the next arrival? | Two genuine failures of the LLRR square bound and a 13-site burst at length 18. | [LLRR](joint/README.md) · [Slow walks](arrivals/README.md) |
| Can one forecast an exit from compact growth? | Two consecutive grade failures are predictable to a degree. The gain for highway timing is small. | [Held-out experiment](forecast/README.md) |

## 1. From observed highways to a family of constructions

The previously unexplained periods 424 and 552 required different endings. Joining routes through the 908-step construction then filled the two remaining residue classes. For the literal palette **LLRLRRLLLRLL**, with suitable finite paint and displacement (−2, +2) in the proof frame, Lean proves that for every P ≥ 872 a least period P exists exactly when P is divisible by four. For **LLRLRRLLLRLLLLRR** the range starts at 808. The thresholds are sufficient. Their optimality remains open. Each period may require a different grid.

The [period theorem and multiplicities](routes/README.md#what-is-proved) concern available starting grids. The [offline route viewer](explore.html) shows how each of 16 travelling orders can be reproduced with a painted start. Change the rule, advance one move at a time and check the turn and read colour against the corresponding blank highway certificate. The construction reproduces the cyclic order after entry.

Across the two selected tests at lengths 19 and 20, **130 of 144** blank starts have certified highways. The original model matched 117, and the enlarged models made no additional matches before examining the outcomes. All 13 misses can now be reconstructed. Retrospective matches are excluded from the [frozen results](routes/data/scores.csv).

Of the other 14 starts, [five at length 19](growth/README.md) and [all eight at length 20](growth/twenty/README.md) have integer-checked expanding schedules. Those are computer-assisted proofs outside Lean. The one remaining 19-letter case matched the predicted position, heading and area at 10,077 further column entrances. Its travel times still resist a proof. Thus **143 of 144** starts in these panels are accounted for.

## 2. Exact trajectories and proof costs

![The growing triangle, its six-column blocks and the order of side extensions.](triangle/triangle.png)

For **LLRLRRLLL**, Lean now proves that the discovery rate tends to 3/20 and that the occupied fraction of the visited bounding box tends to 1/2. Every future side change is specified from move 580,451 onward. The growing traversal times exclude every eventual translation. [Proof and formulas](triangle/README.md).

One [common painted pattern](triangle/family/README.md) produces the same growing trajectory for every nonempty palette whose cyclic repetition starts with LLRLRRLLL. It even works for the seven- and eight-letter words LLRLRRL and LLRLRRLL, whose blank starts have highways of periods 296 and 436. Lean proves finite support and trajectory agreement. Exact coordinate extraction gives 26,188 painted cells. Native Golly 5.0, the pinned CPU bridge and a sparse simulation agreed at 28 prepared endpoints for those shorter words. Endpoint checks cover the head and nonzero field. They do not measure visited history.

For **LLLLLLLRL**, the first translated position is at 756,289,068, the heading joins one step later and the old colour joins at 756,289,256. The least positional period is 452 and the drift is (−2, +2). The [proof](nine/README.md) excludes every earlier onset at any positive lag. Naming the boundary grids reduced a 32-segment join from 74,294,376 to 31,832 bytes. The full proof used 86 segments and 11 groups. The 115 new modules passed kernel replay. Inherited objects were matched by hash.

There are now **571 remaining lengths, including 31 below 65**. The claim that length 65 is the first exception from length 7 remains open. The smallest remaining right-turn workload is [length 61](nine/data/remaining-low.csv).

## 3. What a long gap can hide

[Two independent replays](joint/REPLAY.md) covered 1,397,332 complete LLRR discovery gaps through 180 billion moves. One missing historical join across 120 billion was recovered separately. The combined positive older-gain record now contains 65,587 gaps. The original older-gain inequality fails once. Its stronger joint condition fails twice.

![The direct and joint area requirements in the historical and new LLRR records.](joint/output/census.png)

The failures reach the [earlier square conjecture](joint/PARENTS.md). Let O count outward overflows and s₃₂ count sites with one to 32 departures in the gap. At opening area 7,472,366, O² is 163,891,204 against a budget of 115,273,480. At 8,063,730, it is 156,625,225 against 144,831,080. The arithmetic is checked in Lean. The physical trajectories and extraction of the inputs are external.

Both gaps still support the desired allocation of 64 different light sites to every overflow. In fact they permit 225 and 289 respectively without assigning any nearer sites. [Explore these two and the 13 other exceptional gaps](joint/packing.html). All 1,397,332 gaps pass the linear condition. The counterexamples leave an eventual bound open.

For **LLRLRRLLLLLLLLLLLR**, an earlier prediction left 338 candidates at one trillion moves. The walk reached (−44, −11) at 1,101,171,052,667, then found 12 more sites within 83 moves. The separate length-23 gap-four walk stayed at 2,084 sites through eight trillion moves. [Arrivals and next predictions](arrivals/README.md).

## 4. Forecasting on previously unused cycles

![The measured difference between predicting compact exits and forecasting the time of a highway.](forecast/forecast.png)

The [forecast study](forecast/README.md) used 704 new length-17 cycles and fixed the models before held-out follow-up. Of 5,136 eligible test phases, 146 entered certified highways. Only 128 offered the stipulated lead time. Adding physical measurements to elapsed time reduced the Brier error for highway timing by **0.016%**. Against training prevalence, error fell **31.9%** for any loss of compact grade and **13.4%** for two consecutive losses. Of those with two consecutive failures, 57 later returned to compact. A wider follow-up resolved all 14 site stops and gave similar comparisons. Pooled area predictions again beat both a fixed 2/3 exponent and a phase's own slope among uninterrupted survivors.

## Next decisive tests

1. **Separate the two LLRR targets.** Fix an untouched interval beyond 180 billion and include the straddling gap. Keep the published quota 64 and retreat 12. Record the first radial failure, and test the all-site square bound separately. A proof for the linear target need not establish the failed light-site square bound.
2. **Test entry predictions before adding rows.** Use the [recorded rankings](arrivals/output/ranked.csv) at the two slow checkpoints. For highway entry, freeze the enlarged graph against fresh cycles and require a gain in exact orders over the original model. For the unresolved 19-letter start, explain the column durations.
3. **Extend formal coverage.** Run length 61 using the checked grouping scheme. Compare the cost per completed right turn against length 9. For expanding paths, transfer the triangle proof to one 78-column schedule and identify which geometric checks can be shared.
4. **Target sustained exits.** Use disjoint cycles again and score returns after a failed pair. Test a highway warning only against controls at the same clock, with sufficient lead and an explicit cost per false alert.

Each section contains the inputs, scope and replay instructions for its result. Use a fresh working copy for reproduction. The two HTML explorers work locally after extraction. The bundled SHA-256 manifest covers the reports, proofs, experiments and figures.
