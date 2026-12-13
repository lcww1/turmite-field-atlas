# The next doubling

Run the checks from the directory containing both depth/ and analysis/. Python 3.11 or newer is sufficient for the portable check. Keep assertions enabled.

~~~sh
python3 -B analysis/src/audit.py
~~~

The portable check recomputes the prior slopes in 42-digit arithmetic and checks the forecasts, sample history, outcome bookkeeping, continuation checks, seed digests and reported estimates. It reads finite records and computational witnesses. Full unbounded states, host executables and bulky machine-dependent native checkpoints stay outside this package.

## Design and estimation

- [Registration](../depth/REGISTRATION.md), [timestamp](../depth/frozen.utc), [predictions](../depth/predictions.csv) and [digest list](../depth/freeze.sha256) were fixed locally before extending any observation. The underlying [Field Atlas cohort](https://github.com/lcww1/turmite-field-atlas/tree/601b674e8d8c0b4d5d5c088b4eb677d3370e87f5/data/short-sweep/trillion/depth) had 95 members. Only the 92 compact finishers reached this study. Each family is the least rotation of a primitive word or its whole L/R reflection. The actual walk always uses the literal recorded phase.
- [Actual stops](tables/stops.csv) retain run length and observation count. [Scheduled observations](tables/samples.csv) include the shared starting clock and label each point as direct or translation. The clock counts moves already made. The origin and the current head always belong to visited area. Old and new stored records use the order time, area, width, height, x, y, incoming heading, minimum x, maximum x, minimum y, maximum y. Axes point east and north. Headings begin at north and increase clockwise. Turn according to the old symbol, increment modulo word length and move one unit.
- [Endpoints](tables/endpoint.csv) include both growth and shape. The fill is area divided by bounding-box area. The moment ratio and fourfold radial Fourier amplitude are calculated using the same procedure as the trillion-move sweep on the terminal state. A compact label here is an empirical endpoint label. It cannot exclude changes within a sampled interval, a longer period, or a later exit.
- [Forecast errors](tables/scores.csv) are in percent, signed as predicted minus actual, divided by actual. Mean absolute error uses the absolute value before averaging. The pooled forecast averages prior slopes of every word outside the target cycle with equal weight per word. In the cycle-weighted evaluation first average absolute errors within the target cycle, then average cycles equally. Signed errors are averaged separately. Negative leave-one-family-out gaps mean smaller error than the fixed exponent. These diagnostics omit one target family from evaluation and preserve the frozen forecasts.
- [Growth](tables/growth.csv) compares log ratios across adjacent quarter decades, using the recorded rounded clocks, as well as the full doubling. The signed change in normalised area is 100 times the change in A/t^(2/3) divided by its initial value. Standard errors summarise dispersion across the stated units, with no claim of random sampling. Conditioning and the separate all-walk estimate answer different questions.

## Implementation checks

The old checkpoint SHA-256 values, native CRCs and 73 saved samples per walk were checked. The stored area, including a virgin terminal head, and all four extents were recounted. An independent local update loop rolled colours back 250,000 moves and replayed forward to the boundary, then compared another 250,000 forward moves with the scalar walker. Reverse motion recovers colours and pose. It cannot reconstruct earlier visit flags. See [join records](../depth/join.txt).

The production continuation interleaves up to four **independent** boards on a core. It never superposes ants. An axis can change by at most half the block length rounded up because every step turns through a right angle. The worker skips extent updates only for a block wholly inside the known box. Elsewhere it records each first departure and explicitly includes the final head. Tests compared scalar and interleaved cells, clocks, headings and bounds, and split and uninterrupted restarts gave identical bytes in the four controls. A virgin margin is checked before moving. The analysis preserves the original clock if the spatial or area guard fires. The period screen checks headings through 65,536 and verifies all forward reads on the proposed translation. It also runs at the final endpoint.

For the three remaining phases of LLRLR, Golly 5.0 and the pinned production CPU bridge were checked on finite restrictions at both ends. Each restriction preserves the first colour of every site read or reached in the next 4,096 moves. A second set of finite checks begins at the full onset of each new highway and spans eight periods. Archived hashes cover the complete restricted states at recorded physical clocks. They do not measure visited history. All checks preserve the literal rule, heading and signed coordinates.

## Positive cases

The .row fields in late/ are word, period, east, north, position onset, pose onset, full-event onset and physical stop. The matching .csv is one complete trace from the full onset. At a candidate, onset.cpp inverts updates from the stopped state to locate the last discrepancies. The independent second.cpp starts from blank, checks either side of each onset, excludes shorter heading periods, then verifies equality of the future reads by summing all earlier translated departures per phase. It does not use the checkpoint.

Area is checked separately. The .area.csv records additions at each phase from the physical stop, including arrivals. area.cpp checks translation of visit flags on every relevant forward ray. The .proof row records the physical area, gain and number of visit comparisons. The .tail.csv applies integer translation to omitted samples and records the first crossing of the physical two-billion-cell limit when applicable. No walk was physically run beyond that limit here.

An independent scalar continuation from the stored trillion checkpoint produces the .prefix record. It checks each intervening scheduled sample, records the actual support rectangle at full onset and compares the entire stopped plane including visit flags with the batch result. The second audit groups period sites modulo the drift. A first arrival at the leading site of each class contributes one new cell once beyond the prior support. We use the maximum projection of the measured pre-period rectangle on the drift. The allocated grid is larger than that rectangle and does not give a sharp enough bound here. Each area increment and each translated extent is verified separately. A huge exponent during a transition cannot describe the eventual steady highway growth.

## Longer replays

Use a 64-bit host with C++17, zstd and zlib. Adapt the Homebrew include and library flags if required. The first line of commands builds the replay tools. The blank replay of the new highways may take hours. The last command reconstructs any chosen short walk from blank using a new scratch directory, without needing old snapshots.

~~~sh
bash depth/src/build.sh depth batch check_batch frontier
bash analysis/src/build.sh
build/check_batch
bash analysis/src/blank.sh
python3 -B analysis/src/replay_short.py LLRRRLRR scratch-replay
~~~

The field-wide controller in depth/src/supervise.py is a record of the original macOS run. It expects pinned, ABI-specific input snapshots and original build fingerprints. Use the portable scripts above for reconstruction. To remeasure morphology from reconstructed outputs, pass a directory containing the new .done and .zstblocks files and a fresh output directory to analysis/src/measure.py. That optional step needs NumPy. On the mini run research from an external working directory using the installed job launcher.
