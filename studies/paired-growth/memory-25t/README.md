# How far can a failed opening push the route back?

**Liam Welsh (lcww1) · 24 December 2026 · RLLLLRRRRR at 25 trillion moves**

[Illustrated results](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/memory-25t/) · [Interactive replays](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/memory-25t/report/inspect.html) · [Method](report/notes/method.md) · [Release and full report](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-memory-25t-20261224)

A circuit is the route the walker would take if all turns were frozen. We measured the closest point on the circuit through the marker (48, 10, N), just before a trip from home and on return. On 47 trips a route opened to the marker and was cut again without reaching it. After 34 of these failures the circuit came closer and after 13 it stayed equally close. At the second target (44, 0, S), one of 203 failures took the circuit farther away.

[Two sufficient tests](report/lean/Radius25.lean) explain all 47 marker cases. In 37 the last cut itself gives a point close enough. In the other ten, the initial turns leading to the old nearest point survived. The tests also cover 196 of the 203 cases at the second target. See [every case](report/data/radius-tests.csv) and [coverage](report/data/block-tests.csv). There were no new openings in the last trillion. The totals include the earlier blank-start history.

### A controlled retreat

Take the measured home board at 15,585,995,662,900 moves. Two balanced edits together move the closest point from radius 41 to 46 after the trip, while preserving all 588 poses and turns. Each edit alone leaves the radius at 41. Only the reads at offsets 269 and 318 change. [Four replays](report/data/outward.csv) · [Opening and cut clocks](report/data/outward-events.csv)

This refutes an explanation based on the travelled path alone. The [count bounds](report/data/outward-exclusion.csv) exclude this edited board on the blank walk through 25 trillion. Whether the marker can retreat on that walk remains open.

### The shifted landing

At height three, [trips 27 and 28](report/data/natural-shift.csv) enter at +1 and land at −4 after 18 moves. Trip 33 turns differently at offset 2 and reaches a different position at offset 3. The first four reads at (0, 4) have already used every consecutive left digit, so [the fifth turn must be right](report/lean/Recovery25.lean). Changing only that turn still lands at +2. [Twenty minimal two-cell repairs](report/data/two-changes.csv) restore the landing at −4 on copies of this strip.

### After twelve long trips

Count all departures from (0, 0) and (1, 0) during twelve consecutive trips longer than four moves. Call that total m. With h and e the two final digits, [the forced delay](report/lean/Recovery25.lean) is d = 11 − max(h, e) right-turn squares. [Traffic.price](report/lean/Traffic25.lean) proves m ≥ 18 and m + d ≥ 24. At m = 18 the next six trips are squares, so trip 19 is the first possible new crossing. Of [934 runs in the last trillion](report/data/twelve.csv), 505 had m = 18. All [three measured strip templates](report/data/height-four.csv) attain trip 19. The [finite search](report/data/finite.csv) excludes earlier contacts in the tested neighbourhoods. A general minimum for arbitrary completions of these strips remains open.

The physical walk ended at home on side 152. [101 controlled trials](report/data/conditional.csv) matched the 570-move prediction. Its natural test awaits the first arrival on side 153.

### Verification

From this directory, run the examples with Python 3.11 or newer and the standard library. For the last command use Lean 4.35.0. The kernel [log](report/data/proof.log) records all 42 modules.

```sh
python3 -B report/witness/outward.py
python3 -B report/witness/causes.py
sh report/lean/check.sh
```

The [small ZIP](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-memory-25t-20261224/two-tests.zip) contains both examples and a standalone viewer. The [full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-memory-25t-20261224/ryzen-twenty-five-trillion.tar.gz) contains the complete report, source dependencies, ledgers for the last trillion, restart and verification instructions. Check [SHA-256](SHA256SUMS) before extraction. For the short verification run `sh report/verify.sh` in a fresh extraction of the full archive. The code excerpts under report/code here accompany the methods. Use the archive for the full pipeline.

Thanks to [Tim McNamara](https://github.com/timClicks/turmite-autoresearch) for the slow-grower census that identified this rule. The follow-up experiments and proofs are Liam Welsh’s. See the [earlier reconnection study](../reconnection-24t/).
