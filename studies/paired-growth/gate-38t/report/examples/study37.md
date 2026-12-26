# Two reads and a bypass

Liam Welsh (lcww1) • RLLLLRRRRR • 26 December 2026

Open [index.html](study37.html) locally to compare the four routes and choose which of the four sites has been read. The examples work offline. For an independent check, use Python 3.10 or newer in this directory. There are no package dependencies.

```sh
python3 -B history37.py
python3 -B bypass37.py
python3 -B balance37.py
python3 -B square37.py
python3 -B check.py
```

* **history37.py** reproduces ten histories on the same 348 physical moves. It walks 100 possible assignments at four sites, checks all 349 states and tests the sixteen subsets of later observations. The last line about 831 moves refers to a conditional route on a separate loop at the start, before the bypass formed.
* **bypass37.py** changes the starting digit from 0 to 9 at a mirrored pair in column 45, column 46, both or neither. Each pair lies on rows 2 and −3. They all preserve the 404 physical moves beginning at 36,410,982,663,164. Test them again on the trip beginning at 36,572,788,222,944. The predicted frozen route and the walk with writes disagree for each single-column edit. This rules those two edited home fields out as blank-start states. The measured field and the double edit agree with their respective frozen routes. Agreement alone cannot certify reachability.
* **balance37.py** compares a separate eight-site edit to the measured case. It preserves total visits, alternating row and column sums, parity at each site, reflection at the recorded home and the earlier itinerary. At the six disputed states, the walker has the same position, direction and recorded trip reads. Home's frozen circuit contains the western target on the measured field and the centre target on the edited one. These tests are necessary filters. They do not show that the alternative field is reachable.
* **square37.py** follows the four-pose square on the trip after the western read. It checks all four changes of size while the loop attaches and detaches. Suppressing the switch at (47,9) and its mirror leaves the square separate and preserves every physical pose on that trip.
* **check.py** repeats the previous gate and timing examples. See the [earlier instructions](previous.md) and [decision table explanation](windows.md).

## What to check

The first deciding read is at 36,572,788,223,150 at (43,1,S). The second is at 36,572,788,223,989 at (43,−2,W). Both read 1. Against an alternative 0 the first different position is exactly one move later. The recorded walk never needs to read either gate on that trip. The timing groups at offsets 169, 172, 173 and 177, 180, 181 of the earlier trip must both be active. The remaining path-only possibilities are W, C and both. Home reflection excludes the mixed-gate choice that gives both.

**Data.** trips37.gz contains two concatenated home fields before the preparation and western trips, in that order. Each is 20,064 digit bytes with row-major index x + 55 + 132(y + 76). North increases y. The remaining inputs are described in previous.md. The first board for the 348-move example is in west36.json. The larger archive includes the supporting departure logs and the run through 37 trillion. This small subset checks local witnesses without replaying the trillion intervening moves.

Thanks to Tim McNamara for the slow-grower census that motivated this study.
