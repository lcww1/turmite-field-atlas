# Rechecking the ten-letter replay

The rule is exactly `RLLLLRRRRR`, the starting site (0, 0), heading north, with every cell initially zero. In this note x increases east and y north. Heading codes 0, 1, 2 and 3 mean north, east, south and west. At clock t read the old symbol c, turn according to letter c indexed from zero, increment c modulo ten on the departure cell, then advance one unit. The landing clock is t+1. A zero symbol need not indicate an unvisited site.

## Portable audit

Run in this directory with Python 3.11 or newer and LZMA support. Allow about 80 MB of temporary space. The script verifies all 364 raw file hashes, rechecks each restart, replays the short windows and home circuits, and regenerates the derived tables and all three viewers in a temporary directory. It compares their bytes with this release. The seven Swift comparisons are separately recorded.

```sh
shasum -a 256 -c SHA256SUMS
python3 -IB code/verify.py
```

On Linux, `sha256sum -c SHA256SUMS` also works. To keep the regenerated files, give the verifier `--build` and a new folder name. The optional `node code/test-viewers.cjs` tests the map and crossing controls. To rebuild the article run `python3 code/page.py` with markdown-it-py installed. It reads the parent page style.

## Raw inputs and generation

The [archive](evidence.tar.xz) contains four scientific records per directory. The original 100-billion run is in `input`. The 90 continuation directories in `raw/chunks` are labelled by the ending clock in billions. Each has its own `counts.bin`, `events.csv`, `samples.csv` and `reads.csv`. The last file records the old symbols starting from each new odd side s ≥ 21 for up to 8s+64 moves. Each event or sample row indexes a rectangle by offset and byte length. Iterate y from south to north then x from west to east. Each cell holds two unsigned 64-bit little-endian integers, cumulative departures and last departure clock plus one. Both are zero for an unwritten cell. Add the current head to all positive-count cells for the visited set.

The production walk on Arch x86-64 used one low-priority CPU, GCC 16.2.1 and the two included C++20 sources. The guarded grids stop at their boundary and never wrap. All inputs to the dynamics were the rule, horizon, move budgets and, for continuation, the preceding state. No recorded Atlas expansion clocks supplied the trajectory. The [design](design.md) preceded the extension. Home and first-contact analyses were retrospective.

For a fresh run build both tools, then invoke each from its own empty output folder. The following commands compile only.

```sh
g++ -std=c++20 -O3 -march=native -Wall -Wextra -Werror code/blank.cpp -o blank
g++ -std=c++20 -O3 -march=native -Wall -Wextra -Werror code/continue.cpp -o resume
```

* Give `blank` the arguments `RLLLLRRRRR 100000000000`. Feed ascending absolute clock targets on standard input with gaps at most 2,000,000,000. Include 1,048,576 and every power of ten from 10⁷ to 10¹¹. Use the same sample clocks for identical offsets.
* Invoke `resume` with the word, next segment end, absolute path to the preceding counts.bin and final horizon 1000000000000. The first input line is the final samples.csv row of the preceding run with commas replaced by spaces, in the original column order. Then supply absolute clock targets at increments of two billion through this segment's end. Segment ends range from 110 billion to one trillion in ten-billion steps. Save results in a separate directory for each invocation. Each process reports progress on standard output. Read it as the run proceeds.
* Only C++ ran the full extension. TurmiteCore at revision `a6d05fc242f0ca3c82384ca71b31022b88837bfa` under Swift 6.4.2 matched the [listed intervals](dataset/swift.csv) from saved starting states. Comparisons covered the full head, nonblank field and tracked sites united with the starting history. Digests use local segment lengths. The first header-only import was excluded and the checks rerun with LF input and row-count validation. The Swift implementation is outside this evidence bundle.

## Reading the tests

For odd s = 2n+1, compare the two-leg pattern to the ordered turns and old symbols in the [design](design.md). Measure inset as n minus the observed first-leg block count. The set of distinct departure sites ends before the final landing. Subtract site counters at the previous even landing from those at the odd entry to count all preparation writes, including full cycles. Require two distinct sites with one increment each, at T(s−1) and T(s)−2. The verifier checks the earlier 45- and 8-write exceptions, all 58 prior matches, both new crossings, and the complete ledger at each new even landing. The 32 approach steps in the crossing viewer were recovered by reversing the landing heading and the predecessor's increment. They were then checked forwards.

For the wait decomposition, advance from the even landing to the first home visit and reverse from the next odd landing to the last home visit. For the open wait, reverse from the cutoff. Verify the full counts in both directions and compare their reflection across y = −½ at home. Freeze each tile's turn at the last home before an odd entry. Trace to the next directed home and independently check the changing field along every step of that circuit, both arrival states and the next home counts. The long intervals between circuits are measured from stored counters. The audit does not rerun the trillion moves.

Within any closed home-to-home interval, let U(y) count northbound crossings into row y. The same number cross back. The total departures V(y) from cells of even x+y in row y count vertical arrivals because the endpoints coincide and every step turns. Thus V(y) = U(y) + U(y+1). Alternating the row totals from y = 0 upwards gives U(0), the number of northbound crossings at all x. This does not by itself count directed home returns. Direct replay of the 17 positive middle intervals of at most 250,000 moves found all 53,856 such crossings at x = 0.

[contact.csv](contact.csv) tests the next route and the west neighbour of its expected second-write site. Undo the two moves into an odd entry and compare with the previous even state after its first departure. Unchanged departure counts certify no intervening touch on those monitored sites. The final row remains pending. No theorem about future arrival poses, the timing split or indefinite persistence follows from these finite checks.
