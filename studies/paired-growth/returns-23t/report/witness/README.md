# Replaying RLLLLRRRRR between home returns

Liam Welsh (lcww1) · December 2026. Thanks to Tim McNamara for the slow-grower census and the starting research question.

Run from this directory with Python 3.11 or newer. The scripts use only the standard library. They do not contact a network, change the input files or need a long simulation.

```sh
python3 -B natural.py
python3 -B pairs.py
python3 -B delayed.py
python3 -B spacing.py
python3 -B gap_replay.py
python3 -B strips.py
python3 -B marker.py
python3 -B local_replay.py
python3 -B splice.py
python3 -B centre_controls.py
python3 -B return_marker.py
python3 -B relay.py
python3 -B lift.py
```

## Reading the files

A numbered binary is an **observed board at home** at the specified number of completed moves. Each byte is a digit from 0 to 9. Read across each row from x = −55 through 76, in increasing order of y from −76 through 75. North increases y. Headings 0, 1, 2 and 3 mean north, east, south and west. Read before writing. Turn left on 1–4 and right on all other digits, increment modulo ten and move one square. Home means the pose (0,0,N). Every new trip inherits all writes from the previous one.

## Two neighbouring cells

`natural.py` starts from the clocks in [examples.csv](examples.csv). Each example makes twelve successive trips longer than four moves. The next trip takes the right-hand square through (0,0), (1,0), (1,−1), (0,−1). It repeats until one of the first two digits turns left. The two-digit codes in the tables always put home first, then east. Code 65 means 6 and 5, including when a leading zero is significant.

`pairs.py` constructs the graph on 100 digit pairs, checks the two local bounds and tests the older 12-trip starts. The graph allows extra transitions. Its maximum length of 12 also occurs in the measured walk. The full report includes a Lean proof that a physical trip obeys the graph restrictions.

## Matching the thirteenth passage

The target is a local experiment at y = 3. The source strip is a copy of the board at 19,000,000,000,104 moves. The function `supplied` in [feeding.py](feeding.py) maps two boundary orientations to a common upper strip. It traces the prescribed passages on a separate copy and installs only initial digits. All subsequent turns and writes in `delayed.py` are literal. The thirteen requested passages use inlets −1 six times, +1 six times, then +3. Each has exactly one entry. The last landing must be at (−6,2,S).

| Group numbers | Difference in landings | First possible trip for contact 13 under the tested conditions |
|---|---|---:|
| 67–90 and 132–140 | First six land at −2, second six at −4 | 21 |
| 66 and 131 | Passage 12 lands at −6 | 21 |
| 65 and 130 | Passage 6 lands at −4 and 12 at −6 | 23 |

Require the first twelve trips to be consecutive and all intervening trips after the twelfth to stay below the strip. Upper poses may occur only once per trip and a second read of a cell must follow an odd first read on that trip. Both properties hold for the walk from blank. Each short example obeys these restrictions. A changed height, repeated contacts or earlier gaps change the question.

The three `free-*.json` files contain alternative finite starts as upper triples [x,y,digit] with other sites zero and reflection about y = −½. The script checks the same positions and headings, the same strip reads, and row, column and local conservation conditions at every home. Some interior read digits differ. **Reachability of those constructed boards from blank is unknown.** The original, unbalanced patches in `feeding.py` and `pairs.py` are controls. The earlier `balance.py` checks alternative starts for the shorter examples.

### Rechecking the lower bound

The optional stand-alone search needs a C++20 compiler. Its output must match [slots.csv](slots.csv). It explores billions of small recursive states.

```sh
c++ -O3 -std=c++20 slots.cpp -o slots
./slots > replay.csv
cmp slots.csv replay.csv
```

Each row of the output counts search calls and distinct surviving products of initial digit sets. The search first allows any excursion outside x = −1…2. Any east exit on the last candidate trip could reach the target. Next it adds the columns at −2 and +3. The last window spans −3…3. At every stage a real path can take its actual turns and its actual re-entry lanes. An exit may also finish the upper half outside the box. A real solution would therefore leave a nonempty product at every stage. No product survives the last search through trip 20, or through trip 22 for the early exceptional landing. The earlier two templates coincide in the search because both of their twelfth landings are west of the observed box. This is an independent computational exclusion. The full report includes a different Lean reduction with four finite native checks for the two entry bounds.

## Interrupting the six contacts

At 21,136,968,641,932 the measured walk makes four matching contacts at y = 2, misses the strip twice, then makes two more matching contacts. At 21,136,968,642,100 it leaves home for the shifted entry +2 and landing −3. The two missed contacts take 4 and 12 moves. The two alternative initial fields in `spacing.py` differ from each other at a single reflected pair, (−1,0) and (−1,−1). They put one silent trip after contact 3 or 6 and reproduce every upper strip read. These edited fields are controls and fail necessary conditions for a home reached from blank. The measured example has two silent trips.

`strips.py` checks every measured consecutive six with y = 3, inlet −1, landing −2. The recorded walk continues from home. A separate hypothetical probe begins at (+1,3,N) on a copy. Only that probe is forced.

## Openings at the centre and marker

Use `local_replay.py` for the short check. The numbered clocks count physical moves completed before the read. Each binary concatenates one 20,064-byte field per clock, in the order of its accompanying text file. The historical pairs are in `prior-centre` and `prior-guards`. The two trips beginning at 22,399,200,308,000 are in `release`. The more recent fields are in `candidate` and `guard-boards.bin` with `guard-clocks.txt`. Files deliberately overlap for small self-contained comparisons.

- `marker.py` checks the two earlier trips that gave four short marker windows. It reads the historical fields and `prior-marker.csv`.
- `splice.py` checks the exact cut test and the minimum number of subsequent routing changes that would have to be suppressed for final or continuous access. These are calculations on a fixed physical trace. Only the unmodified route is an observation.
- `centre_controls.py` checks all 1,541 cases with zero, one or two omissions among the 55 later changes. It also makes four separate evolving walks using the field at 22,409,279,148,008. It changes the two 3s at (25,5) and (41,2) to 1 separately and together, with reflected and balancing edits, and checks every incoming pose on the first trip. The edited starts satisfy the listed conservation tests. Reachability from blank is unknown.
- `gap_replay.py` replays the current interval's measured gaps in `gaps.csv`. A shift of the inlet alone does not imply the specified landing.

The earlier measured shift at 21,136,968,641,932 and the prior centre and marker starts are comparison cases from earlier intervals. All binary fields here contain data only.

## How the marker became accessible

Start with `relay.py`. It checks 14 measured departures and every pose on the marker loop between them. The eleven boards in `inner.bin` correspond to `inner.txt`. They include excursions staying entirely below radius 34. The clock in each case is a number of moves completed. `return_marker.py` works back seven trips from the first hit, checks the near miss and replays the two visits. The second case in `centre_controls.py` changes (40,3) with a balancing change at (−41,3) and their reflections. It preserves all 300 poses on the first trip and reaches the centre on the next.

For an optional longer test, compile and run from this directory.

```sh
c++ -O3 -std=c++20 delay.cpp -o delay
./delay
```

This evolves two boards from the home at 22,765,673,076,564 for over 1.33 billion moves. On the second copy only, reduce the starting digits at (42,6) and (−49,6) and their reflections by two modulo ten. Both changed values preserve the initial turn. The early read of 0 becomes 8. The next visit reads 9 in place of 1. Only the unaltered start has measured provenance.

## One more row below the strip

`lift.py` translates the supplied strip west one and north one, preserving heading parity. For each of 37 groups it checks the translated reads, entry and landing on each of the first thirteen contacts, and six intervening squares. The files for 66 and 76 pass the conservation checks and represent 35 groups. The file for 65 represents groups 65 and 130 and fails the conservation checks. It is a local comparison only. All three starts are edited and nothing here establishes the earliest possible trip at height four.
