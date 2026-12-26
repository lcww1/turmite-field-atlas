# The centre opened for one move. The physical read came 66,149,191,046 moves later.

The centre in this study is the monitored pose (44,0,S). Home is (0,0,N). A frozen connection means that starting afresh at home, following current turns without writing, would reach that pose. The physical ant can be elsewhere on its trip. This is why a connection can appear and vanish without a physical read.

## The two tied approaches

At 42 trillion, two of the [198 approaches](../reference/next-bounds.csv) had the joint lowest bound of 30 trips. Both needed reads 8, 9, 0. Here is what actually happened before the first change.

| Approach | Read 8 | Read 9 | Read 0 |
|---|---:|---:|---:|
| (44,1,W) | 42,384,074,790,527 | — | — |
| (43,1,S) | 42,384,074,790,530 | 42,384,229,625,238 | 42,632,966,894,482 |

The first switch occurred on the trip starting at 42,632,966,894,240, after 46,366,192,036 completed trips from the reference home. The lower bound ordered the candidates but gave little information about the actual wait. The [separate advance calculation](../forecasts/advance43.jsonl) called the specific clock, pose and digit.

## From four poses to eight

On this 492-move trip, 104 changes touched 47 old circuits. At offset 242 the read of 0 at (43,1,S) joined the four-pose centre circuit to home. At offset 243 a read of 4 at (42,1,W) split off an eight-pose circuit containing the centre. The frozen home lengths immediately after the two writes were 512 and 504.

Allow any of this trip's 52 reflected changes to be undone on its final board. Exactly one pair suffices on its own, the one at 243. Every repair needs it. Undoing that pair gives a frozen home length of 532 with the centre at offset 260. The actual final length was 516 with the centre still detached.

Only [four departures](../data/loopTouches43.csv) used a site of those eight poses strictly between separation and the next connection. They read 6, 5, 7 and 8. None changed the turn. The next opening trip still had the same ordered eight-pose circuit, although some digits had advanced.

## What finally delivered the visit?

A 388-move trip began at 42,699,116,084,944. Of its 33 reflected pairs, a single change at offset 172 and its reflection would connect home to the centre, giving a 404-pose circuit. That pair is indispensable if the only allowed interventions are subsets of this trip's changes. In the actual trip there were two additional changes in connectivity.

| Physical clock | Read at | Effect |
|---:|---|---|
| 42,699,116,085,116 | (42,2,S), 0 | Joined the eight-pose circuit |
| 42,699,116,085,122 | (39,3,N), 4 | Cut the centre away |
| 42,699,116,085,124 | (38,2,S), 0 | Rejoined it |
| 42,699,116,085,332 | Home | Started the 452-move visiting trip |
| 42,699,116,085,528 | (44,0,S), 6 | First physical centre read in this interval |
| 42,699,116,085,543 | (38,3,E), 4 | Separated it again |

The successful connection lasted across a return to home. The read came 404 moves after that last join, 196 into the next trip. The 404 elapsed moves and the 404-pose result for just the one pair are separate observations. After the visiting trip, reconnecting the centre by undoing its own reflected changes needs 14 pairs. There are four minima and 11 indispensable pairs.

## A much shorter way back

The second read came from a different route close to the origin. On the four-move trip starting at 42,741,737,212,188, the write at (1,0,E) joined the centre. The four reads were 7, 0, 0, 7. The two middle changes exchanged a circuit of four with a circuit of 396. The old arc between the opposite headings has exactly three edges, so the lengths meet the [earlier exchange criterion](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/arc-41t/). The next trip lasted 396 moves. At 42,741,737,212,364, exactly 175 moves after the connection, the ant read 7 at the centre. A 4 at (43,1,N) two moves later cut the link. At the next home the centre was on a twelve-pose loop. Here exactly six of the trip's pairs are indispensable, and those six suffice.

The [selected events](../data/centreEvents43.csv) separate the pre-recorded clocks from the later explanations. The [short Python replay](../examples/centre43.py) uses three home boards. The [full check](../code/centrecheck43.py) also matches the physical outer reads and compares the advance records. The optional forward test reconstructs all three boards from the previous full ledgers by replaying 13,820,191,372 moves.
