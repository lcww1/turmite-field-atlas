# Two writes between long waits and fast crossings

**A working note for discussion with Tim McNamara**

Liam Welsh (lcww1) · 13 December 2026 · Draft for joint review

After waiting **113,830,284,584 moves** to reach side 127, one ant needed just **490 moves** to reach side 128. The striking part is how little changed along its future route during that wait. Of 489 cells it would read, the ant wrote to just two, once each. The rest were ready.

Tim McNamara [highlighted the jump and plateau of `RLLLLRRRR`](https://github.com/timClicks/turmite-autoresearch/blob/9f933d66bcbdf405a81095a7c95a655773cf95b4/experiments/active/2026-11-survivor-slow-growers/README.md#L273-L300) in his slow-growth census. This study asks what happens between his measurements. **25 of his other 142 rules** used the same two-write pattern at least once with varying first-leg lengths. **20** showed it on consecutive crossings. The precise length formula of the original ant was much rarer.

[Try two small cases](code/small.py) · [Inspect all 143 rules](data/rules.csv) · [Read the Lean proof](lean/PairedGrowth.lean) · [Reproduce the measurements](METHODS.md)

**Follow-up · 14 December 2026.** The [115-phase study](../short-sweep/eight-trillion/#census) tested whether the inset persists across later crossings. Only two of 51 primary forecasts succeeded. The study separates long waits from changes in the crossing itself.

## What happens between two measurements?

Let `T(s)` be the first completed move on which the longer side of the rectangle enclosing all visited cells reaches `s`. Count both endpoints of each axis, including the current head. Start at the origin on a blank grid facing north. Tables name rules as Tim writes them. In the atlas we swap every L and R, reflecting east and west, so his `RLLLLRRRR` is our `LRRRRLLLL`. Coordinates below use the atlas convention unless stated otherwise.

At `T(126)` the ant was at `(−63,−63)`. Most of the next route had already been laid down. It made two changes on that route before `T(127)`.

| Departure clock | Cell | Colour change | Role |
|---:|---|---|---|
| 25,401,577,862 | (−63,−63) | 0 → 1 | First departure at side 126 |
| 139,231,862,444 | (54,62) | 1 → 2 | Two moves before side 127 |

At **139,231,862,446** the ant reached `(55,63)` facing north. It zigzagged across the top and down the left edge, landing at `(−64,−64)` facing south at **139,231,862,936**. The [recorded prediction](control/hypothesis.txt) specified both poses, the 490 moves, the ordered turns, the colours and the two writes. All matched.

![Nine long waits from side 124 onwards and crossings growing from 482 to 546 moves.](control/waits-and-crossings.png)

All [nine pairs from 125→126 through 141→142](control/paired-crossings.csv) matched. The first was already known, 127→128 was the primary prediction and 129→130 was a separate follow-up. At one trillion moves, side 142 had lasted 194,550,695,562 moves. The next arrival remains open. A [close look at an earlier approach](control/entry-and-crossing.png) shows how a single changed turn can delay a crossing.

## What the proof establishes

Write the odd side as `s = 2n+1`. In coordinates with the entry heading north, the ant starts at `(n−2d,n)`. The integer `d` controls how far along the top edge the crossing starts. With the four strips of colours specified in [Ready](lean/PairedGrowth.lean), the ant takes `n−d` four-move blocks across, turns a corner in four moves, makes `n−1` four-move blocks down and takes two final steps.

**Crossing time = 4(n−d) + 4 + 4(n−1) + 2 = 4s − 4d − 2.** The original case has `d = 4` and hence `4s − 18`. Increasing the odd side by two adds eight moves while the inset stays fixed.

The [Lean formalisation](lean/README.md) covers **every atlas word beginning `LRR`**, with `n ≥ 10` and `1 ≤ d < n`. Only colours 0, 1 and 2 are needed along the crossing. Given the stated bounds on prior visits, the last move is the first increase in side. With a blank exterior, the crossing also prepares the next pair of edges. If the head returns to the prescribed pose and the waiting walk increments just the two specified cells on the next route, the next crossing follows. It can write freely elsewhere.

The conditional result leaves the difficult part open. **Will the ant return in that state, and when?** The proof supplies neither a return guarantee nor an asymptotic growth law. The exact times of the two writes are additional observations. The proof needs only their effect on the required cells.

## How common is it?

The CPU ran all 143 rules from blank to ten billion moves each. All **572** side measurements at ten million, one hundred million, one billion and ten billion agreed with [Tim’s table](https://github.com/timClicks/turmite-autoresearch/blob/9f933d66bcbdf405a81095a7c95a655773cf95b4/experiments/active/2026-11-survivor-slow-growers/results/growth_fit.csv). The GPU independently replayed the first 1,048,576 moves of every rule and checked the recorded crossing windows. The [methods](METHODS.md) distinguish the full simulations from these checks.

The discovery rule is a positive control. It matched all 52 predicted turn sequences, 50 colour sequences and 49 two-write tests through ten billion moves. The following counts **exclude** that rule.

| Test on the other 142 rules | Occurrences | Rules |
|---|---:|---:|
| Original timing alone, `4s − 18` | 102 | 21 |
| Original timing and ordered turns | 2 | 2 |
| Original turns, colours and two writes | 1 | 1 |
| Either leg length allowed, same ordered shape | 619 | 39 |
| Same shape and corresponding colour sequence | 286 | 26 |
| Same shape, colours and two writes | 277 | 25 |
| Links between consecutive such crossings at the same inset and shifted pose | 211 | 20 |

There were 6,964 odd arrivals at side 21 or above. Of these, 6,933 reached the next side within the run. The other 31 had already outlasted the short prediction. In the broader search, every matching second leg happened to have exactly `n−1` blocks. All 277 two-write cases also matched the corresponding colour sequence and the geometric entry tests. Three lacked the usual shift from the previous odd pose. The last row counts only links whose two endpoints both passed and retained the same inset.

### A 5,000-move cross-check

Two rules first reach side 22 exactly 66 moves after side 21, with identical turns. Both crossings read 65 distinct cells. The histories are different.

| Tim’s word | T(21) | T(22) | First eight reads | Writes on those cells during the wait |
|---|---:|---:|---|---:|
| `RLLRRLL` | 4,175 | 4,241 | `00210011` | 2 |
| `RLLRRLLRR` | 4,881 | 4,947 | `00220022` | 30 |

Run `python3 code/small.py`. It uses Tim’s literal words and needs no data files. The two paths separate a match in turns from a match in the underlying colours and earlier writes.

## A longer test of five candidates

After the uniform screen we chose the five longest streaks and the two isolated original-path matches for [a selected follow-up](followup.txt). We carried forward the last observed inset in each streak. Tim’s final side at 100 billion moves was already public. The new test concerned the intermediate clocks, turns, colours and writes.

![The five selected rules, with their earlier matches in green and 48 later matches in blue.](streaks.png)

| Tim’s word | Inset d | Predicted moves | Longest streak by 10 billion | New matches / completed pairs to 100 billion |
|---|---:|---|---:|---:|
| `RLLLLRRRRR` | 10 | 4s − 42 | 42 | 16/16 |
| `RLLRRLLRRR` | 7 | 4s − 30 | 30 | 8/8 |
| `RLLRRLLLLR` | 15 | 4s − 62 | 25 | 12/12 |
| `RLLRRR` | 9 | 4s − 38 | 20 | 6/6 |
| `RLLRRRRLLR` | 5 | 4s − 22 | 18 | 6/6 |

The five streaks continued through **48 of 48** new pairs. The two short cases above produced **zero** further matches in 57 and 7 completed pairs respectively. One further odd entry remained open. Counts use only odd arrivals after ten billion. These are selected trajectories with dependent observations. They cannot estimate a success probability for the entire census.

## A proposed joint check

The best candidate for independent replay is **`RLLLLRRRRR`**, one R longer than the original. Its inset changed early, then held at 10 for **58 consecutive pairs**, from 33→34 through 147→148. For Tim’s R-first walk, with east and north positive, the final check is a northward landing at `(−53,73)` on move **55,329,651,274**, followed by a southward landing at `(74,−74)` on move **55,329,651,820**. The gap is **546**. Of 545 departure cells, only two should receive a write during the preceding wait, on moves 55,329,650,418 and 55,329,651,272.

An independent run could log the first arrivals and the two departures, then compare with the [recorded windows](data/later-windows.csv). A useful joint next experiment would fix the five insets before extending any runs, then log the first failed condition separately for the return pose, the boundary colours and the waiting writes. A failure could explain why one regime gives way to another.

### Independent replay · 14 December 2026

A separate Ryzen run reproduced the joint check above from blank. By one trillion moves, `RLLLLRRRRR` had completed two more crossings in 554 and 562 moves. Both retained inset 10 and exactly two waiting writes, bringing the streak to **60**. Side 152 was still open. [Read the ten-letter follow-up](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/trillion-r10/) · [Inspect all 75 completed waits](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/trillion-r10/waits.html)

**Contributions.** Tim McNamara (timClicks) published the [census and slow-growth classification](https://github.com/timClicks/turmite-autoresearch/tree/9f933d66bcbdf405a81095a7c95a655773cf95b4/experiments/active/2026-11-survivor-slow-growers) and drew attention to the original rule. Liam Welsh (lcww1) prepared this draft, the crossing analysis, Lean results and comparative runs. The proposed collaboration is open for Tim’s review.

[Methods and reproducibility](METHODS.md) · [Raw observations](data/observations.zip) · [One-trillion-move control archive](control/rllllrrrr-trillion-evidence.zip) · [Formal proof](lean/PairedGrowth.lean)
