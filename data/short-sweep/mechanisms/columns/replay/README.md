# Independent 19-letter replay and an eight-cell gate

[Local mechanism and conditional proof](PORTS.md) · [Replay checks](verify.log) · [Port checks](contacts.log) · [Kernel replay](proof.log)

The independent run reached column **135,611 after 182,561,689,253 moves**, having visited 18,386,903,045 distinct sites. The archived crossing records agreed on all 135,611 intervals for the clock, area, arrival pose, reach, right turns and first departures. Maximum reach was 32,731 columns. The 35 selected tapes total 62,419,510 bytes before compression. Their histograms all agreed, and the three complete tapes available in the earlier break study matched byte for byte. These finite results extend independent implementation agreement beyond column 68,000 through the defect.

## The event that changes the turn

The larger walk made two visits at distinct heights where the smaller walk had visited a single site twice. At the first visit both walks read 4. At the second, both move south after an eastbound 5 or 4. On the *next crossing*, at upper offset 593,339, the two westbound visits therefore see 6 and 5, giving opposite turns. The [six exact events](events.csv) use absolute clocks before turning.

[Conflict.lean](Conflict.lean) proves this mechanism for the physical 19-colour rule. Its `Replay` premises are six poses, three reads of 4 and three open time intervals with no other departure at the relevant site. The [external trace checker](conflict.py) tests those premises by walking all four complete read streams, without editing the trajectories. The local Lean implication and the numerical extraction have separate evidence. They do not amount to a kernel evaluation of the entire trajectory.

The [interval comparison](partitions.csv) cuts each crossing at the lead and then at consecutive visits to the eight-cell box. For columns 86,456 and 135,608, the passage from the upper gate to the first box entry increased by 132,492 moves including 65,930 additional right turns. The corresponding increases one column earlier were 98,304 and 49,152. The differences are the full 34,188 moves and 16,778 right turns above the shorter option. Every interior call of the box retained the identical string of old colours. [Partition script](compare.py)

## Start and frame

Begin `LLRLRRLLLRLLLLLLLLL` on a blank square lattice at the origin facing north. At each step use the old cell colour for the turn, cycle that colour modulo 19, and advance one unit. The [literal program](literal.cpp) uses physical coordinates with north increasing Y. For comparison with the [published break study](https://github.com/lcww1/turmite-field-atlas/tree/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions/breaktest), use its predeclared half-turn $(u,v)=(-X,-Y)$ for all reported data. No registration or fitted phase shift enters the calculation. The Golly bridge is restricted to shorter words.

The published recorder uses packed five-bit tiles and a separate narrow lower buffer. This run stores one full byte per site in a single array of whole columns and advances alternating horizontal and vertical steps using signed axes. There is no gate template, fold of repeated steps or predicted pose in the dynamics. The 40,960-column buffer covers the same vertical range on both sides of zero. The program aborts on a requested retired column, an out-of-bounds row or a crossing reaching its length guard.

On a new first arrival in reported column $x$, the only old physical column sharing its slot is $-x+40960$ or farther east. No access to that old slot is allowed with the old coordinate after the whole slot is cleared. Older evictions are covered by the same inequality. In one crossing, horizontal positions are checked after every horizontal move. The rows are checked before the next horizontal turn and are unchanged until the vertical step. When the crossing ends, the new blank turn is safe because the row has just been checked. The first column uses the zero-initialised array.

## Coverage and interpretation

The [crossing table](times.csv.gz) has one row per first-arrival interval. Row x ends on the first arrival at x+1. Its clock counts executed moves. Its area includes that new arrival. The column `reach` is the greatest westward distance behind x during the interval, `rights` counts right turns, and `virgin` counts first departures. Arrival on the next column is east by construction. The program has a finite guarded horizon, with no extrapolation or bound on the unobserved continuation.

[Compressed tapes](streams/) are grouped around 42,377, 61,880, 66,953, 86,456, 111,032, 116,105 and 135,608, each with the two earlier and two later crossings. Uncompressed bytes list the old values at consecutive physical departures, with 0 for first use, 1 through 18 for those colours and 19 for old colour zero after a wrap. The preceding crossing supplies the opening clock. Thus a previous writer can be located within a captured run. A missing earlier visit in the tapes leaves the previous writer unknown.

The [strip instrument](strip.cpp) separately uses a fixed two-dimensional array and explicit compass headings. It records all eight local colours immediately after the lead and every later local departure. The [short table](strip.csv.gz) covers columns 140 through 8,191. The board and contact strings use `0–9,a–i` for colours 0 through 18. Each entry contains westward distance and heading. Each contact also includes minus the row and the old colour, in the order distance, minus row, heading, colour. The [forecast](forecast.md) concerns these local observations. Direct observations on later columns are selected captures only.

## Reproduction

Use the frozen [decisions directory](https://github.com/lcww1/turmite-field-atlas/tree/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions) as `DECISIONS`. Run in the directory of this file. These commands are payloads inside the research launcher on the Mac mini. For regenerating the data, supply a fresh empty catalogue working directory plus two new paths for the Lean and native runs under the research volume.

~~~sh
python3 -B verify.py "$DECISIONS" . 135611
python3 -B contacts.py "$DECISIONS" .
python3 -B refresh.py "$DECISIONS"
python3 -B cutoff.py
python3 -B conflict.py .
python3 -B compare.py .
python3 -B catalogue.py "$CATALOGUE_WORK"
clang++ -std=c++20 -O2 crosscheck.cpp -o "$CATALOGUE_WORK/crosscheck"
"$CATALOGUE_WORK/crosscheck"
shasum -a 256 -c forecast.sha256
bash proof.sh "$DECISIONS" "$LEAN_WORK"
bash replay.sh "$DECISIONS" "$NATIVE_WORK"
~~~

The saved-data checks run on Python 3. The proof script builds the archived imports plus five new modules under Lean 4.34.1 and replays each through `leanchecker`. The full native replay uses Apple clang++ with C++20, a 64-bit address space and about 10.6 GiB of allocated tape. The [progress log](timing.log) gives completed crossing, absolute clock, elapsed seconds and cumulative nanoseconds per move. Concurrent work varied throughout, so it should not be treated as a speed benchmark.
