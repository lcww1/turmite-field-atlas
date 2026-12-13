# Highways reached after 100 billion moves

The fixed cohort contains 95 primitive short words which met the earlier compact criterion. The individual late detections are in highways.csv. These words were finite-only records in the [pinned Highway Atlas](https://github.com/lcww1/turmite-highway-atlas/blob/901bd64bde359fea2e829d55aea178436f0924c6/data/coverage/rules.csv). Here “late” means later than the previous search horizon. No assertion of discovery priority follows.

## Evidence chain

1. Each word was run from blank using the fixed selection, sample times and guards. The detector triggered inside the allocation boundary. The verified_at clock identifies the physical stop and is later than the path, pose and full onsets. It is preserved in depth/records/WORD.done and in the WORD.row files. The latter contain the word, period, east and north displacement, three onset times and stop clock.
2. At the frozen physical stop, onset.cpp checked the candidate using a private shadow plane. It inverted moves one at a time by subtracting the incoming direction, decrementing the cell colour modulo m and undoing the turn. Comparing with a ring of events one period ahead locates the final discrepancies in positions, headings and colours. It rechecked the full-onset propagation and exported WORD.csv, one complete primitive trace. Inversion recovers colours without claiming to recover first-visit flags.
3. A separately compiled and coded replay, second/check_highway.cpp, began again at time zero. It ran to the prefix starting one step before the path onset. Direct comparisons reproduced each mismatch and each proposed onset. An additive test verified future reads, including sites beyond the observed grid. See [HIGHWAYS.md](../HIGHWAYS.md) for the formula. WORD.check contains the word, period, comparison count, maximum checked copy index and verdict. It is possible to repeat this check from blank with the supplied period trace without the initial run's checkpoint.
4. On the unmodified checkpoint at the actual stop, area.cpp separately tested translation of the visit flags. If V is the set visited so far, S the next period's footprint including both ends and D the drift, the test is that z belongs to V if and only if z + D belongs to V ∪ S. Check this on the union of S + kD for k ≥ 0. Once a ray is outside a box enclosing V and S and moving away, both sides vanish. Hence every future period has the same first-visit increments by phase. WORD.area.csv lists the phase table beginning at the physical stop. WORD.proof records the word, stop clock, stop area, gain per period and number of ray comparisons.
5. For a future offset kp + j, add k times the gain and the gain for the first j moves. The box is the union of the old box, the envelopes of the first and last complete copies and the remaining partial copy. Each coordinate changes monotonically from copy to copy at a fixed phase. This makes the bounds exact. WORD.tail.csv includes every outstanding scheduled sample, and also the first crossing of two billion sites if it occurs before one trillion. Only registered sample times enter the fits.
6. A second arithmetic check uses the equivalence relation that two sites differ by an integer multiple of D. A key for a site v is its cross product with D together with its dot product modulo D·D. Each class contributes one new site per copy once past the initial prefix. It occurs at the earliest phase attaining the greatest dot product in that class. A lower phase is covered by a translated higher one in an earlier copy. verify_tail.py checks the required separation from the prefix and the necessary number of earlier copies. It rechecks every phase increment and computes extrema directly from the first and last eligible copy of each phase.

## Two analyses, different questions

The registered estimates in depth/estimates.csv are paired comparisons for physical finishers. A highway stop stays in depth/endpoints.csv. No slope is imputed. The prespecified analysis therefore describes walks still running at the horizon and can be affected by attrition.

As a **supplementary analysis decided after the exits**, sensitivity.csv also includes certified continuations. One group respects the area ceiling at the requested horizon. The final group includes every trajectory with an exact answer, even if its mathematical continuation would exceed the physical guard. comparison.csv gives the per-word slopes. last-decade.csv marks each value as physical or derived by certified translation. No interpolation or fit extrapolation is used.

A highway appearing inside the fitted decade changes the rate of discovering cells very sharply. A finite-window log slope greater than one can result even though a walk gains at most one cell per move. Its eventual growth is linear because the gain per period is constant. A pooled slope for these paths and continuing compact walks measures the mixture of regimes.

## Golly

The fixed coordinates and literal phase were retained, including the nonzero physical clocks. For each highway, construct a finite seed by taking the symbol required at the first encounter of each cell in a 64-period segment and blanking all other sites. The first encounter reveals exactly the initial colour on that footprint. Golly 5.0 RuleLoader and the bridge's pinned TurmiteCore were compared to the projected trace on every step through one period and again at two, eight and 64 periods. Each match includes the complete finite-seed colour field, absolute head, heading and clock. The two extra engines validate the motion on the finite restriction. They do not reproduce the full transient.

The square cross-check uses a separate 4,096-move restriction around the first deepest inward excursion of the reference block. There are 81 comparisons between moves 14,998,572,613 and 14,998,576,709. The seeds and canonical state hashes are in golly/. The binary was the pinned Golly 5.0 runner, SHA-256 c63c713f83ad3a605ac09d1ae826f448fb6460ae584f568c05b89438db3551b9. Golly visited history is not measured by these endpoint comparisons. The area calculations above do not use population or support as a substitute.

## Recheck the portable evidence

From the archive root, use a fresh working location for compiled binaries and derived outputs. The script below uses the blank verifier, which can take more than an hour on the longest case. The two Python checks are fast.

~~~sh
mkdir -p build work/recalculated
c++ -std=c++17 -O3 second/check_highway.cpp -o build/second
for row in late/*.row
do
    IFS=, read -r word period east north path pose full stop < "$row"
    build/second "$word" "$period" "$east" "$north" "$path" "$pose" "$full" < "late/$word.csv"
done
python3 late/verify_tail.py
python3 late/analysis.py work/recalculated
~~~

The exported archive contains the derived evidence. The large native checkpoints remain in live storage. Regenerating them requires the physical runs. Source programs retaining “work/live” or “work/late” paths document the producer layout. The optional Golly scripts require the frozen independent bridge and a fresh output directory.
