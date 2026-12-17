# Predicting one edge from the last

The two open blank starts at length 21 give an unusually sharp test. Four billion moves into the second walk, the fitted west-edge rule predicted that **the very next discovery** would be (−14,166, −14,131) facing west. The head arrived at move 4,000,037,263, after a further 37,263 moves. Sixty-one moves later the head reached the predicted south edge at (−14,166, −14,146).

[Predictions made before extending](next.csv) · [Observed clocks](next-observed.csv) · [All edge scores](scores.csv) · [Second time test](timings.csv)

## First extension, from four to five billion

A record is the first arrival at a more extreme column or row. Its area counts every site reached so far, including the current one. The [first forecast](plan.md) used the first 400 + q records on each modelled side in the [preceding study](../guards/README.md). For each side at distance x the transverse coordinate is affine with a parity correction, and the area increment is ax plus a periodic offset. The slopes a are 2 and 4, respectively. The periods q are 4 and 182. The first word has three advancing sides and a southern limit of 19 through the observed run. The second has four advancing sides.

| Word | Area at four billion | Area at five billion | Earlier records checked after fitting | Further records matched |
|---|---:|---:|---:|---:|
| LLRLRRLLLRLLLLLLLLLRL | 398,252,227 | 497,067,629 | 58,620 | 7,015 / 7,015 |
| LLRLRRLLLRLLLLRRLLLRR | 396,799,930 | 496,277,944 | 53,970 | 6,668 / 6,668 |

The [first replay](replay.cpp) agrees with all 80 earlier coarse poses and areas at multiples of 100 million. It also agrees with all seven specifically forecast next edges and all 13,683 new records, jointly testing position, heading and area. These are deterministic checks on two walks. They are correlated observations. The earlier coarse records were known before the forecasts. No arrival times were forecast in this first stage.

## A reduction of the clock question

Looking at one edge at a time hides the source of the timing variation. Instead, order all record events by physical time and break the circuit into consecutive pairs. In the five-billion records, starting at distance x ≥ 400 on the departing side, the following formulas fit.

| Word | Movement between consecutive extremes | Elapsed moves |
|---|---|---|
| First | East to north | 61 |
| First | North to west | 8x + 5 if x even, 8x − 7 if odd |
| First | West to east | Open |
| Second | West to south | 61 |
| Second | South to east | 8x − 271 if x even, 8x − 259 if odd |
| Second | East to north | 8x plus one of six offsets, indexed by x modulo 182 |
| Second | North to west | Open |

In this table x is a positive distance. A departure from the south edge at y = −500 has x = 500. The six offsets are −175, −167, −163, −147, −139 and −135. The missing duration is the one that brings the head back to the beginning of the next circuit. It prevents an absolute time forecast across successive circuits.

We [fixed a second test](intervals.md) after seeing the five-billion results. The [forecast table](intervals.csv) contains the next 26,000 potential records per word in order, including the expected area, Cartesian position and heading. It gives an exact interval for the specified transitions and leaves the others blank. The [second implementation](second.cpp) uses a transposed board, a different encoding of old colours and explicit rotations of a displacement vector. It starts at zero independently.

Both replays reached seven billion moves. All 23,681 new edges matched the precomputed area, position and heading. Of these, 16,751 also carried duration forecasts. **All 16,751 durations matched exactly.** The remaining 6,930 had no time forecast. The second implementation reproduced every earlier edge through five billion, including its clock.

| Word | New geometry checks | Correct durations / issued | Unforecast intervals | Area at seven billion |
|---|---:|---:|---:|---:|
| First | 12,111 | 8,074 / 8,074 | 4,037 | 693,374,823 |
| Second | 11,570 | 8,677 / 8,677 | 2,893 | 695,251,775 |

In the second walk one unforecast north-to-west journey took 1,506,091 moves at north distance 16,185. This is more than nine times the longest of the forecast passages on that walk in the new range. The unresolved part of the clock carries substantial variability.

The next mechanistic target is to identify the incoming strip of colours that produces each regular passage, then prove it is regenerated. A repeating strip of old reads can be tested separately from the long passage that creates the next strip. An all-time schedule, a limiting speed and a complete classification of these two walks remain open.

## Reproduction

Use a fresh copy of this folder beside the guards folder. Python 3.11 or later and C++17 with assertions suffice. The saved-data checks are fast. The first lock records paths in the original job layout. The scorer checks the file hashes against the portable sibling paths.

~~~sh
python3 -B score.py
shasum -a 256 -c intervals.sha256
python3 -B intervals.py --score
~~~

To regenerate both stages in a disposable copy, first compare the saved results with the output of the commands below. The large grids are allocated virtually. Use a 64-bit process and run one walk at a time.

~~~sh
c++ -std=c++17 -O3 replay.cpp -o first
c++ -std=c++17 -O3 second.cpp -o second
for w in LLRLRRLLLRLLLLLLLLLRL LLRLRRLLLRLLLLRRLLLRR
do
  ./first "$w" > "$w.csv"
done
python3 -B score.py
python3 -B intervals.py
shasum -a 256 -c intervals.sha256
for w in LLRLRRLLLRLLLLLLLLLRL LLRLRRLLLRLLLLRRLLLRR
do
  ./second "$w" > "later/$w.csv"
done
python3 -B intervals.py --score
~~~
