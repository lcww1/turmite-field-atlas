# A false alarm and two ways to separate

Liam Welsh · RLLLLRRRRR · 25 December 2026

Run `python3 check.py` in this folder. This is a small, read-only reproduction with no dependencies beyond Python 3.10+. The two starting boards are complete digit fields with the walker at (0,0,N), ordered from y = −76 to 75 and x = −55 to 76. Unlisted sites are blank. All departures in these examples stay inside the supplied rectangle. Times count completed physical moves before a read. The examples check the evolution from the given states. They do not certify the trajectory from the blank board.

In both examples local up points south. A and B are adjacent, with B one site north of A. P is a southward arrival just beyond A. Q is a southward arrival at B. A frozen circuit follows the current turns without writing. A trip uses the physical update rule until the next return to (0,0,N).

## The short route vanishes twice

For A = (15,6), the supplied opening is at move 27,100,000,141,312. Replay 1,543,652 moves. Although the second column below refers to frozen paths, all the boards come from the same physical trajectory.

| Home at move | First route from Q to P | What follows |
| ---: | ---: | --- |
| 27,100,000,141,312 | 4 moves | Digits equal |
| 27,100,000,440,280 | 12 moves | Still one circuit |
| 27,100,000,828,220 | 4 moves | Short route restored |
| 27,100,001,509,648 | No route | Separate circuits, equal digits |
| 27,100,001,684,964 | Split confirmed | A reads as 8 and B as 7 at home |

There were 100,354 trips before separation. Of the remaining 12,889 trips, two used both passages, 12,886 missed both and the final trip used P alone. The previous traffic counts for the forecast are in traffic.csv. The index is 132(y+76)+x+55. Divide each count from 26–27 trillion by the visits needed to change turn. Take the maximum among sites used on one heading by the union of the two frozen circuits. Divide 150036688885.75 by this maximum. Replaying the two forecasts gives 36.0284 and 7,829.3425 trips. Both are compared against the same remaining wait.

## Separation without either passage

The second case starts at 24,580,160,526,556, with A = (−14,23). Replay 476 moves. The two cuts are at (−14,22) and (−13,23), one on each directed arc. Neither P nor Q occurs on the trip.

The project builds on [Tim McNamara's census](https://github.com/timClicks/turmite-autoresearch). The earlier [27-trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/waits-27t/) gives the background on the paired passages.
