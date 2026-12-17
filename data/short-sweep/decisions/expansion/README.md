# How many turn decisions force an expanding walk?

16 December 2026 · Follow-up to the length-21 selection experiment

**One grid of 49 painted sites gives the same expanding trajectory for every cyclic word beginning `LLRLRRLLL` when repeated.** That includes all 304 selected words. The long-run proportion of moves finding a new site is 3/20. Two other common grids give 1/6 and 3/17.

For the 128 selected words whose next letter is L, six explicit finite starts give five different discovery rates. The two walks at rate 1/6 can be distinguished by the age of the reads they need. The [distribution proof](LAG.md) covers 42 expanding schedules and gives the complete limiting law.

There are also infinitely many distinct literal words that reproduce the **entire blank history** of each of the 37 original expansions. The shortest unrestricted extension starts after 35 decisions.

[49-site state](reduced/LLRLRRL-3-20.json) · [All prefix bounds](output/bounds.csv) · [Joint outcomes by prefix](output/prefixes.csv) · [Lean audit](checks/audit.log) · [Reproduction](#reproduction)

## Common grids

Read the word at the old colour, turn left or right, advance the colour cyclically and take one step. Each linked state has its head at the origin facing north. The `cells` entries are triples (x, y, colour), with x increasing east and y increasing north. All omitted cells are zero. The rule field supplies one example. For any compatible word replace only that field. The finite list of coloured cells is unchanged.

| Required start of the repeated word | Painted sites | Discovery rate | Positive mass of relative read age |
|---|---:|---:|---:|
| `LLRLRRLLL` | [49](reduced/LLRLRRL-3-20.json) | 3/20 | 1/10 |
| `LLRLRRLLL` | [1,432](reduced/LLRLRRL-1-6.json) | 1/6 | 1/12 |
| `LLRLRRLLL` | [2,688](reduced/LLRLRRL-3-17.json) | 3/17 | 5/68 |
| `LLRLRRLLLL` | [52](reduced/LLRLRRLL-2-15.json) | 2/15 | 1/20 |
| `LLRLRRLLLL` | [837](reduced/LLRLRRLL-1-6.json) | 1/6 | 1/18 |
| `LLRLRRLLLL` | [911](reduced/LLRLRRLL-12-85.json) | 12/85 | 5/68 |

A second [1,255-site grid](reduced/LLRLRRLL-1-6-b.json) for the longer prefix supplies the 1/6 law with positive mass 1/12. This and the 837-site grid give the two [literal timing controls](output/finite.csv) for `LLRLRRLL`. The mass is the probability of positive relative age in the limiting law. [How to interpret it](LAG.md#observable).

The [earlier shared triangle](https://github.com/lcww1/turmite-field-atlas/tree/4cd95bac23cceff39930fbfdaf13c739da95187b/data/short-sweep/advance/triangle/family) uses 26,188 sites for the same family of words and rate 3/20. That construction has an end-to-end Lean proof. The new 49-site construction follows a particular length-21 donor after a different cut. Its proof uses checked integer schedules and the transfer argument below. No identity between the two prepared paths is assumed. The search here makes no claim of globally minimal support.

The seven-letter `LLRLRRL` repeats to give the nine required letters. The eight-letter `LLRLRRLL` meets the ten-letter test. Every compatible word has length at least seven, and all nine [checked reduced states](output/common.csv) use colours at most six. A finite seed determines initial colours. Only departures count as visited history.

## What the panel establishes

[The original panel](inputs/panel.csv) retains the original scores. The follow-up uses [37 checked schedules](inputs/verified.csv) from the blank-start study. No new classification of a blank start follows solely from admitting a prepared pattern.

| Distinct rates, then distinct pairs of rate and read-age law | 37 original schedules | Including five switched schedules |
|---|---:|---:|
| 3 rates, 3 pairs | 91 | 91 |
| 4 rates, 4 pairs | 72 | 70 |
| 5 rates, 5 pairs | 13 | 15 |
| 5 rates, 6 pairs | 128 | 128 |

These counts describe the available schedules within a selected finite family. They give lower bounds on the number of outcomes over arbitrary finite initial colourings. [Main panel](output/panel.csv) · [Separate supplement](output/supplement.csv) · [Counting checks](checks/laws.log).

The [prefix table](output/prefixes.csv) also gives disjoint branches for every repeated word beginning `LLRLRRLLL`. For uniformly chosen literal words of any fixed length at least 24 with those first nine letters, the conditional fraction of a branch of length b is 2^(9−b). For the 37 schedules the fraction with five rates is 16,641/32,768, rising to 16,705/32,768 including switched starts. Exactly half support the six joint outcomes in the first table. These are combinatorial counts of prepared opportunities. They do not estimate the prevalence of expansion from blank.

## Two sharp transfer tests

For a start s, let C(z,t) be the initial colour at z **plus** the count of departures from z strictly before clock t. Use an ordinary nonnegative integer. A read at z selects position C(z,t) in the infinitely repeated word, indexed from zero. This is the cyclic-walk invariant `material`. Write P(w,k) for the first k letters of the infinite repetition of w.

**From blank.** Suppose the largest lifetime departure count at any site is M and is attained. Then the whole head trajectory of w is reproduced by u from blank if and only if P(u,M) = P(w,M). Sufficiency follows by induction on departures. For necessity, a site visited M times uses every rank from 0 to M−1. Matching every position with the same initial heading also forces every turn. If the first differing decision has rank j, the next position already differs on its first use.

**From a cut.** Start with a finite grid. Suppose that every departure has C(z,t) < K, and sites with at least K departures occur outside every finite set. For any other word u a finite grid realizing precisely this future path exists if and only if P(u,K) = P(w,K). Reducing the initial colours modulo the new length supplies a grid. Conversely, take a site with K departures outside both supports. Both trajectories must start that site's sequence from zero. The test is exact for this specified path and initial heading. Equality of all colour labels is unnecessary.

The [Lean source](lean/PrefixTransfer.lean) proves `blank_iff`, `prepared_iff`, `all_suffixes` and `first_failure` in `TurmiteLean.Highways.Transfer` for the actual TurmiteLean step. `Bounded` constrains the unreduced counter at departures. `Attained` witnesses the blank bound and `Far` quantifies over arbitrary finite lists of sites. `projected_same` gives the unchanged-grid conclusion whenever the original colours already fit the new palette. `Same` fixes the initial heading and every subsequent position. Recentring and a fixed rotation only normalize the inputs.

This complements the [highway prefix work](https://github.com/lcww1/turmite-lean/blob/c4ed13bae311e7c92715c306a3c8eda235ba4492/TurmiteLean/Highways/PrefixCertificate.lean). No translational period is required. The [kernel replay](checks/kernel.log) covers all 29 source modules, including the imported closure. The [axiom audit](checks/audit.log) lists only standard Lean axioms. The inputs to those abstract theorems are established below by ordinary mathematical arguments and external exact computations. The specific schedules, their prefix lengths, the minimized seeds and the relative-age laws are outside the Lean kernel proof.

## Deriving the integer bounds

The [copied schedules](inputs/polygons) have already passed the companion expanding-walk verifier. Each block n contains fixed pieces shifted by nr and moving pieces repeated for j from 0 to n−1 at shifts (n−j)r + js. The vectors r and s for a moving piece are independent. Every r is nonzero. Thus a particular base departure has at most one occurrence at any given site. In particular a finite bound on total visits exists even for an expanding walk.

[analysis.py](source/analysis.py) repeats each original transient from blank and counts unreduced visits. It enumerates every later return to those sites. For a linear block coordinate τ·z/D and a base departure b, the block index equals τ·(z−b)/D. On the square of radius R the largest possible block is bounded by the floor of (R‖τ‖₁ − min τ·b)/D. This is `Form.last` in [polygon.py](source/polygon.py). The computation uses the actual radius of each prelude and checks the saved exterior reduction.

For 36 schedules the largest scheduled old colour is below 20. No scheduled read can wrap through colour 20, so the largest read plus one is the exact K at the cut, including any retained initial colour. A witness piece with that last read has copies arbitrarily far out along r, using j = 0 and growing n. At sufficiently distant copies the site begins fresh. [The bound table](output/bounds.csv) identifies these pieces. Piece indices count nonempty pieces from zero.

For `LLRLRRLLLRLLLLRRLRRLR` the largest scheduled colour is 20. The colour cycle alone loses information. The verifier counts 12,700,598 departures inside the certified square of radius 3,060, initializing the counter at the actual colour at the cut. The maximum is 24. The exterior reduction preserves the ordered visits at a site and enters the square outside the transient support, giving the same upper bound everywhere. The [24 explicit departures](output/ray24.csv) at (271,392) persist at every site (271,392) + k(52,78), k ≥ 0. Adding k to the block number and either zero or k to the copy index preserves the position formula, index constraints and distinct base events. The requisite K is therefore 24. Using 21 would have accepted spurious extensions.

The exact K values are 9 for 13 schedules, 10 for 17, 11, 12 and 14 for one each, 16 for three and 24 for one. For every site touched in the prelude we have its full count including scheduled returns. Other sites have at most K departures. In every case the original blank maximum M was already attained before block zero. The 37 maxima range from 35 to 2,144.

### Infinite blank families

The shortest example is the donor `LLRLRRLLLLRRLLLRLLLLR`. Every finite suffix appended to

~~~text
LLRLRRLLLLRRLLLRLLLLRLLRLRRLLLLRRLL
~~~

preserves the entire trajectory from blank and the limiting rate 2/15. At departure 2,728 the original ant faces north at the origin and first requires decision 35. It moves west. Flipping that decision sends it east. [Physical controls for every donor](output/flips.csv) compare each original with a change immediately after its required prefix and a change on the final required letter.

For each length L ≥ M, exactly 2^(L−M) literal words reproduce that donor's full blank history. The 37 sets are disjoint since the original 21 letters differ and M exceeds 21 in every case. For L ≥ 2,144 their combined fraction among L-first words is Σ 2^(1−M), approximately 5.82223 × 10⁻¹¹. Infinitely many prime lengths give primitive words since every prefix is mixed. Within the 304 length-21 panel, no other word inherits a donor's entire blank trajectory by this criterion.

## Choosing a small grid

At the first scheduled block, a site from the transient needs paint only if its prescribed sequence of future turns cannot start at zero. The actual projected colour is available whenever zero fails. Untouched sites need no paint. This gives [exact support counts at the entrance](output/paint.csv) for the compatible seven- and eight-letter cases.

[shrink.py](source/shrink.py) examines all integer cuts from the blank origin through that entrance for each compatible source and target. At a site keep a mask of starting colours that can realize its prescribed future. Rewinding a departure with required turn r replaces the mask S by the set of c with word[c] = r and (c+1) modulo the palette size in S. These conditions are local since the entire path is prescribed. An empty mask remains empty on further rewind. For every feasible cut the least support is exactly the number of masks missing zero. The [full search table](output/cuts.csv) records the first feasible cut, the earliest minimum and the preceding obstruction. [Selected grids](output/reduced.csv) and the [second 1/6 case](output/twin.csv) rotate each cut to face north at the origin.

[common.py](source/common.py) checks each retained transient suffix and every later return on the donor's prelude sites, starting from the reduced grid and counting without wrap. All other sites are fresh until the schedule. The [resulting bound R](output/common.csv) is 9 or 10 and gives the common-grid guarantees above. The two preparations of the 49-site grid and of the 2,688-site grid agree cell for cell between the seven- and eight-letter examples.

## Five switched schedules

This supplement uses [the switched base forms](inputs/forks) and [their separate verified rates](inputs/switched.csv). It does not rerun the switched preludes or assert blank reachability. For each site in the certified square its first scheduled digit supplies the required initial colour. The [checker](source/forks.py) reconstructs these initial values, verifies every local continuation, checks that the support stays inside the exterior landing margin and evaluates the unreduced maximum. It then physically plays the shortest compatible word through the first two full blocks on a reduced grid.

* The three rate-2/15 cases have K = 10 and add no rates in the panel.
* The rate-1/12 case has K = 18. Its [16-letter witness](fork_seeds/fork-LLRLRRLLLRLLLLRRLLLLL.json) uses 1,825 painted sites. It adds a fifth rate to `LLRLRRLLLRLLLLRRLLLLR` and `LLRLRRLLLRLLLLRRLLLRR`.
* The rate-1/4 case has K = 21 from 81,346,394 interior contacts. Its [18-letter witness](fork_seeds/fork-LLRLRRLLLRLRRRRRRRLLR.json) uses 8,801 sites. The shortest word works because its repetition supplies the last three required letters. Lengths 19 and 20 fail this test. No panel word has the required first 21 letters.

[Bounds, allowed short lengths and endpoint checks](output/forks.csv). Files for words longer than eight use the same cell-list schema. The pinned Golly validator covers only lengths one to eight.

## Reproduction

Use Bash, Python 3.10 or later with assertions, a C++17 compiler, shasum and Lean 4.34.1. Run from this directory with new scratch destinations.

~~~sh
bash replay.sh /path/to/fresh-directory
bash lean.sh /path/to/fresh-lean-only-directory
~~~

The first command includes the second. It checks the stored digests, derives the tables, compares all seed files, repeats the literal controls and rechecks the Lean modules. The [Lean base](base) contains the required imports from [TurmiteLean c4ed13ba](https://github.com/lcww1/turmite-lean/tree/c4ed13bae311e7c92715c306a3c8eda235ba4492) and the companion memory study's `Common.lean`. The [recorded replay](checks/reproduction.log) used a clean scratch directory. For full provenance of the original blank and switched schedules see the companion verifiers. The replay here takes the previously verified schedules and limiting discovery rates as inputs and independently recomputes the latter from sector areas.

[Direct starts](checks/golly.csv), [earlier cuts](checks/reduced.csv) and [the additional 1/6 grid](checks/twin.csv) have 34 independent native Golly 5.0 endpoint comparisons in total. All positions, headings and nonzero colours matched at the exact clocks. The two direct endpoints are the ends of blocks zero and one. For earlier cuts the checks are at the scheduled entrance and after block one. Visited history was checked separately from Golly population. The routine replay reconstructs the literal Python states and checks them against these saved digests. For fresh native comparisons use a working copy of the [pinned bridge sources](checks/bridge.sha256), the corresponding Golly 5.0 runner and three unused output directories in the replay scratch directory.

~~~sh
python3 -B source/validate.py /path/to/bridge fresh-direct
python3 -B source/recheck.py /path/to/bridge fresh-reduced
python3 -B source/twin.py /path/to/bridge fresh-pair
~~~

The bridge path contains `src/bridge.py` and a writable `rules` directory. The finite controls in [finite.cpp](source/finite.cpp) use a separate literal walker and no schedule input.

