# Twenty-two longer words and two calibration controls

These are separate blank-start confirmations of T. S. (Tim) McNamara’s [larger-board reports](https://github.com/timClicks/turmite-autoresearch/tree/e56a649706e0209c734ec5cc7a9ae3b0a064cba2/experiments). The source of each row is recorded in highways/targets.csv. The tabulated sha256 there identifies the evidence file or control page. The [candidate list](https://github.com/lcww1/turmite-field-atlas/blob/418d722c3c4c8c0fc264b9e171241bf27ced81c0/data/short-sweep/candidates.csv) was fixed before the replays. The detector extends the [Highway Atlas checker](https://github.com/lcww1/turmite-highway-atlas/tree/901bd64bde359fea2e829d55aea178436f0924c6/tools). No claim of priority is made for the reports. The two controls were already proved in the pinned atlas.

## Findings

All 22 reports matched the proposed primitive period, signed drift and earliest position clock. The seven length-nine and fifteen length-ten words have periods from 114 to 1,772. Nineteen paths begin after a billion moves and ten after ten billion. LLLLRLRRL is the latest report, with a path onset at 61,403,828,133. For 12 the full clock is later than the pose clock. LLLRLLRLLR illustrates the difference particularly clearly. Its first permanently translated positions occur at 59,167,953,343, incoming headings agree from the next move, and symbols agree from 59,167,953,627.

Both controls matched the entire published period trace byte for byte. LRRRLRRRR has period 832. LLRRRLRLR has period 17,552 and its path starts at 81,400,137,460. A cutoff at 4,096 cannot detect the latter at any depth. These trials targeted existing reports. They do not establish the detector's sensitivity on an untargeted sweep.

Relative to the [pinned ledger](https://github.com/lcww1/turmite-highway-atlas/blob/901bd64bde359fea2e829d55aea178436f0924c6/data/coverage/rules.csv), counting this proof evidence gives the following partition. Deduplicate later additions by literal word before combining with a newer catalogue.

| Length | Existing proofs | Additional verified reports | Exclusions | Finite only | Total |
|---|---:|---:|---:|---:|---:|
| 9 | 39 | 7 | 11 | 195 | 252 |
| 10 | 80 | 15 | 56 | 344 | 495 |
| Both | 119 | 22 | 67 | 539 | 747 |

## Clock conventions and method

One move turns on the old colour, increments that cell modulo the word length, then advances one unit. Start on blank at the origin facing north. Headings are 0,1,2,3 for north, east, south and west. Each trace row is an arrival before its next turn. Reflecting the externally reported word across the initial vertical axis reverses x. Changing the downward coordinate to north reverses y. Apply that conversion once to the sign of each reported displacement. No alignment is fitted to the output.

Use highways/verified.csv for the clocks, east and north displacement, and SHA-256 of each trace in highways/traces/. Path means positions repeat with translation D for all subsequent phases, pose additionally requires the incoming heading, and full additionally requires the old symbol. These clocks refer to the primitive positional period.

The only search inputs to detect.cpp are the word and a search start rounded up from the reported path hint. For hint h the window begins at 65,536 × (floor(h/65,536) + 2). It contains 262,144 incoming headings. A prefix-function calculation recovers the shortest possible period p up to 65,536. The vector D is the signed difference between positions p apart. A finite sample by itself cannot establish permanence.

At a candidate entrance let B be the tape, F the tape after one period and S the support read over the period. We check pose transport by D ≠ 0 and

> F(z + D) = B(z) for every z in the union of S + kD over integers k ≥ 0.

Only finite prefixes of these rays need testing. The entire earlier path was inside a guarded square, and once a ray leaves it all subsequent cells are blank. This identity transports every read needed by the next period and preserves the same condition on the remaining rays. Induction proves indefinite propagation. The primitive heading period is checked by excluding all proper divisors. Any shorter eventual positional period would also periodise the edges and give a shorter common divisor.

The first implementation undoes moves until the last position, pose and symbol mismatches have been identified. It runs the ray proof again at the resulting full onset. The logs preserve both the detector result and the three clocks.

## Separate arithmetic check

second/check_highway.cpp has a separate 40,000-square blank replay. It does not undo the ant or call the first program. It keeps the full-onset field B fixed, builds the histogram H of departures in the p-row trace and checks the following condition at phase i, cell v and copy k.

> B(v + kD) + Σ H(v + jD), summed over j = 1,…,k, equals B(v) modulo the word length.

Indeed, a prior copy contributes once per departure at the corresponding base site v + jD. The contributions of earlier phases in the current copy are identical to those of copy zero. Thus all read colours agree by induction. The check continues through the first point outside the replay square. From there, B and all later summands vanish. The program compares every phase with the CSV, checks primitive transport and tests both the prefix and the immediately preceding failure at each onset. second/independent.csv counts individual phase-copy comparisons. These are algebraic checks of future copies, not additional simulated moves.

## Rerun

In a clean workspace these commands verify a selected word, then independently check all 24. The second step can take several minutes. It creates a new copy of second/independent.csv, so run it in an extracted working copy.

~~~sh
mkdir -p build
c++ -std=c++17 -O3 highways/detect.cpp -o build/detect
build/detect LLLLLLRRRL 98762752 > build/one.csv
cmp build/one.csv highways/traces/LLLLLLRRRL.csv
c++ -std=c++17 -O3 second/check_highway.cpp -o build/second
python3 second/recheck.py
~~~

The original supervisor records the producer layout. To recreate it in an empty workspace copy highways/targets.csv to inputs/targets.csv and highways/{verify.py,detect.cpp,walker.hpp} to src/. Build the detector in build/ and point the HW environment variable at the pinned Highway Atlas checkout for the two controls. A portable recheck of individual candidates needs only the word and window_start from highways/verified.csv.
