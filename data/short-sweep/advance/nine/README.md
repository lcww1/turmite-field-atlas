# Length 9 from blank, with exact first onsets

The nine-letter word **`LLLLLLLRL`** has least positional period **452** and drift **(−2, +2)**. The path starts translating at move **756,289,068**. The pose starts one move later, and the old colour joins the pose at **756,289,256**. Lean excludes every earlier start for each observable, even if the proposed translation uses another positive lag or displacement.

[First-onset theorem](lean/TurmiteLean/Highways/SingleRight/NineOnsets.lean) · [Proof at the published phase](lean/TurmiteLean/Highways/SingleRight/Checked9.lean) · [Axiom audit](evidence/Audit.log) · [Updated classification](lean/TurmiteLean/Highways/SingleRight/NineProgress.lean)

## What is repeating

Start at the origin facing north on a zero grid. At each physical step the old colour chooses a turn, the colour increments modulo nine and the head turns and moves. Only old colour 7 turns right. North is positive y and east is positive x. The clock counts moves made so far.

| Matching condition at every later clock | First clock | Last failure at lag 452 |
|---|---:|---:|
| Position shifted by (−2, +2) | 756,289,068 | 756,289,067 |
| Position and incoming heading | 756,289,069 | 756,289,068 |
| Position, incoming heading and old colour | 756,289,256 | 756,289,255 |

The events concern what the walker sees, without requiring the entire tape behind it to repeat. The [published ledger](https://github.com/lcww1/turmite-lean/blob/56b2de7639d43bfc49d7fc929bc225a9afd0a76f/docs/single_right_blank_data/entrances.csv) gives a later phase at move 756,315,030. At that clock the head is (−425, 681) facing south, immediately before the next right turn. Its position has already translated for 25,962 moves.

A separate [literal replay](evidence/literal.proof) inspected each physical step and reproduced all three onsets. The first line gives the word, witness clock, period, drift, visited count, pose and inclusive bounds. The second records the three onsets, onset with the virgin flag and number of ray comparisons. The remaining lines give turns, old colours and new arrivals during one period. There are 42 right turns and 22 discoveries per cycle. The visited count of 1,340,758 at the witness and the virgin flags are separate computational observations. The Golly validation bridge is restricted to literals of at most eight letters.

## Why these are the first onsets

The [single-step proof](lean/TurmiteLean/Highways/SingleRight/LiteralTick.lean) connects each physical tick on the packed grid to the original walker. Seven [intervals](lean/TurmiteLean/Highways/SingleRight/Finite9/Comparison.lean) cover all 25,967 clocks from 756,289,063 through 756,315,029 inclusive. Each interval starts at a kernel-checked right-turn boundary reached from the last segment's input. The [comparison](lean/TurmiteLean/Highways/SingleRight/OnsetCriteria.lean) advances two states 452 moves apart. It verifies each equality from its proposed start and the failure immediately before that start. At 756,315,030 the highway proof takes over for all future times.

A last failure at a given lag could appear to leave room for an earlier translation using a different lag. The [general theorem](lean/TurmiteLean/Highways/SingleRight/FirstEvents.lean) closes this gap. Suppose the positions translated by E every q steps from some earlier s, with q positive. At any t ≥ s the equality for lag 452 at t + q implies the same equality at t, by cancelling E on both sides. Repeating this step pulls the known late equality back to s. Equality of headings and reads pulls back the same way if the candidate repeats those observables. This contradicts the last failure whenever s is too early.

The final theorem `Checked9.first` supplies the three tails and the three universal exclusions. `Checked9.earliest_highway` gives the usual least-period highway statement starting at the first full event.

## How the blank prefix was proved

The clock in the ledger counts 756,315,030 physical moves after 83,587,328 completed right turns, with any remaining left moves to the next right included. The previous verified [fast checker](https://github.com/lcww1/turmite-lean/blob/56b2de7639d43bfc49d7fc929bc225a9afd0a76f/TurmiteLean/Highways/SingleRight/QuickSound.lean) checks the full state after each inner block of up to 8,192 rights.

* The first part begins at the actual blank state. A separate C++ calculation proposes [85 populated boundaries](evidence/proposals.csv). Each subsequent segment proves a conditional statement requiring its input to be exact.
* The [grouping commands](lean/TurmiteLean/Highways/SingleRight/Grouping.lean) give every input and output grid a transparent definition. A join must match the adjacent grids by kernel conversion, including the full stacks, heading and clock. Ten groups have eight segments each. The final group has six. The 86 segments comprise 85 of 983,040 rights and a final 28,928.
* The final join ties all eleven groups back to blank. The [entrance check](lean/TurmiteLean/Highways/SingleRight/Finite9/Entrance.lean) verifies the ledger colours, the protected strip through local coordinate 32, and that the strip extends beyond the supporting rows. The earlier propagation theorem then establishes perpetual translation and positional minimality.
* The kernel rejected a [missing segment](evidence/benchmark/MissingPart.log) and a [one-column change to the starting offset](evidence/benchmark/WrongOffset.log). Neither test belongs to the positive proof graph.

## Progress on the classification

The word family is L repeated n−2 times followed by RL. The predicted least period for n ≥ 7 is 56n − 52, except at 65, 143 and 283 where it is 80n − 68. Length 9 satisfies the ordinary law. The proof now covers **112 of the 683** lengths from 7 to 689, including all three exceptional lengths. The previous theorem from 690 onwards is unchanged.

| Claim | Previous obligations | Remaining |
|---|---:|---:|
| Full prediction for all n ≥ 7 | 572 | [571](data/remaining.csv) |
| 65 is the first exception for n ≥ 7 | 32 | [31](data/remaining-low.csv) |

Both general claims are open. The [index](lean/TurmiteLean/Highways/SingleRight/NineIndex.lean) checks the lists and compares low lengths, physical clocks and periods with the formal ledger. The scheduling CSV separately supplies completed-right counts. The equivalences `finite_iff`, `first_iff` and `least_first_iff` distinguish the full law, the first failure of positional translation at the ordinary lag and its stronger least-period form. The conditional theorems retain their outstanding entrance hypotheses explicitly.

## Cost on the shared M5 Pro

Six single-thread workers shared the machine. The primary campaign took 67.0 minutes from starting the grouping tool to replaying the final highway proof. The wall interval includes interference and overlap with ancillary work. The measurements below sum CPU time across processes. Peak memory is the largest single process, including imported memory maps. Object sizes count retained Lean objects in decimal units and exclude the imported history.

| Stage | Modules | Build CPU s | Replay CPU s | Peak RSS MB | Object bytes |
|---|---:|---:|---:|---:|---:|
| Segment proofs | 86 | 10,397.72 | 9,219.43 | 1,388.5 | 3,534,183,832 |
| Groups of up to eight | 11 | 3.93 | 7.47 | 910.1 | 111,856 |
| Final blank join and highway | 1 | 0.40 | 0.71 | 1,043.4 | 28,872 |
| Whole primary proof, including tool and entrance | 100 | 10,403.99 | 9,230.21 | 1,388.5 | 3,534,742,640 |
| Additional onset proofs | 13 | 58.20 | 56.56 | 1,882.3 | 26,118,648 |
| Index and classification | 2 | 7.89 | 3.67 | 9,000.1 | 380,384 |
| All new modules | 115 | 10,470.08 | 9,290.44 | 9,000.1 | 3,561,241,672 |

The [proposal run](evidence/propose.tim) took 2.29 seconds elapsed, 2.10 CPU seconds and 6.0 MB peak RSS, retaining 231,546,972 bytes of text checkpoints. This cost and the separate axiom and benchmark runs are outside the module totals. The segment proofs dominate both storage and checking time.

[All module measurements](evidence/build.csv) · [Chronological campaign](evidence/campaign.log) · [Component totals](data/analysis.json) · [Build and kernel logs](evidence/logs.zip)

### Joining 32 populated segments

We compared identical runs from the start of part 53 through the end of part 84. These regular segments cover **31,457,280 completed rights**. The direct join expands boundary states in the joined statements. The named version refers to the same states through transparent definitions. The two-level version uses four named joins of eight followed by a root join.

| Method | CPU s | Elapsed s | Peak RSS MB | Object bytes |
|---|---:|---:|---:|---:|
| Import only | 1.32 | 1.68 | 906.7 | 4,928 |
| Direct | 21.95 | 29.58 | 1,278.0 | 74,294,376 |
| Named, flat | 1.35 | 1.49 | 1,050.8 | 31,832 |
| Named, two levels | 6.48 | 7.23 | 928.8 | 48,320 |

For this sample a flat named join gave the smallest object and the lowest checking cost among the joins. Two levels reduced the peak single-process RSS by about 122 MB relative to that join. The shared input objects already occupy 1,486,417,520 bytes, so dropping from 74.3 MB to 31.8 KB in the join changes the combined size by about 4.8%.

Each timing is a median of three build-plus-replay trials. For the two-level version the five module costs are summed before taking the median. Peak RSS is the maximum for one process. The object column counts the join layer alone. All three variants import the very same leaf objects, which already contain the transparent definitions. The [kernel comparison](evidence/benchmark/Agree.lean) checks that both named proofs have the direct theorem's type. [Trials](evidence/benchmark/trials.csv).

### Implications for the remaining queue

The remaining 31 low jobs require 8,638,096,128 completed right turns at the ledger clocks. At the measured length-9 segment cost of 234.7 CPU seconds per million rights, that scales to **563 core-hours** before joins, generation and overhead. Applying the earlier pooled rate from 41 and 45 and the three length-23 samples to this same updated queue gives approximately 538 and 852 core-hours respectively. These scenarios are sensitivity checks. The cost varies with the populated grids and the machine load.

The next shortest job by completed rights is length 61 at 90,012,416. It provides a useful comparison to the much shorter word studied here. Prioritise named endpoint joins and size the groups using available peak memory. At length 23, measure high-density segment storage and provision the complete proof chain before attempting all 959 parts. Reducing join sizes alone cannot eliminate segment costs.

## Reproduction and trust boundary

The run used Lean 4.34.1, Apple Clang 21 and Python 3.13.12. The [inherited manifest](evidence/inherited.csv) records 1,767 SHA-256 matched source and object pairs, totalling 105,062,448,112 bytes of prior objects. These include the earlier 41 and 45 proofs and combined reduction. The previous objects were reused after matching both the source and binary identities to the earlier audit. The 115 modules in this overlay were built and replayed separately with `leanchecker`. The standard Lake target and a clean [index build](evidence/quick.log) also passed. This run did not repeat the entire prior computation.

To check the portable package and reproduce the summary from this directory use Python 3.11 or later. The commands read supplied files and do not rebuild the history.

~~~sh
shasum -a 256 -c SHA256SUMS
python3 -B tools/analyse.py | cmp - data/analysis.json
~~~

For a fresh Lean build use a disposable [source tree at 56b2de7](https://github.com/lcww1/turmite-lean/tree/56b2de7639d43bfc49d7fc929bc225a9afd0a76f) and set `package` to this result directory. The [installer](tools/install.py) checks the 562 inherited Lean sources in [prior.zip](prior.zip), the [new sources](lean/) and the matching project dependencies before installing the overlays. It refuses to overwrite differing files. Run in that fresh tree through the machine's research launcher where applicable. Include the source, scratch and result directories in the storage plan.

~~~sh
export LEAN_NUM_THREADS=1
sh "$package/tools/rebuild.sh" index
sh "$package/tools/rebuild.sh" parent
sh "$package/tools/rebuild.sh" nine
lake env python3 -B "$package/tools/bench.py" .lake/nine-join-trials
~~~

The index stage checks the lists, the general first-onset argument and the grouping commands. The parent stage is a substantial cold rebuild of the previous proof graph and needs well over 100 GiB. Skip it only with the same inherited build already available. The nine stage regenerates all boundary proposals, verifies them and checks the full new proof including the [axiom audit](tools/Audit.lean). The benchmark is separate. The heavy source build requires considerably more time and storage than the portable evidence check.

The independent dynamical replay uses an ordinary C++17 compiler. Run from a scratch directory with the same `package` variable.

~~~sh
c++ -std=c++17 -O3 "$package/tools/certificate.cpp" -o literal
./literal LLLLLLLRL 756315030 452 -2 2 | cmp - "$package/evidence/literal.proof"
~~~
