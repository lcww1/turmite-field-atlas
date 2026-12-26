# Why the first opening lasted one move

The [initial list](../reference/next-bounds.csv) gave the smallest lower bound, 38 completed trips, to (41,0,E). It required reads 9 and 0. The first read was at 41,149,376,640,449. The second was at 41,149,376,640,789, after 10,942,193,618 complete trips from the reference home cut. The minimum picked the pose correctly on this occasion. It did not predict a useful waiting time.

## Two meanings of connection

A clock is the number of moves already made, immediately before the specified read. The following lengths describe the frozen successor map at each point. The ant does not walk an entire frozen circuit between reads.

| Point in the walk | Home length | Where is (41,0,W)? |
|---|---:|---|
| Home at 41,149,376,640,652 | 276 | Separate circuit of 28 |
| Just before offset 137 | 400 | Separate circuit of 28 |
| After offset 137 at (41,0,E), read 0 | 428 | Joined to home |
| After offset 138 at (41,−1,S), read 0 | 424 | Detached in a circuit of 4 |
| Next home at 41,149,376,640,928 | 28 | Still in the same four-pose circuit |

The four poses are (41,−1,S), (42,−1,E), (42,0,N), (41,0,W). None is on a secondary switch site. Once the middle pair has switched, changing any subset of the **other** switches cannot free that west-facing pose. This statement holds for this trip's switch set. A later physical trip can change the situation.

The east-facing pose A at (41,0) is a different question. Which switches separated home from the place where the middle pair acted?

## Where the exchange actually occurred

There were 64 turn changes, of which 62 form 31 reflected pairs outside the middle. Fifty of the opposite tails lie outside the initial two circuits. Counting all the circuits touched by the switches gives 26 circuits on 568 poses. The [two-circuit theorem](order.md) does not apply to this union.

For diagnosis, apply the other 62 changes to the starting turns and hold the middle two back. This gives 40 circuits. Home now has length 28. A is on a four-pose circuit entering the upper half at (40,0,N). The original 28-pose circuit from (42,0,N) is intact. Applying the middle pair trades **4 and 28** at those two inputs. Home's 28 poses stay exactly the same throughout that calculation. The final 28 at home and the 28 at A are distinct circuits of equal length.

## A minimum with a certificate

Fix the middle pair in its final state. For each of the 31 other reflected pairs choose either the final successors or the original successors at both sites. Cost is the number of pairs restored. This is a question about a fixed permutation, with no claim that an altered physical history supplies those reads.

Exactly 13 pairs suffice to put A back on the home circuit. Identify them by the corresponding upper offsets from the start of the trip, counting from zero.

    5   13   16   18   21   36   42   87   105   108   124   130   136

All thirteen are individually necessary. For each candidate j, forbid restoring j. At every other secondary switch allow both successor choices independently, even if they would be inconsistent across visits or reflected sites. This larger graph contains every path allowed by any genuine choice omitting j. Start from H and mark all reachable poses. For each listed j the marked set excludes A. This is a separate obstruction for each of thirteen distinct pairs. Restoring precisely those pairs gives a direct path to A, proving the lower bound sharp and the minimum set unique. The resulting home circuit has length 292. With the middle switches held back the same test gives the same minimum and a home length of 268.

[The physical replay](../examples/rejoin42.py) also checks the four-pose circuit, counts the original and intermediate components, and regenerates [the finite graph](../lean/RejoinData42.lean). The compressed graph retains H, A and the 124 secondary tails. Between them successors do not depend on any choice. Each vertex number carries its membership in the 13 sets in its low bits. [Lean](../lean/Rejoin42.lean) checks all thirteen separations and an explicit successful path, and proves the minimum for the compressed **final** graph. Python checks the construction from the board and the calculation with the middle pair held back. [An independent rewind](../code/reconstruct42.py) undoes 623,359,348 moves from the next physical checkpoint, using the departure counts. All 20,064 digits at the starting home agree with the board captured by the forward replay.

The two findings give separate tests for future openings. Check which of the two opposite headings is the target, then ask whether an exchange happens on the home circuit or somewhere else.

## How the west-facing pose came back

A later visit tests the distinction between freeing a loop, retaining a connection at the next home cut and physically visiting a pose. The [physical reads](../data/loop42.csv) include every departure at all four sites over the relevant interval.

1. At 41,443,403,397,048 the incoming heading at (42,0) was south. Read 3 left the turn unchanged. At 41,443,403,397,416 read 4 changed the next turn there. The four-pose circuit joined a home circuit of length 456. This was the first change at any of the four sites since the split, 294,026,756,626 moves earlier.
2. The next three changes in the connection to (41,0,W) came at offsets 175, 180 and 248 of the same 372-move trip. During the connected interval the walk reached (46,1,E) at 41,443,403,397,427. Another join at 255 and loss at 258 left the target on a 172-pose circuit at the next home. Home itself had length four.
3. A 12-move trip started at 41,443,602,555,444. Before it, the target belonged to a 332-pose circuit. A switch at the origin made the home length 16. At offset 4 the read of 0 at (2,0,S) joined the two circuits. The target stayed joined to the next home. The length at that cut was 348.
4. The next trip read 5 at (42,0,S) and turned west. It reached (41,0,W) at 41,443,602,555,629 and read 1. That is 199,158,213 moves after the release and 181 after the near-home switch. The subsequent trip revisited the pose at 41,443,602,555,945 and read 2.

The 12-move trip had switches at offsets 0, 4, 7 and 11. In [all 16 frozen combinations](../data/return42.csv), home connected to the target exactly when at least one of offsets 4 and 7 was included. Both sites are in column 2. They are alternative ways to make the connection on this board. In physical order offset 4 acted first. The two sites in column 0 affected length but could never supply the connection alone.

[release42.py](../examples/release42.py) replays the two windows from saved boards. [The reverse check](../code/rewindrelease42.py) recovers both from the ledger at 41,450,000,000,000. The small replay skips the intervening moves explicitly. The outer trace establishes absence of visits during the gap. We do not infer uninterrupted disconnection between sampled trips. The reduced site transcript had already listed the release, column 46 and both subsequent reads when the Ryzen’s last sampled checkpoint was 41,210,000,000,000. See [records 152 to 154](../data/readtiming42.csv). The timing claim concerns the reads. The explanation of their connectivity is retrospective.
