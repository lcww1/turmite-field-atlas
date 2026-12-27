# How the eastern route survived a return home

Liam Welsh (lcww1) · 27 December 2026 · RLLLLRRRRR · 47 to 50 trillion physical moves

## Physical result

At move 50,000,000,000,000 the walker was at (0, −4, N). It had last been home 60 moves earlier. The 132 by 152 rectangle still contained 20,064 visited cells. No physical landing on side 153 occurred. A 570-move interval **from side 153 to side 154** remains a conditional prediction.

Over the three trillion new moves there were 162 departures at the 352 monitored gate cells. Twenty went outward. No departure touched the perimeter or reverse path. The closest approach was layer 15, counting the perimeter as layer zero. All 301 full checkpoints, including the starting one, retained the same 570-step reverse arc. Starting a copy at (−56, 0, N) gave the 152-step approach and then the expected 570 reads and turns at all checkpoints. The tests share a trajectory.

## What let the ant reach (48, 7, E)

A connection is a route from home to the exact target pose when the current turns are held fixed. The real ant writes a new digit at every departure. It can disconnect a target before the route ever gets used.

* The 48-pose loop first joined through (42, 6, S) at 47,312,327,742,784. Three moves later (40, 5, W) cut it off. The detached loop now had 56 poses. A second opening at (42, 5, E) at 47,366,127,684,927 lasted ten moves and left 60 poses. Each leading site read 9 then 0 on successive home trips. Both durations were forecast before the corresponding blocks. The other originally named site (44, 2) read 9 then 0 facing **north**, after the eastern visit. Those reads do not confirm a south-facing entry.
* Across the extension, 38 connections opened. Thirty were on trips wholly inside radius 27. An outer-only ledger would miss all 30. Of the 38, 37 broke before the next home return. The one that survived began six departures into a 28-move inner trip. At 47,882,000,247,937, (3, 2, E) read 0 and joined a 740-pose loop. The remaining 22 departures shared just one cell with the 275-departure route to the target. Its read of 2 left a 3, preserving the turn.
* The next home trip reached the gate (46, 5, E) at offset 267 and the target at offset 275. The ant read 5 at **47,882,000,248,235**. One move later (48, 6, S) read 4 and detached the target. Its four-pose circuit was still detached at the last home before 50 trillion. The last guard calculation has no immediate candidate to join this circuit as the first switch in the current guard family. Recompute after the next change.

This inner connection was reconstructed retrospectively by the five-pose scan. Its four controlled replays preserve every pose and turn of the initial 28 moves. Starting digits 1 and 1 at (2, 1) and (2, −2) led to the natural 684-move next trip. Changing both to 3 left a 28-move next trip without the target. The mixed edits produced 776-move trips with target offsets 275 and 367. No edit is assumed naturally reachable.

## First change versus first loss

Freeze the home circuit just after an opening, with the target behind the physical head. The path from home up to the target and the remaining path back home must be disjoint and the latter must exclude the target. Under blank-start reachability, Natural50.noFirstDetour proves that until the first loss or the next home return the original route cannot be replaced by a different one. A reconnection after a cut is a different event. Natural50.oddAhead proves that a cell with both legal departures still ahead must have an odd digit.

The eight edited controls per opening preserve initial turns. A four-pose insertion in a control disproves the proposed requirement that the ant must have revisited a switched site before an insertion. The changed exit can already affect the frozen path. The minimal pair fails the odd-digit condition. These controls stress the algorithm and do not measure natural frequencies.

## Forecast audit

The Ryzen extended the physical walk from its exact 47 trillion state. A separate reduced walker generated the 300 blocks in advance. Each SHA-256 digest was recorded locally before that block was advanced. The receipts establish local execution order without external timestamping. The independent counter replay matched the physical ledger, pose and return counts at every endpoint and all 3,353,702 outer departures on 150,055 trips. The frame replay recovered the selected home boards. I restarted the two replay tasks early after their file reader selected unrelated CSVs. Both reprocessed from the initial block, and the board collector was rebuilt through block 300. All forecast files and the physical walk were retained.

In the upper band y ≥ 0 and max(|x|, y) ≥ 35 there were 2,565 openings in 1,244 home trips. Every predicted first-loss profile matched the writing replay across 30,896 target poses. All 332 complete two-move losses, their new sizes and their order were correct, with no false positives or misses. At the selected quarter-loop target the 2,565 natural arms comprised 2,379 cuts and 186 returns without an earlier change. All 20,520 edited arms matched the first-change forecasts, including 1,479 insertions. These arms are dependent.

There were 550 insertions without a prior revisit and 929 with one. Insertions occurred on controls derived from 893 distinct openings. A simpler check on the original board covered all 2,391 natural cases and 12,854 of 19,128 controls in blocks 21–300. Every call it made was exact. It abstained on the remaining controls. In blocks 61–300, all 2,065 natural openings passed the odd-digit rule. All 1,211 control insertions in those blocks had a doubled site with a 0 or 4. Both secondary checks were fixed during the run before the indicated blocks. They have no separate timed block receipts.

## How long the connection takes

Of the 332 two-move losses, 248 enlarged loops remained intact at closing home. We saw 229 reconnect and 225 receive a physical visit within the study. The others were still under observation when it stopped. We recorded twelve repeated growths.

Restricting to comparable follow-up, an early contact means a physical read in the first 10 billion moves after closing home. Exclude any reconnection before the left endpoint. Follow-up windows are half-open and measured from that same home, in billions of moves.

| Window | Early contact | No early contact |
|---|---:|---:|
| 10 to 100 | 91 / 111 | 28 / 72 |
| 10 to 250 | 100 / 108 | 41 / 66 |
| 10 to 500 | 89 / 94 | 44 / 60 |
| 100 to 500 | 12 / 17 | 19 / 35 |

The primary gap was 43.1 percentage points. Retaining only the first eligible opening per trip gave 88/108 versus 26/66. In the higher initial cost group it was 83/102 versus 27/70. Windows use different eligible subsets. These descriptive rates do not establish causation or predict a date for side 153.

## Reproduction

[Explore all 38 joins](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/home-return-50t/) · [Compare the paths](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/home-return-50t/report/examples/detour50.html) · [Replay the 28-move trip](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-home-return-50t-20261227/home-return-50T.zip) · [Early eastern openings](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-home-return-50t-20261227/eastern-doublets-50T.zip) · [Controls and Lean proofs](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-home-return-50t-20261227/natural-route-50T.zip)

[Full study archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-home-return-50t-20261227/ryzen-fifty-trillion.tar.gz) · [Restart](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-home-return-50t-20261227/50T-checkpoint.zip) · [File digests](release-sha256.txt)

This folder contains selected measurements, methods and examples. Extract the full study archive for the complete replay and digest checks.

Start with the small examples. Use Python 3.10+ in the parent directory of report.

```sh
python3 -I report/examples/return50/return50.py
python3 -I report/examples/east50/east50.py
python3 -I report/examples/natural50.py
sh report/verify.sh
```

The full check uses saved ledgers, forecast files and recovered frames. The complete independent three-trillion-step native replays were run on the Ryzen. The portable check does not repeat that expense. For Lean 4.34.1 run these commands in a fresh empty build directory directly alongside report.

```sh
cp ../report/lean/*.lean .
sh ../report/examples/checkLean.sh
```

Start from input/protocol.md for the study design. See data/connections50.csv for each join, data/actions50.csv for every trial, data/duration50.csv for the complete loss profiles, data/exposure50.csv for the windows and resume/state.sha256 for restarting. The code retains earlier filenames for reused methods. The current entry points are listed in verify.sh. Earlier examples and reference material are retained where needed to read the saved records.

This work extends [the 47 trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/connection-duration-47t/). Thanks to Tim McNamara for [the census of slow growers](https://github.com/timClicks/turmite-autoresearch).

[Public atlas](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/home-return-50t/) · [Reuse and attribution](../../../REUSE.md)
