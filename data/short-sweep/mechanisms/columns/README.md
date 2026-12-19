# The lost return at column 135,608

[Overview](../README.md) · [Chronological reconstruction](collision.py) · [Verification log](collision.log) · [Eight-cell exit proof](replay/PORTS.md) · [Longer rules](transfer/README.md)

**The timing defect starts with a missed second visit on the previous crossing.** In the reference walk that visit updates one cell twice. The larger walk splits the visits across two cells separated by 49,152 rows. At the next crossing an incoming westward head consequently turns south on one board and north on the other. The remaining difference is a finite excursion with a precisely matching exit.

![Colour history of the first different turn and the vertical profile of its replacement excursion](break.png)

## Three departures

The word is `LLRLRRLLLRLLLLLLLLL`, on blank paint. Use the half-turned coordinates of [the original calculation](https://github.com/lcww1/turmite-field-atlas/blob/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions/columns/METHOD.md) and the absolute clock before turning. The [new independent replay](replay/README.md) checks every completed crossing through arrival at column 135,611, after 182,561,689,253 moves. It agrees with the archived guarded implementation on all 135,611 crossing records.

| Reference crossing | Larger crossing | Incoming | Reference site and old colour | Larger site and old colour |
|---|---|---|---|---|
| 86,455 | 135,607 | West | (66,804, 11,939) · 4 | (115,956, 61,091) · 4 |
| 86,455 | 135,607 | East | (66,804, 11,939) · 5 | (115,956, 11,939) · 4 |
| 86,456 | 135,608 | West | (66,804, 11,939) · 6 | (115,956, 61,091) · 5 |

The second visit has the same turn on colours 4 and 5. On the next crossing the first **593,339 upper reads** are identical. Then the smaller walk reads 6 at time 76,657,817,799. The larger one reads 5 at time 182,555,156,523. The larger site had been written only once. [Event extraction](replay/events.csv) checks the intervening visits. [Conflict.lean](replay/Conflict.lean) proves the resulting reads and exits from those event hypotheses. The exterior simulation supplies the hypotheses.

## The complete edit

At upper offset 593,339 replace the smaller walk's single departure by 132,493 departures. The new path starts facing west at the origin of its local frame and ends at $(0,-49{,}153)$ facing south. The smaller path ends at $(0,-1)$ facing south. This difference precisely cancels the vertical separation of the starting sites. The next **85,532 upper bytes match exactly**, and the remaining passages agree under the same insertions that already worked on the preceding crossing.

Put $D=49{,}152$. The shorter forecast allowed $16D$ additional moves, of which $2D$ were for this upper passage. The differences relative to that forecast are

| Observable | Calculation | Residual |
|---|---|---:|
| Moves | 132,493 − 1 − 98,304 | +34,188 |
| Right turns | 65,930 − 49,152 | +16,778 |
| Greatest distance west | 22,466 − 19,652 | +2,814 |

The reconstructed crossing takes 2,710,090 moves and contains 1,041,183 right turns. Its bytes agree with the independent replay. The [compact local certificate](patch-initial.bin.gz) lists the first old colour at each of 125,924 sites in order of first encounter. Starting at the stated pose, use the next byte on first encounter and the previous write on every later visit. [The verifier](collision.py) checks the resulting trajectory and the entire crossing, including the earlier 60-step defect at 66,953 and recovery at 116,105.

A shortcut fails. Removing 24,576 copies of `5,7,7,5` from the long descent produces an inconsistent shorter tape. Its last three revisits require 6, 5 and 8 but the spliced trace supplies 5, 6 and 5. Thus the 34,188-move residual is an accounting difference. The physical replacement includes the full descent. The first changed read determines the direction of divergence. Replaying its length and shape also needs the surrounding field.

## What now suffices at the exit

The [eight-cell calculation](replay/PORTS.md) follows columns $x-7$ through $x-4$ on rows −2 and −3. Four patterns can propagate to the next crossing with six inherited colours and two refreshed ones. Lean verifies 40 sufficient contact scripts plus two additional repair witnesses. Two independent enumerations find 2,134 admissible starting-pattern and contact-word pairs under the local return and exit assumptions. All 7,692 frozen contact forecasts matched.

[The conditional non-highway theorem](replay/Consequence.lean) isolates the outstanding problem. Prove that the rest of the pocket supplies accepted contacts and the required exterior conditions indefinitely. An exact global formula for the irregular excursion times is unnecessary for this approach. The successful replay does not establish that all future contacts are admissible.

At length 21 the [transfer experiment](transfer/README.md) finds an analogous distinction. Even the formerly untimed passages ended with a predictable 1,024-step sequence through eight billion moves.

## Reproduction

The saved-stream calculation uses standard Python 3.11+. Run in a fresh copy with `D` pointing to the [decisions directory](https://github.com/lcww1/turmite-field-atlas/tree/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions). The raw replay, Lean checks and extensions have their own instructions. [Independent replay](replay/README.md) · [Edge transfer](transfer/README.md)

~~~sh
python3 -B segments.py "$D"
python3 -B collision.py "$D"
python3 -B figure.py
~~~

The optional figure requires NumPy and Matplotlib. The exploratory alignment tool `diagnose.py` accepts a directory of uncompressed `x.bin` streams followed by the decisions path and the two crossing numbers. It reports both the first unequal old read and the first unequal turn.
