# What can a local return pattern force?

A square cut from a genuine blank walk can admit **arbitrarily long returning excursions with an arbitrarily old nonzero read at the origin**. There are explicit examples for each of the nine short roots. The exterior is a different finite seed for each delay. This leaves recurrence and unbounded memory on the original blank walks open.

[Geometric proofs](PROOFS.md) · [Reproduce the witnesses](splices.py) · [Exact examples](splices.csv) · [Square bounds](boxes.csv) · [Blank-walk comparisons](matches.csv)

## Fixed interior, variable exterior

Take the state after the indicated number of moves from blank, at the origin facing north. Retain every colour in the radius R square. For every integer m ≥ 2 the construction changes finitely many exterior colours. **Add 8m to the last two columns** to obtain the first positive north-return time and the age of a nonzero origin read on that completion. Both clocks are relative to the chosen state. Age counts moves since the previous departure from the same cell.

| Rule | Blank time | R | Base return | Base age |
|---|---:|---:|---:|---:|
| LLLRR | 120500 | 10 | 164 | 132 |
| LLRRL | 100916 | 10 | 140 | 136 |
| LLRRR | 99864 | 13 | 204 | 196 |
| LRRLL | 24812 | 15 | 248 | 208 |
| LRRRL | 60376 | 10 | 268 | 212 |
| LRL | 61936 | 8 | 788 | 208 |
| LRR | 74340 | 44 | 6808 | 6784 |
| LRLL | 143792 | 23 | 12624 | 12620 |
| LRRR | 145284 | 44 | 19772 | 19012 |

For example, LRLL first departs the origin with colour 0. On the modified seed it next reads colour 1 there at move 12620 + 8m. Four moves later it returns facing north. The delay occurs outside the retained 47 × 47 square. Projecting literal repetitions modulo the root length preserves the walk and these nonzero reads. To retain a power's actual colours inside the square, lift each changed exterior colour to any representative modulo the root length.

In [splices.csv](splices.csv) only `start` and `stop` are absolute blank clocks. All other times start at `start`. The first eleven rows include two controls. Further rows show analogous reads at neighbouring cells with larger squares. The construction checks the original finite itinerary, then compares every position and verifies the exact age and first return for m = 2, 3, 257. The geometric argument covers all m ≥ 2.

## What the blank walk itself shows

[Cases](cases.txt) use the same horizons as the earlier north-return test. Coordinates increase east and north. At each departure turn on the current colour, increment it modulo the literal length, then move a unit. The initial state at time 0 is eligible as a gap start. Exclude the incomplete final gap.

* The LLLRR north states at 9003920 and 9513920 have exactly the same 3 × 3 colours `221/323/303`, north row first. Their next north gaps are 12 and 396.
* LLRRL at 7851004 and 7851656 agrees even on 5 × 5. Its gaps are 20 and 28.
* In [radii.csv](radii.csv) the minimum predictor radius is the first radius where **observed** equal squares always have equal gaps. The maximum excursion radius is the first radius that **forces** each completed gap against arbitrary exterior changes. For LLLRR those radii are 2 and 17. A successful lookup in this sample does not establish a local law.

[Profiles](profiles.csv) count returns before first exit and excursions exposed to the exterior. A first exposed start of −1 means none. [Matches](matches.csv) give maximal differences grouped by exact colour strings, including leading zeros. For each pair, a separate replay also tests 4096 extra steps on an exterior staircase.

## Exact controls

A 3 × 3 square either returns north or loses the head by step 4n for a rule of length n. [Counts](local.csv) cover all assignments, with one result per seed. Independent C++ and Vulkan simulations on a Ryzen 7 5700X and Radeon RX 6700 XT (RADV, Mesa 26.3.1) agreed on [145,090,978 outcomes](parity.txt). A symbolic count by cyclic substring constraints recovers every bin. These counts depend only on the cyclic word up to exchanging L and R. In particular they cannot distinguish LRL or LRR from the translating control LLR.

[Box bounds](boxes.csv) apply at any radius. The move columns bound prefixes with every pre-move position in the square, allowing a final exit. Closed columns require a final north return. North columns count positive north returns through that endpoint. The arbitrary and blank columns allow arbitrary starting colours and all-zero starting colours respectively. These are upper bounds, with no optimality claim.

## Reproduction

With Python 3.10+ and a C++17 compiler, run from this directory.

```sh
python3 -B splices.py | cmp - splices.csv
sh replay.sh
```

The second command rebuilds and compares all six CSV files in a temporary directory and independently replays the matching pairs. To repeat the per-seed GPU comparison use `sh replay.sh vulkan` with a discrete Vulkan GPU, host-coherent storage, Vulkan headers and loader, and glslangValidator. The default path is CPU-only. These are mathematical arguments with external computational checks. No Lean kernel certificate is claimed for this directory.
