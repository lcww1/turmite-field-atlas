# Two quiet excursions on explicit finite paint

[Initial colours](paint.csv) · [Physical replay](replay.py) · [Results](results.csv)

For each example start at (−1,0) facing south. Use the indicated nonzero colours, with zero elsewhere. The first move is a left turn to the east and enters (0,0). Time t means t moves have finished, including that initial move. The walk then stays in x ≥ 0 through the reported alarm.

| Binary job | Painted cells | Quiet moves | Maximum x | First violating read | Prior departure | Far position |
|---:|---:|---:|---:|---|---:|---|
| 3514 | 30 | 633 | 15 | (14,2) at 633 | 501 | (13,−5) at 591 |
| 15357 | 34 | 781 | 15 | (14,8) at 781 | 649 | (13,1) at 739 |

Both reads see colour 2, have age 132 and follow a trip of radius seven. In the second example the 781 preceding departures at clocks 0 through 780 are quiet at radius six. Its alarm is at **entry-relative clock 780** because entry occurs at clock 1. Thus depth 15 and that query clock occur on a genuine finite start, with a coordinate span of 16 over the full window.

The examples came from tracing paths to depth 15 and to entry-relative clock 780 in the indicated binary jobs. A site's turn sequence determines its admissible initial phases. Unobserved cells and single left turns can leave choices. The selected colours satisfy even occupancy on every right-hand face wholly in x ≥ 0. Some unqueried paint serves this parity condition. The checker verifies parity, the first 15 branch bits, every physical move, all relevant distances and the first alarm directly.

These are prepared configurations at the cut. Satisfying the parity condition does not prove reachability from an earlier walk that started behind a blank half-plane. No assertion of blank-start attainment follows.

Run from this directory with Python 3.

```sh
python3 -B replay.py | cmp - results.csv
```
