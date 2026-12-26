# Switch order and the one-move opening

Liam Welsh (lcww1) · RLLLLRRRRR · 41 to 42 trillion moves

These two scripts need Python 3.10 or later and the files in this directory. They use only the standard library. Unzip first. Run from this directory.

```sh
python3 order42.py
python3 rejoin42.py
```

The gzipped inputs each hold one digit per cell in row-major order over x = −55…76 and y = −76…75, low y first. Headings 0, 1, 2, 3 mean N, E, S, W. Clocks are pre-read. A pose includes the incoming heading. The site changes from digit c to (c+1) modulo 10 after using the old turn. A read of 0 or 4 changes its next turn. Home means (0,0,N).

## Five six-switch trips

order42.py starts after exactly 41 trillion moves at (2,−2,S), uses seam41.py for literal physical steps and frozen circuits, and advances at most 1,166,244 moves. It predicts the intermediate arrangement from endpoint order before tracing it. The calculation holds the two middle switches back, preserving the original physical reads. Each endpoint is shown as a path number and a zero-based index. Path 0 starts at home and path 1 at the other circuit's upward crossing.

| Home clock | What to look for |
|---:|---|
| 41,000,000,092,036 | Lengths 12 and 28. The protected arc has length 11. Both lengths are preserved and trade places. |
| 41,000,000,155,476 | Lengths 28 and 12. Nested internal endpoints leave two extra upper loops. |
| 41,000,000,205,036 | Lengths 20 and 108. The linking endpoint at 7 falls outside the interval from 2 to 6. Home loses the middle exit. |
| 41,000,000,388,156 | Lengths 28 and 12. Alternating endpoints prepare the pair. |
| 41,000,001,166,244 | Lengths 20 and 108. The linking endpoint at 4 lies between 3 and 7. Home keeps the exit. |

The field balanced asks whether the two upper switches outside the middle pair read one 0 and one 4. When they do, bit records whether exactly one endpoint of the switch matching the middle turn lies inside the interval spanned by the other switch. In these six-switch examples preparation succeeds exactly for bit 1.

In the last example the protected arc has length 3, so preparation succeeds but the lengths do not trade places. The predicted final lengths are 124 and 4.

## One opening, two headings

rejoin42.py starts at home at 41,149,376,640,652. It verifies the 276-move trip and a different type of example involving 26 original circuits. The west-facing pose at (41,0) joins home for one move and is then trapped in a four-pose cycle. In the frozen final map it takes exactly 13 paired restorations to connect home to the east-facing pose. The script verifies both necessity and sufficiency. These interventions do not predict a physical waiting time.

The full study contains the physical ledgers, an independent rewind, the ten systematic samples and the Lean proof of the minimum on the compressed graph. The rule comes from [Tim McNamara’s slow-grower census](https://github.com/timClicks/turmite-autoresearch). The [preceding study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/arc-41t/) explains the protected arc.

## A later physical return

Run `python3 release42.py` to see the four-pose loop open at 41,443,403,397,416 and the next physical visit to (41,0,W) at 41,443,602,555,629. These are two short windows from separate measured boards. The small replay skips the intervening moves. Try the 16 substitutions at offsets 0, 4, 7 and 11 of a later twelve-move trip by inspecting the last item returned by check(). Home connects to the target precisely when offset 4 or 7 is selected.
