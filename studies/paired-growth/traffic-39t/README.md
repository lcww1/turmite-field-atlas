# Three counts rule out 103 alternative histories

Liam Welsh (lcww1) · 26 December 2026 · RLLLLRRRRR · 39 trillion moves

**Three measurements of directional traffic outside the edited cells exclude every remaining eight-cell alternative from the 38-trillion study.** The last fails after move 1,232,797,594,214. This uses the recorded earlier walk. It does not establish a general uniqueness theorem for arbitrary count fields.

## What changed

- [Prefix traffic](report/notes/traffic.md) uses three cumulative inequalities. A second west-to-south turn at (−37,0), 1,104 moves after the first, exceeds the last alternative’s budget. The two earlier witnesses are a north-to-east turn at (−42,−2) and a west-to-south turn at (47,−12).
- [Ordered turn comparisons](report/notes/optimisation.md) give a different minimum for each starting window and required redundancy. Two disjoint sets of 36 recent questions tolerate one erasure. One earlier gate read alone suffices when it is in range.
- [Reverse the edited trajectory](report/notes/undo.md) without requiring an earlier measured turn at a gate. The ten-billion-move tests expose 6 contradictions. They agree with the corresponding boundary replays. The latter find 91 contradictions in all. Twelve lose alignment at both cuts. The exclusions overlap.
- [Three-pose transfers](report/notes/transfer.md) recur 2,030,790,521 times in the tested local family, including 16,712 transfers of length 388. Of these, 3,186 have the same four readings 8,0,0,8 as the earlier case.

## Seven connections without a return visit

On trip 62,021,552,085 both (43,1) and (43,−2) read 9 and advanced to 0. The turn remained right, but another read would switch it. The two headings ended the trip in separate four-cycles. [Three later trips](report/data/trips39.csv) enlarged the circuits to 8, then 20, then 32 poses. They joined the frozen home circuit [seven times](report/data/spans39.csv) for 2, 2, 8, 4, 1, 3 and 9 states. None of those joins survived the return home. The full outer log excludes intervening switches on the two circuits. Neither cell was read again.

At the last home, including those two 32-pose circuits raises the registered set to nine loops and [204 possible approaches](report/data/next-bounds.csv). The lowest two strengthened bounds concern (37,1,S) and (38,2,S). Each starts at 9 and would need two departures, reading 9 then 0. Earliest permitted switch rank 28 is a lower bound from that home, not a forecast of the waiting time.

## Physical walk

The Ryzen started at 38 trillion at (2,0,S). Complete trips are counted from the preceding home at 37,999,999,999,992. The first eight moves of that trip were already complete. At 39,000,000,000,000 moves the pose is (4, 4, 0), headings numbered north, east, south, west from zero. The last home is 38,999,999,999,944. There were 73,252,322,702 complete trips between the two home cuts.

Side 152 remained unchanged. The perimeter and reverse route recorded no departures. One trip met four of the 352 gate headings, at (46,9), (46,8), (46,−9) and (46,−10). All four turned right on digits 6, 8, 8 and 6. None exited outward. The conditional 570-move route passed all 101 snapshot checks on copies. A natural arrival at side 153 and the interval from there to side 154 remain unobserved.

The seven registered loops comprise one 804-pose circuit and six four-cycles. Of 198 registered approaches, 2 were seen by the first switch or cutoff. These were two reads at (43,0,E) and three at (43,1,S). There were 0 first switches. The two old disputed gate cells recorded 0 departures. The three tracked headings recorded 0 physical visits.

The primary forecast recorded 96/100 entries while the later sampled physical logs were still behind. The 298-site forecast recorded 128/128 on the same criterion. All 100 primary endpoint forecasts matched. Four were not ahead by the later-sample criterion. These are sampling-order checks. At the physical endpoint 204 watched departures were reconciled against the raw register, outer stream and 101 fields. Applied afresh at 38 trillion, 43 of the 103 offsets would have changed a turn, leaving 60 indistinguishable on this new interval alone. This last test concerns diagnostic perturbations at 38 trillion, not continuations of the old histories.

## Downloads

[Small examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-traffic-39t-20261226/history-examples.zip) · [Full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-traffic-39t-20261226/ryzen-thirty-nine-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

The repository includes the short replays, Lean proofs, code and selected evidence. The full archive also supplies the physical ledgers, restart files and complete verification inputs.

## Checking the full archive

Open [the illustrated report](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/traffic-39t/) or [the small examples](report/examples/index.html). Use Python 3.10 or later for the portable examples. The full checks were run with Python 3.13 and a C++20 compiler. From the directory containing report, run `sh report/verify.sh`. It checks the manifests, examples, endpoint, score tables and boundary replays. It writes scratch under work. Use fresh scratch for an independent run.

| Option | Additional work |
|---|---|
| `--deep` | Replay up to ten billion inverse moves per edit and the full prefix crossing block. |
| `--inner` | Regenerate all 127 lower-radius reference blocks from their home fields. |
| `--exchange` | Repeat the complete trip census and verify the per-block digests. |
| `--forecast` | Regenerate both forecast streams without supplying later fields. |
| `--ledger` | Regenerate the independent selection of physical trips. |
| `--waits --vector --search` | Repeat the waiting-time, vector and translated-control tests. |
| `--lean` | Build all 104 Lean modules and run leanchecker with Lean 4.35.0. |

[The protocol](report/input/protocol.md) predates the physical extension. [The kernel log](report/data/proof.log) covers the historical and new conditional results. Lean does not certify the raw simulations, the empirical table inputs or the wall-clock ordering.

[The 38-trillion release](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-gate-38t-20261226) contains the discovery set and the original switch example. Credit to Tim McNamara for the slow-grower census and the motivating [turmite-autoresearch](https://github.com/timClicks/turmite-autoresearch) work. The follow-up calculations and interpretation are Liam Welsh’s.

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/traffic-39t/) · [Attribution and reuse](../../../REUSE.md)
