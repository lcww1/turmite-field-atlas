# Why both passages took 301 moves

Liam Welsh (lcww1) · RLLLLRRRRR · Two visits from the [32–33 trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/opening-33t/)

## A prediction from the first passage

Start at (44, 0, S) just before move 32,738,252,713,912. Stop on the first arrival at (−45, 46, W), before reading it. Keep those writes, place the head back at the centre and walk to the west again. The second route on this copy matches **all 301 departures of the second physical passage**, including the position, heading and exact digit read. This is a retrospective test. The reset is an intervention.

Why is it valid here? The intervening 851 moves change the digits at 777 sites. None of those differences affects the 297 distinct sites read by the second passage. At the stop pose there *is* a difference. The reset copy would read 4, while the real second arrival reads 5. The paths separate on the next move. A third reset on the copy gives 317 moves.

## Three unit squares move to earlier places

The routes differ at 200 of their 302 poses. Only twelve outgoing directions differ. Remove the first four moves of each indicated five-move segment. Both reduce to **exactly the same ordered 289 directions**. Each segment exits at the same position and heading as a single direct turn. The board retains the extra writes.

| Pair | Earlier site | First reads here | Later site | First reads here | Square on second route |
|---|---|---|---|---|---|
| 1 | (48, 1) | 4 at 7 | (49, 5) | 3, 4 at 14, 18 | At 7 instead of 14 |
| 2 | (49, 49) | 4 at 106 | (−31, 49) | 3, 4 at 266, 270 | At 106 instead of 266 |
| 3 | (−33, 48) | 4 at 273 | (−43, 47) | 3, 4 at 294, 298 | At 273 instead of 294 |

Offsets count departures from the centre starting with 0. At each earlier site one read of 4 leaves 5. At each later site two reads of 3 then 4 leave 5. All six now turn right. On the first passage the later sites execute LRRRL, which exits like R. On the second passage the earlier sites execute RLLLR, which exits like L. The four moves lost early are recovered within each pair. In the longest interval the second walker is four moves behind along the common path, which accounts for the long apparent displacement.

At equal elapsed time the outgoing directions are exchanged at offsets (7,17), (106,266), (267,269), (273,275), (276,294), (295,297). These are a second description of the traces. The tests about inserting squares use the six **sites** above.

## Necessity and controls

For a prescribed path, intersect at each site the allowed starting digits after accounting for all earlier visits there, modulo ten. This test is necessary and sufficient. Applying it to the other route on each board finds exactly six sites in conflict. Giving just those six sites their counterpart digits suffices. Fewer changes cannot produce the full other direction sequence.

With all other digits fixed on either physical board, allow 1–4 for a direct left turn or 5–9 for an earlier square. Allow 0 and 5–9 for a direct right turn or 1–3 for a later square. All 64 patterns satisfy the per-visit constraints. Verification includes the neighbours of each square even when they are visited elsewhere. Each case first reaches the western pose after 289 + 4k moves for k squares. The six independent choices of nine allowed digits give 531,441 settings per background.

Two checks include the excluded digits. One partitions the possible initial digits by the turn needed at each visit. A second C++ program literally walks all one million assignments on each board. All reach west before home in this experiment. Exactly 164,808 regular assignments per board take 301 moves. The second board has another 13,824 assignments outside this family with the same duration. The time alone cannot identify the mechanism. See [the distribution](../data/million34.csv).

Changing one departure site at a time to each of its nine alternatives gives 5,328 tests. Of these 2,350 keep the time, 2,969 change it and nine return home first. On the first board, changing (48, 1) from 4 to 5 alone gives 305 moves. Changing only (49, 5) from 3 to 5 gives 297. These settings have no claim of reachability from a blank board.

## Generality

Every step turns through a right angle. From south to west the number of horizontal moves is one greater than the number of vertical moves. For displacement −89 eastward, west moves exceed east moves by 89. Thus **length = 177 + 4 × east moves**. The common route contains 28 east moves and the two physical routes each contain 31. The headings and endpoints determine a residue class. The board determines the time.

The earlier marker-to-west pair at 23,613,960,091,888 and 23,613,960,093,188 (trip start clocks) took 269 and 277 moves. The starting pose was (48, 10, N), so these illustrate variation on another route. The two 301 passages are a small sample of the exact centre-to-west journey. See [paired trips](../data/passages34.csv).

[Lean](../lean/Passage34.lean) proves the count, local square rule, composition with first arrival, and transfer between boards agreeing on the departure footprint. The particular digits, historical provenance and enumeration are checked computationally. Run `python3 report/examples/check.py` and `python3 report/examples/all_digits.py` for the small reproductions.
