# Predicting a turmite’s future

[Open the offline results explorer](index.html) · [Compare the 265 switches](selection/choice.html) · [Integrity manifest](SHA256SUMS)

This study follows the [earlier short-rule research](https://github.com/lcww1/turmite-field-atlas/tree/4cd95bac23cceff39930fbfdaf13c739da95187b/data/short-sweep/advance) and the [existing Lean classification](https://github.com/lcww1/turmite-lean/tree/c4ed13bae311e7c92715c306a3c8eda235ba4492/studies/short-sweep/advance). It asks when a moving pattern can be forecast, how much of its history it needs, how quickly new territory is reached and which long computations can become proofs.

A rule lists turns for successive old colours. Each departure advances that colour by one modulo the word length, turns according to the old colour and moves one cell. Starts are blank and north-facing unless indicated. **Prepared** starts have a specified finite colouring. **Switched** walks keep a board from an earlier evolution and change a letter at one departure, permanently. Local neighbourhoods, clock endpoints and the original phase are part of the evidence.

## 1. How predictable is the 19-letter expanding walk?

For `LLRLRRLLLRLLLLLLLLL` let T(x) be the first time the ant reaches column x in the half-turned frame. Put d(x) = T(x+1) − T(x). A formula using only known columns predicted every duration from x = 98,395 to x = 116,104.

    d(x) = 3 d(x − 49,152) − 2 d(x − 73,728)

That is **17,710 exact predictions** covering 33,398,922,216 moves. The two possible increases from the nearer reference were 16 or 20 times 49,152 moves. The larger one occurred 1,831 times. Right counts and westward reach also matched. Three uncorrected colour-count forecasts missed despite getting the totals right. See the [independent score check](columns/checks/independent.log) and [frozen test](columns/next.md).

The [follow-up](breaktest/README.md) tested 21,895 more crossings. The single formula was exact only at x = 116,586. The pair continued to work for 19,503 crossings and first failed at **x = 135,608**, inside the registered interval 134,767–137,715. The observed 2,710,090 moves there exceed the smaller option by 34,188. Neither option recovered on any of the remaining crossings. An earlier 60-move failure now has a [local Lean proof](breaktest/proof/Return.lean) of the responsible return loop. The larger defect is unexplained.

At column 138,000 the walk had made 189,374,153,779 moves and visited 19,040,498,808 sites. The area, geometric exit and duration inequalities survived the entire study. This is finite evidence, with the final test reproducing the earlier records from blank.

The [mechanism](columns/METHOD.md) separates exact local motion from a remaining entrance problem. Lean verifies the path through a family of stacked tiles and the additional 16 moves per marker. It also gives consequences of an invariant governing the first exit from the old interior. Those include the area formula, the impossibility of a highway and arbitrarily late remote reads. **The required indefinite exit rule is still open.** The [78-column control](columns/README.md) has a known expanding schedule.

## 2. What does memory explain about highway selection?

The [Lean criterion](memory/README.md) for every mixed cyclic word with finite paint is an equivalence. A translating highway occurs exactly when some finite D eventually covers every nonzero read with a previous departure at the same site during the preceding D moves. The stronger converse gives failures arbitrarily late outside every fixed finite region when there is no highway. This formulation uses actual colours, even when several colours produce the same turn. It adapts the question raised for the classical ant by [Hao Ke](https://www.kehao.me/papers/langtons-ant-memory-feedback/).

Three consequences help interpret that theorem.

* **Size of the window.** A fixed seven-letter rule admits [exponentially many prepared orders](quadratic/README.md) at the constructed periods P with D/P² tending to 3/256. The order of the quadratic upper bound is sharp. This is a mathematical argument using a prior construction and checked finite arithmetic. It gives no optimal leading constant. The [single-right templates](support/README.md) have linear memory, giving D = 36n − 68 for the blank classification at n ≥ 690. Lean checks the extracted inequalities. The extraction from the lattice path is external.
* **A shared seed.** A [49-site grid](expansion/reduced/LLRLRRL-3-20.json) produces the same expanding walk at rate 3/20 for every rule whose cyclic repetition starts LLRLRRLLL. This covers all 304 selected rules. The [prefix transfer study](expansion/README.md) gives additional seeds and infinite families. Its transfer lemmas are formal. The particular schedules and seed calculations use integer verifiers.
* **Memory beyond highways.** Two finite starts for `LLRLRRLL` both discover new sites at limiting rate 1/6. With a window equal to 19% of elapsed time, the limiting proportions of moves with a missed read are 17/360 and 1/15. At 64% the ordering reverses to 1/45 and 1/60. The [distribution argument](expansion/LAG.md) combines exact sector calculations with an asymptotic proof. It distinguishes walks which a discovery-rate plot alone would combine.

### A prospective test of 304 length-21 rules

| Panel | Blank highways | Expanding schedules | Open | Total |
|---|---:|---:|---:|---:|
| Familiar 13-turn prefix | 58 | 4 | 2 | 64 |
| Fifteen other prefix families | 207 | 33 | 0 | 240 |
| Combined | 265 | 37 | 2 | 304 |

The [frozen rankings](selection/README.md) provide a negative result. At 4,096 moves the local model picked the right order in 75 of 262 eligible cases and the frequency baseline in 76. The unchanged construction recognised 259 of 265 highways once observed, including 63 distinct orders absent from the training inventory. The [37 integer-verified schedules](guards/README.md) were established afterwards. The sample is intentionally concentrated on a common prefix.

The [two remaining walks](edges/README.md) passed all 13,683 new edge tests from four to five billion moves. A second test through seven billion got every one of 23,681 further positions, headings and areas correct. All 16,751 issued passage durations were exact. One journey per circuit has no time formula. The selected records leave 6,930 such durations unforecast.

The [last effective letter study](forks/README.md) changed the letter read one move before a suffix became permanently irrelevant. Of 265 such changes, 164 kept the cyclic order, 95 changed it, five led to verified expansion and one outcome remains open. One expansion has a certified entry after 725,627,771 moves and asymptotic discovery rate 1/4. Reversing that same letter one move later cannot change the original path. These are interventions conditional on an observed highway.

## 3. Can LLRR pay for its long waits?

A gap of n intervening departures is long if n exceeds the opening area m. [The audit](gaps/README.md) checked the remaining proof conditions for 1,257 old long gaps and 1,416 further ones. The first new gap crossed the prior cutoff and was counted once. Six new gaps required one step of radial retreat. The two earlier square-test failures survive exact reconstruction. The interval still open at 250 billion moves is excluded from complete-gap counts.

The [new argument](gaps/Terminal.md) uses a charge w(4w + 2H) for each long gap, where w is the longer side of the opening footprint and H counts directional traffic. Lean proves that if the cumulative charges S at area M stay below or equal to 2M², the discovery clock is at most 4M². It suffices to prove a related bound on each successive doubling band. All 9,780,367 complete gaps from blank were included in the empirical check, with 12,223 long gaps charged. The largest observed S/M² was 1.5 at M = 4. **The uniform bound on future charges is unproved.**

## 4. Where is the first exception in the single-right family?

The new kernel-checked lengths are 61, 38, 55, 48 and 42. The [combined theorem](single/lean/TurmiteLean/Highways/SingleRight/After61x38x55x48x42.lean) leaves **26 lengths below 65 and 566 in the full classification**. These results advance the proof that 65 is the first exception for n ≥ 7. The remaining low cases still need proofs.

All 31 low lengths were independently replayed from blank, covering 250,815,745,315 physical moves up to the recorded entrances. The [proof log and costs](single/README.md) distinguish the joined proofs, literal witnesses and the isolated dense length-23 trial. Doubling and quadrupling the inner block size in that sample reduced stored proof bytes. The largest option increased peak resident memory.

## What to tackle next

1. Prove the exit condition for the 19-letter walk. Use the verified lower passages and stack transitions to narrow the required invariant. The local reset argument gives a concrete target even if duration forecasts eventually fail.
2. Find the smallest reusable finite start for each expanding law and a test that detects the entrance without access to the future. Compare equal-rate, different-memory controls. Repeating the current ranking model would leave most rare outcomes beyond reach.
3. For LLRR, seek a geometric bound on cumulative directional traffic over one doubling of the footprint. Recheck the tight early band and the two old counterexamples before trying to generalise.
4. Continue the low classification by measured proof cost. Repeat the dense benchmark across multiple portions of a trajectory before adopting a larger inner block. Keep the earliest possible onset as a separate objective.

## Reproduction and evidence boundaries

Each linked study contains its own guide and the relevant source and evidence. Start with the saved-data checks. Long simulations and a cold Lean build need substantial time and disk. The archive contains the completed outputs of the first five proof jobs. The other 26 low cases remain a separate campaign. For the full archive use `shasum -a 256 -c SHA256SUMS` from this directory. The [offline chart generator](explorer/build.py) independently reconstructs the 17,710 comparisons from the recorded first-arrival clocks.

The Lean results concern the stated definitions and premises. The simulations, proposals of boundary states, extraction of integer obligations and the analytical limiting arguments have distinct roles. Where Golly was used on supported short words, the checks concern the exact states or physical traces described in each study. Population at an endpoint does not recover the visited history. Neither these files nor the experiment timestamps establish a priority claim.

This is an offline research package. It makes no changes to the public repositories or the live Atlas.
