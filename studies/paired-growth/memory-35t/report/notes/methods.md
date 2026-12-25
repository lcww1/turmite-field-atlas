# Evidence and limits

Liam Welsh (lcww1) · 34–35 trillion moves · 25 December 2026

## Physical and reduced walks

Start from the exact field after 34 trillion moves at (0,0,N). A cell record is two little-endian unsigned 64-bit integers, the number of departures and the clock immediately after the last departure, with zero for untouched. The digit is the departure count modulo ten. A tabulated clock for a read denotes completed moves before the read. The rectangle spans x = −55…76 and y = −76…75. A pose has incoming heading N, E, S or W, numbered 0 to 3. The first repeated pose H = (0,0,N) ends a trip. A visit to the cell from the southward heading is a different event.

The Ryzen used [the recorded source](../input/access.cpp) to advance the physical trajectory. Checkpoints include the two cell ledgers and current pose. The M5 independently replayed ten-billion blocks with Cartesian coordinates, including selected home fields. The [ledger filter](../code/ledger35.py) checks whether departures could have switched a turn on a watched circuit. It saves trips with possible changes or physical visits. [The scoring pass](../code/check35.py) reconstructs each selected trip, retracing frozen circuits as the actual writes take effect. It also checks the initial and final digits of each scored trip, its rank, full event sequence and attachment at the return home.

The faster [advance calculation](../code/advance35.py) used the single initial board. It used upper-half excursions, the reflection at home and the current bounds. It ran independently of the new checkpoints. Each ten-billion comparison uses the last complete home at or before the checkpoint, its trip rank and the SHA-256 digest of all 20,064 digits. The ledgers and the current pose at the physical cut have separate checks. If a final trip is incomplete its observed prefix is kept distinct from the closed trips.

## When the evidence arrived

[Calls](../forecasts/advance35.jsonl) were appended and flushed locally. [A separate observer](../forecasts/observations.jsonl) sampled the latest Ryzen checkpoint and sparse record after each call. Compare the [local mirror log](../forecasts/mirror.txt), the [next sparse records](../forecasts/receipts.csv) and the [timing table](../data/timing35.csv). Timestamps are local UTC on the M5. The sparse receipt clock uses the local arrival file’s modification time. These measure evidence availability. They do not time a particular processor instruction. There is no independent timestamp authority.

The [shared-tile hypothesis](bridge-call.md) was recorded after the advance algorithm had produced the later calls and before the physical observation. Its [record](../forecasts/bridge-stamp.txt) includes the then-current checkpoint, sparse position and note digest. The colour comparison was designed after the observation. These are three distinct levels of evidence.

## Why the four trajectories agree

At the starting clock both (45,1) and its reflection (45,−2) have count 39. Start with (45,1). The two actual departures there read 9 and then 0. The 9 prepares the 0. On a copy, change only the starting digit from 9 to 7. The first two reads become 7 and 8. All four reads turn right. Between departures at this tile, the fields agree at every read site. Induction therefore couples every physical move of the two runs up to a third read there. The [departure ledger](../data/tile35.csv) checks that the original count grows from 39 to 41, with the sparse log giving the two read clocks and the pointer from the second back to the first.

[Parallel35](../lean/Parallel35.lean) proves equality of the entire pose itinerary under the two-read bound, with no assumption that the edited field is a reachable home field. Its third-read theorem gives different next positions if the tile is reached again. There is no prediction of when that might occur. This is a local edit to the starting field. It does not assert a second trajectory from a blank board and does not require a second trillion-step simulation.

The lower cell was read at 34,426,230,199,165 and 34,674,517,095,645. It also has exactly two departures, taking 9 to 0 and then 1. Apply the same theorem for row −2. Since the upper edit preserves every visited pose, including the two lower departures, we may apply the lower edit to the upper copy. This proves agreement for all four initial choices. In particular, a symmetric edit of both gates suppresses the western connection on this trip while preserving the physical centre visit. The two single edits both connect the targets to one another at the next home. The two symmetric choices keep them separate. This is a four-case result for these measured backgrounds.

The [short physical replay](../examples/tile35.py) makes the effect visible on each affected circuit. With only the upper cell edited, after the second departure one copy has digit 1 and the other 9. The positions and headings agree while the frozen routes can disagree. In particular at the end of the 380-move read trip, one field separates the centre and western circuits and the other leaves them joined.

## Four-step census and earlier comparisons

[The complete census](../code/squares35.cpp) independently walks between corresponding complete-home cuts. It groups consecutive identical square routings only until a digit changes turn or the block ends. It verifies the endpoint digits, every cell’s count difference and the total number of trips. Its [block tables](../data/blocks35/) have a first line giving the two home clocks, total trips, square trips, groups and sum of the traced exterior lengths. Remaining lines give right-turn flag, exterior permutation as an integer, query number (centre 0, western 1, marker 2), slot, 10u+v, count and first clock. Each trip is counted once for each target. Use [totals](../data/totals35.csv) for a count without repetition.

[The historical pass](../code/history35.py) uses the 304 earlier saved moments for centre and marker to 25 trillion and the subsequent three-heading records. It checks continuity of each stored circuit and fills short gaps whenever a detached circuit reaches the six possible square sites. Unless its circuit touches these sites, the target cannot be on an exterior arc. A change of circuit requires a switch at a circuit site. Inside each relevant gap it replays every intervening move and requires the *entire* next saved board. Coverage before 34 trillion relies on the prior event extracts. The western example before 25 trillion is a separate replay of a marker field. The new full census cross-checks all exterior counts against this sparse method in the fresh interval. See [the finite classification](geometry.md) for the proof boundaries.

## Shorter comparisons and growth

The rotated tests retain development thresholds and exclusion keys from the previous experiments. A fair pair has equal radius and opposite outcomes within the specified horizon. Ties receive half credit. Report all rows and the first per key separately. Some rows share trips and cells. [All horizons](../data/predictions33.csv) and [rank comparisons](../data/compare33.csv) are descriptive comparisons from one trajectory. Overlapping events are not independent trials. The suffix 33 identifies the original design.

Physical width and height come from the recorded extrema. A forced approach on a copy tests what follows **if** the entry occurs with the required field. Only two natural first arrivals at sides 153 and 154 can settle the proposed interval. A minimum remaining trip count [at a protected entry](../data/next-bounds.csv) gives no deadline.

[Study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/memory-35t/) · [Reproduction](../../README.md) · [Kernel log](../data/proof.log)
