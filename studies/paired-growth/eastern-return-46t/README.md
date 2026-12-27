# How a detached loop came home

Liam Welsh (lcww1) · RLLLLRRRRR · 45–46 trillion physical moves · 27 December 2026

**The ant finally reached (48,7) heading east at 45,223,093,019,287.** The eastern loop had connected to the home circuit 34 times and slipped away each time. Those failures changed the loop. Its closest point moved from 44 cells away to the origin, where a four-move trip finally made the connection last.

[Step through the 23 trips](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/eastern-return-46t/eastern.html) · [Small replays](report/examples/README46.md) · [Methods](report/notes/waiting.md) · [Previous results](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/loop-access-45t/)

## The route that finally lasted

A pose is a cell and an incoming heading. Freeze the colours and follow the turns from home at (0,0,N). A pose on this circuit is connected. The ant also writes as it walks, so the connection can close long before the ant arrives.

The previous study identified (46,6,S) as a possible first opening if the surrounding turns held. A competing write at (44,1,E) changed that condition. Both later reads of 9 and 0 at (46,6) were **northbound**. The actual opening came from a different site.

| Departure clock | What changed |
|---:|---|
| 45,218,309,932,807 | A read of 4 at (44,1,E) changed a protected turn. |
| 45,218,309,932,811 | A read of 0 at (44,3,E) joined the 32 eastern poses. The connection lasted 34 moves. |
| 45,223,093,019,128 | After the twentieth affected trip the detached loop had 380 poses, including (0,0,S). |
| 45,223,093,019,140 | A read of 0 at (0,0,N) joined the loop. A cut three departures later left the target connected. |
| 45,223,093,019,287 | The ant read 1 at (48,7,E), 147 moves after the successful opening. |
| 45,223,093,019,655 | The ant read 3 at the same pose on the following trip. |
| 45,739,063,116,150 | A later connection lasted 14 moves. The ant did not reach the pose again. |

The 20 failed trips retained all 32 original poses at every return. The minimum radius fell 17 times and stayed level three times. The loop could shrink, once losing 40 poses. The wait from a failed return to the next opening went from 4,335,790,653 moves after the first trip to 12 after the twentieth. Those intervals varied along the way.

**We can account for the last 159 moves from the twentieth closing board alone.** Three four-move laps advance the home square from 7, 5, 5, 7 to 0, 8, 8, 0. On lap four the first write joins the four home poses and the 380 eastern poses. The last write splits off 36. Number the eastern poses from zero at (0,0,S). The retained segment runs from 1 through 347, with the target at 143. The next route starts at (0,0,N) and traverses that segment. Four laps plus 143 moves give the arrival clock. This is a reconstruction. A separate forecast from 45 trillion recorded both eastbound reads while the latest physical checkpoint was still 45.11 trillion.

[All five targets](report/data/passage46.csv) · [First 20 waits](report/data/retreat46.csv) · [Arrival calculation](report/examples/home46.py) · [Timing samples](report/data/connectionTiming46.csv)

## A two-cell experiment

Why did the first connection open at all? The preceding trip visited (45,1) and (45,−2), both showing 1. We tested 103 earlier edits as local controls. All share a change from 1 to 9 at those two sites. All first turned differently at 45,218,309,932,358, and every edited walk missed the opening in a common 912-move window. Restoring **just the pair** recovered the entire 912-move path and both membership changes in all 103. These controls share the same pair, so this is one mechanism.

Changing either site alone also spoils the opening. In all three edited trials an extra westbound visit uses the 4 at (44,1). That leaves 5 for the next eastbound visitor, who turns right. Resetting this one site to 4 at the next home restores the left turn and the direct opening 231 moves into that trip.

| Starting pair | Moves to first home | Opening after resetting (44,1) | Duration |
|---|---:|---:|---:|
| 1, 1 (natural) | 436 | 45,218,309,932,811 | 34 |
| 1, 9 | 448 | 45,218,309,932,823 | 58 |
| 9, 1 | 448 | 45,218,309,932,823 | 74 |
| 9, 9 | 436 | 45,218,309,932,811 | 70 |

Even when the opening clock is identical, the duration can more than double. Resetting this site is sufficient here. On the unedited home board, changing only the 4 to 5 delays the join by 12 moves. The asymmetric tests use direct physical replay and can break reflection symmetry.

[Control offsets](report/examples/pair46.csv) · [First changed turns](report/data/different46.csv) · [Reproduce the intervention](report/examples/pair46.py)

## Predicting the loss of a loop

The separate growth test covers every qualifying opening in the upper region. Of 1,626 switches, 845 inserted a detached circuit. The call was positive if one more departure preserved all inserted poses and the second lost them all. Before each of 100 physical blocks, the Ryzen recorded a matching digest for the entire forecast file, including the negative calls.

| Prediction | Observed | Correct |
|---|---:|---:|
| Two-move loss | 102 | 102 |
| Other opening | 743 | 743 |
| New length and cyclic order after a two-move loss | 102 | 102 |
| Gain of exactly four poses | 56 | 56 |

There were no false alarms or misses. The formula gives the cyclic order from the pre-opening board. The protocol fixes the rule, and the forecast files register the numerical calls. We checked order by reconstruction. Thirteen losses incorporated a third circuit. The largest gain was 128 poses, from 4 to 132, at 45,328,757,563,780.

The physical ledger contains 1,119,204 outer departures on 50,116 trips. At closing home, 29 of the enlarged circuits had already changed. The other 73, across 70 trips, passed both order checks. Restoring just the opening and cutting cells lets us compare the cost of reaching the same original poses before and after growth. The minimum number of alternative turns fell ten times and stayed equal 63 times. The visit price fell 12 times, stayed equal 14 times and rose 47 times.

[Registration](report/data/receipts46.csv) · [Every call](report/data/calls46.csv) · [Scores](report/data/test46.csv) · [Survival](report/data/span46.csv) · [Pair selection](report/data/eligibility46.csv) · [Costs](report/data/costs46.csv)

## What fixes a waiting time?

Each digit fixes how many more visits it needs to change turn. Until the first such write on a detached loop, its prescribed turns stay unchanged. [Contact46.lean](report/lean/Contact46.lean) proves that we can suppress writes at the marked sites and recover the same departure sequence up to that first switch, provided their visit counts stay within the stated bounds. The switching move itself also agrees. This lets us calculate what earlier preparation would have done on the same approach.

For a 24-pose loop detached at 45,053,984,503,368, the ant made just four visits to loop sites up to and including the next switch. The decisive site (36,9,W) was read twice, first 9 and then 0. Direct C++ walks from the same home reproduced the following waits.

| Initial digits at the loop | Moves to the first switching read |
|---|---:|
| Natural field | 11,643,582,407 |
| Each unready digit one visit closer | 10,218,387,703 |
| Every digit ready | 8,311,230,953 |

Making every site ready leaves more than eight billion moves of the wait. The ant still has to get there. This distinguishes access from the additional visits needed after first contact.

[Four visits](report/examples/contact46.csv) · [Replay](report/examples/contact46.py) · [All edited waits](report/data/edits46.csv) · [Visit sequences](report/data/touches46.csv)

## Which part of the wait matters?

Of 73 tracked loops, 69 had a later touch, 66 reconnected and 64 saw a departure from an original pose by 46 trillion. Seven connection times remain unknown. Two connections led to another qualifying enlargement. Among the 66 observed connections, waits ranged from 38,031,344 to 414,553,245,611 moves. The median was about 18.91 billion. In 27 cases the first touch took over half the wait. In 32 cases the winning site spent over half the wait already prepared for its final visit.

The longest wait illustrates the distinction. The ant reached (40,7,E) **after only 207 moves** and read 5. The same site had to be visited five more times, reading 6, 7, 8, 9 and finally 0. After it read 9, it still took over 30 billion moves to return. On the successful trip the site was 175 moves from home by a different route.

An early analysis check assumed that a free route at closure implied the same approach on the winning trip. [Four examples](report/data/reroutes46.csv) refute that implication. The initial and final offsets were 207 → 175, 101 → 221, 148 → 200 and 179 → 135. We now compare full prefixes and test initial reachability separately. Both machines reproduced the same seven waiting-time tables.

Advancing each unready loop digit by one brought 48 of 66 switches forward, changed the first switching site in 12, and produced one additional switch before the cutoff. If all sites were ready, just nine of 66 waits would be unchanged.

[Follow-up](report/data/followups46.csv) · [Intervals and offsets](report/data/waiting46.csv) · [Changed turns](report/data/changedRoute46.csv) · [Cross-machine checksums](report/notes/waiting.sha256)

## Which site, and when?

The price of a route adds up the visits required to switch each alternative turn on a frozen board. A site can be ready but hard to approach. Among the 66 observed connections, the price including the approach identified the winner more often than its local quota alone.

| Choice at closing home | Winner among minima | Unique minimum offered | Unique and correct |
|---|---:|---:|---:|
| Visit price including approach | 51 | 31 | 23 |
| Local quota only | 35 | 26 | 8 |

We also repriced 455 intermediate boards from 62 loops, restoring just the loop digits. Changes outside the loop raised the minimum price on 301 boards, lowered it on 140 and left it unchanged on 14. Local preparation lowered the price on 103 of the same boards. At the start of a successful trip the price is already one. That last observation cannot serve as an advance prediction.

Of 67 loops with 100 billion moves of follow-up, 54 reconnected within that window. Set aside the 20 already connected before ten billion moves. Of the remaining 47, the early contact test separated two groups.

| First ten billion moves | Connected by 100 billion | Rate |
|---|---:|---:|
| Touched but still detached | 21 of 24 | 87.5% |
| Untouched | 13 of 23 | 56.5% |

Initial prices of 1–5 and 6 or more gave 3 of 4 and 31 of 43 in this same group. The small low-price group limits that comparison. Early touch is worth testing again on fresh cases. The data are from a single trajectory with shared trips and overlapping follow-up.

[Candidate sites](report/data/offers46.csv) · [Repricing](report/data/repriced46.csv) · [Equal follow-up](report/data/horizons46.csv)

## Does the eastern pattern transfer?

The 20 eastern waits suggested that a nearer loop might reconnect sooner. In all five earlier trillion-move intervals, minimum radius beat price when the two disagreed. We fixed a forward test before the walk or any forecast reached 45.60 trillion. It covered 23 new closing boards through 45.90 trillion with 100 billion moves of exposure each.

Of 253 possible pairs, 129 overlapped and 15 had no observed return in either window. On the 109 comparable pairs, smaller radius was correct 58 times, wrong 33 times and tied 18 times. Lower visit price scored 68, 32 and 9. In the direct comparison 26 pairs tied on at least one predictor. Both were right on 44 and both wrong on 16. **On disagreements, radius won 10 and visit price won 13.** The earlier advantage did not carry over. The 23 disagreements reuse observations. They give little basis for choosing a general winner.

[Forward plan](report/notes/radius-plan.md) · [Registration record](report/notes/radius-start.txt) · [New cases](report/data/forwardRadius46.csv) · [All six comparisons](report/data/radiusTest46.csv)

## What happened to side 153?

At 46 trillion moves the ant was at (4,−2,S), 28 moves past its last home. It completed 73,252,386,455 trips in this interval. The longest side is **still 152**. There were 40 departures from 18 of the 352 gate cells on five trips, including 12 outward departures. There were none on the perimeter or on the reverse path.

On copies of all 101 saved fields, imposing the approach at (−56,0,N) led to (−56,76,N) after 152 moves and to (77,−77,S) 570 moves later. The read and turn sequences matched. **The natural 153-to-154 interval has yet to be observed.**

[Conditional test](report/data/conditional.csv) · [Trace](report/data/conditional-trace.csv) · [Restart state](report/resume/forty-six-trillion.head)

## What to watch next

At the last complete home, the eastern target sat on a detached 48-pose loop. Five entry sites can lead the current guard calculation. The lowest bound belongs to (44,2,S), with reads 7, 8, 9 and 0 and a lower bound of 36 complete trips from that board. A competing switch can invalidate that calculation, just as it did earlier. Track the [five candidates](report/data/eastNext46.csv) and recompute whenever a protected circuit changes. A separate next test should repeat the ten-billion contact comparison before using it as a forecast.

The [three primary poses](report/data/timing46.csv), [five other poses](report/data/connectionTiming46.csv) and [884 watched cells](report/data/readtiming46.csv) gave 123, 125 and 355 records respectively, including 100 checkpoint records per stream. In every case, a subsequent progress sample still showed the physical run behind the forecast clock. These streams use a weaker timing test than the block registrations. The 884-cell stream matched 1,300 departures. Of 25 trips with an event at the five additional poses, 17 made no outer departure. This explains why the full-radius check matters.

## Downloads

[Four short replays and the Lean proof](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-eastern-return-46t-20261227/eastern-return-46T.zip) · [All examples](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-eastern-return-46t-20261227/history-examples.zip) · [Full archive](https://github.com/lcww1/turmite-field-atlas/releases/download/r10-eastern-return-46t-20261227/ryzen-forty-six-trillion.tar.gz) · [SHA-256 checksums](release-sha256.txt)

Use the full archive for the complete ledger, checkpoint and verification inputs. The study directory contains selected research files.

## Verification of the full archive

The physical walk ran on the Ryzen. The first ten million moves produced the same [21 file digests](report/notes/pilot.sha256) with GCC and Clang there and the independent build on the M5. The physical counters, recorded departures and reduced forecasts were checked separately. The first attempt to check the five target poses used only outer departures. It failed when the eastern circuit reached inward. A separate scan using physical visit counts at all radii recovered the inner trips. The [methods](report/notes/waiting.md) document this change. The registered forecasts and eligibility rules were preserved.

From the directory containing report, use Python 3.10 or later, a C++20 compiler and shasum. The optional proof suite uses Lean 4.35.0. The default check verifies the archived results, including both new experiments. The additional modes can involve billions or trillions of physical moves.

```sh
sh report/verify.sh
python3 report/code/stats46.py
sh report/verify.sh --lean
sh report/verify.sh --contact
sh report/verify.sh --five
```

[Verification options](report/verify.sh) · [Source protocol](report/input/protocol.md) · [Complete manifest](SHA256SUMS)

Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch) that motivated this work.

[Public study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/eastern-return-46t/) · [Attribution and reuse](../../../REUSE.md)
