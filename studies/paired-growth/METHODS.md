# Reproduce the paired-growth study

[Research note](README.md) · [Lean](lean/README.md) · [Screen design](design.txt) · [Follow-up selection](followup.txt)

## Three levels of checking

From this directory, with Python 3.10 or newer and ordinary checks enabled, run the short independent replay and the portable audit.

```sh
python3 code/small.py
python3 code/verify.py
```

The first program runs two R-first ants from blank using a dictionary. The second unpacks [observations.zip](data/observations.zip) in a temporary directory, reconstructs the derived CSVs, checks the recorded Metal answers and replays head motion from the colour logs. It checks the selection of the seven longer runs, their shared prefix with the main screen and the endpoint comparisons. The roster and blank GPU summary are inputs. Repeating the long dynamics or GPU kernels requires the full commands below.

For the original one-trillion-move walk, extract [the evidence archive](control/rllllrrrr-trillion-evidence.zip) into a fresh directory. It includes the recorded hypotheses, evidence for the near miss, selected boards, checksums, move logs and source. From the directory containing `evidence/` run the following.

```sh
(cd evidence && shasum -a 256 -c SHA256SUMS)
python3 evidence/code/verify_small.py
```

That short check replays the two approaches, both crossings at 125 and 127 and checks the recorded write ledger. See `evidence/README.txt` for longer replays and [the original argument](control/crossing-proof.txt) for the nine-colour case. The [Lean project](lean/README.md) gives a general proof independent of the simulations.

## Cohort and coordinates

The input is Tim McNamara’s [702 surviving rules](https://github.com/timClicks/turmite-autoresearch/blob/9f933d66bcbdf405a81095a7c95a655773cf95b4/experiments/active/2026-11-survivor-slow-growers/results/classes.csv) at commit `9f933d66bcbdf405a81095a7c95a655773cf95b4`. Take all 143 marked `slow` by his `log10(side(10¹¹)/side(10¹⁰)) < 0.2` classification. The [roster](data/roster.csv) joins to his [growth table](https://github.com/timClicks/turmite-autoresearch/blob/9f933d66bcbdf405a81095a7c95a655773cf95b4/experiments/active/2026-11-survivor-slow-growers/results/growth_fit.csv) on the exact word. `python3 code/roster.py /path/to/pinned-checkout` checks both full file hashes, the rule set and the five side columns. Use the actual CSVs at this commit. The abbreviated classes checksum in the upstream narrative differs from the committed bytes.

The control is `RLLLLRRRR`. The 142 other rules are the comparison set. All start at (0,0), heading north, colour zero everywhere. A departure reads the old colour, turns accordingly, increments the departure cell modulo word length and moves one lattice unit. The atlas flips every letter in the word and reflects x, retaining y, rule phase and all clocks. Heading codes 0, 1, 2 and 3 denote north, east, south and west. For every landing retain the inclusive extrema over the entire visited set, even when colours cycle back to zero. The sampled maximum side is `max(east−west,north−south)+1`.

## Classifiers

For each first landing at odd `s = 2n+1 ≥ 21`, take the gap to the next side and record up to `8s+64` departures, stopping at the horizon. The trial restores all cell bytes before normal evolution continues. A matching crossing must end exactly on the first increase. The broader family requires integers `a,b ≥ 1` and admits the reflected turn word. All observed matches were direct in the atlas convention.

```text
turns     (LLRR)^a  LLLR  (RLLR)^b  RL
colours   0021  (0011)^(a−1)  0002  (1001)^b  10
```

Here exponentiation means concatenation. For the strict test fix `a = n−4` and `b = n−1`. The broad shape test leaves both free. A traversal of either straight leg advances two cells for each four departures. The window covers these legs inside a box of side s, and all strict tests had sufficient exposure. Gaps beyond the window are still recorded when the next side is reached. An empty gap denotes an open interval.

For each matching path, form the set of distinct departure cells, excluding the final landing. Replay from blank and count every departure from that set in `[T(s−1),T(s))`. The two-write test requires two distinct cells, exactly two writes, two differences in the first-read field, and write clocks `T(s−1)` and `T(s)−2`. A cell changed by a whole colour cycle still counts as touched. All first reads are checked against the replay. Counting only differences of endpoint colours would be insufficient.

The entry heading fixes local north. The entry itself fixes the origin shift to `(n−2d,n)` with `d=n−a`. Compare all first-read cells and the rotated visited bounds to the theorem. Check that the preceding even landing was the correct corner in this chart. A link additionally requires the preceding odd crossing to have passed the two-write test with the same inset, heading and a displacement of (+1,+1) to the current odd entry. This distinguishes a single prepared route from two in succession. The generalized colour, geometric and link analyses are exploratory. The written plans are local design records and carry no independent registration timestamp.

## CPU and Metal coverage

* The main CPU run made 1.43 trillion moves summed over 143 separate blank trajectories. The optimized four-step loop uses a guarded finite allocation and fails at its boundary. A separate scalar traversal audited the intervening writes for all 671 matches including the control.
* On the M5 Pro, the CPU and Metal implementations in `fork-runner.mm` independently evolved each blank board for 1,048,576 moves. The full output bytes, including the field, visited flags and walker state, agreed. A second Metal kernel took the CPU entry poses, bounds and 20,283,888 logged read symbols across 7,016 main windows. It recomputed first expansion within each window, orientation and both block lengths. All answers agreed. This second check shares the CPU read stream.
* Seven selected runs restarted from blank to 100 billion. At each even side an alternative CPU counter implementation saved cumulative visits. Subtraction at the next odd side counted writes, including cycles. Early events, checkpoint rows and shared route ledgers agreed with the main pass. All seven 100-billion sides agreed with the census. Metal checked 113 additional windows containing 328,072 input symbols. The five streak rules had 48 completed new pairs. The two isolated matches had 64 completed new pairs and one open arrival. Pairs starting before or at ten billion are excluded from the follow-up.
* Both GPU checks are bounded. The full ten-billion and hundred-billion histories were run on CPU. The seven later cases were selected after looking at the first screen. Results are conditional on the cohort, thresholds, side parity and horizons.

## Regenerate on a Metal-capable Mac

Use a fresh study copy. These commands write the study tables. Use a C++17 compiler, Apple Metal and Foundation, and Python with NumPy. Matplotlib is needed only for the plot. The worker counts are adjustable for the first two stages. The seven selected rules run concurrently.

```sh
mkdir -p work/raw work/long
clang++ -O3 -std=c++17 code/screen.cpp -o work/screen
clang++ -O3 -std=c++17 code/transfer.cpp -o work/transfer
clang++ -O3 -std=c++17 code/long.cpp -o work/long-run
clang++ -O3 -std=c++17 -fobjc-arc -framework Foundation -framework Metal code/fork-runner.mm -o work/fork-runner
clang++ -O3 -std=c++17 -fobjc-arc -framework Foundation -framework Metal code/metal.mm -o work/metal
python3 code/run_screen.py work/screen work/raw 8
python3 code/transfer.py work/raw work/transfer 5
python3 code/blank_gpu.py work/fork-runner work
python3 code/tabulate.py work/raw work/metal
python3 code/long.py work/long work/long-run
python3 code/score_long.py work/long work/raw work/metal
python3 code/fields.py work/raw work/long
python3 code/pack.py work
python3 code/verify.py
python3 code/figure.py
```

## Data guide

| File | Contents |
|---|---|
| [rules.csv](data/rules.csv) | Main rule counts and longest runs of consecutive odd sides |
| [roster.csv](data/roster.csv) | Both conventions, role and Tim’s five side values |
| [blank-gpu.csv](data/blank-gpu.csv) and [endpoints.csv](data/endpoints.csv) | Early CPU/GPU agreements and four CPU checkpoints per rule |
| [windows.csv](data/windows.csv) | All main odd arrivals, exposure, timings and SHA-256 of ASCII read strings |
| [routes.csv](data/routes.csv) and [family.csv](data/family.csv) | All main shape matches with counts and checks for the variable-length word |
| [later.csv](data/later.csv) and [later-windows.csv](data/later-windows.csv) | Seven selected summaries and every later odd arrival |
| [fields.csv](data/fields.csv) | Entry conditions, alignment and links for both phases |
| [observations.zip](data/observations.zip) | Raw logs and binary Metal answers for the portable audit |

In the archive, `.events` rows give side, clock, x, y, heading, west, east, south, north, visited count and a string of single-digit pre-read colours where sampled. `.checks` gives clock, side, x, y, heading, visited count, width and height. `.transfers` and `.ledger` give side, distinct path cells, colour differences, distinct touched cells, writes, start flag and two-before flag. Metal results contain four little-endian signed 32-bit integers per window, giving gap within the window or zero, orientation (−1 absent, 0 direct, 1 reflected) and the two block counts.

The reading view at [GitHub Pages](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/) is generated from the note and the rule table with `python3 code/page.py` using markdown-it-py. To check the published study files, run `shasum -a 256 -c SHA256SUMS` from this directory.
