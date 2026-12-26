# The sixteen gate visits

The ant reached (−6,46,N) at 42,075,589,478,728. Its previous departure from this cell was at 9,388,238,105,072. What changed after 32,687,351,373,656 moves? The connection was made near home. The digit at the distant cell had been waiting there all along.

## The two trips

Start at (0,0,N) at 42,075,589,478,292. A clock is the number of physical moves already completed. Offset zero is the first departure. Tracing the old board without writing gives a home circuit of length 212. The target Z = (−6,46,N) lies on a different circuit of length 304. The physical trip changes turns at 42 sites in 21 reflected pairs. Across both headings these changes touch 18 old circuits containing 928 poses.

Freeze the board after each actual change and ask if a fresh departure from home would reach Z. The answer changes only three times.

| Offset written | Departing pose | Frozen home length before | After | Z after the write |
|---:|---|---:|---:|---|
| 35 | (−2,13,E) | 232 | 536 | Connected |
| 86 | (1,5,S) | 528 | 148 | Detached |
| 87 | (2,5,E) | 148 | 528 | Connected |

At offset 35 the ant reads 0 and leaves 1. The new turn splices the 304-pose circuit into the 232-pose home circuit. At 86 it splits off 380 poses. At 87 it joins them back. The intermediate boards need not be reflected. At the next home, 42,075,589,478,504, the frozen circuit length is 836, and the actual next trip follows it. The first northern gate is 224 moves into that trip.

The upper visits run from x = −6 to x = 1 on y = 46. The lower visits return in reverse order on y = −47. The last is at 42,075,589,479,115. All sixteen arrivals have the registered heading. All read 8 and turn right. **Access was restored, but none of the sixteen turns went out through its gate.**

## Which changes really matter?

On a copy of the initial board, apply any subset of the 21 reflected pairs. Each label denotes the offset of the upper turn change. This direction of comparison is the reverse of the [restoration experiment](routes.md). Write s35 for applying the pair at 35, and likewise for the others. Starting from home, the resulting frozen path reaches Z exactly when the following expression is true.

```text
s35 AND (NOT s86 OR s87 OR (s19 AND NOT s16))
```

* Only 35 is indispensable. On its own that reflected pair gives an 820-move circuit through Z.
* Adding 86 alone to 35 breaks the connection. Adding 87 repairs it. There is a second way around the break if 19 at (0,5,W) is set and 16 at (0,4,S) is clear.
* The remaining sixteen choices cannot change this yes or no answer. They can change the length and itinerary. Applying all 21 pairs gives the observed 836 moves.

This distinction matters when interpreting a physical trace. The write at 87 makes the connection in this history, yet another history of the frozen settings can dispense with it. The formula describes this board and target only.

## Checks

The [Python example](../examples/north43.py) keeps the 42 possible upper departing poses at switch sites and follows all other segments to the next such pose, Z, or a downward crossing. For each of the 32 patterns on the five specified labels it even allows the other choices to vary on each visit. Exactly one terminal is reachable in each case. Lean checks [the graph](../lean/GateData43.lean), [termination and the formula](../lean/Gate43.lean) for every fixed setting. The graph is regenerated from the saved digits and compared byte for byte when verifying the report.

A separate [C++ enumeration](../code/gate43.cpp) follows the full board for every one of the 2,097,152 assignments. The [checker](../code/northcheck43.py) compares each answer individually, tests that each of the five labels can change the answer, and matches the physical outer reads and gate log. Exactly 851,968 assignments connect, or 13/32. This fraction counts hypothetical settings. It is not an estimate of how often the ant will reach Z.

A further check starts from the departure ledger at 42,080,000,000,000 and undoes 4,410,521,708 moves. It recovers the initial home pose and all 20,064 digits. In the full archive use `sh report/verify.sh --rewind` for this slower test. The [small examples](../examples/README43.md) omit the large ledger.

## What became of those gates?

The same sixteen sites were visited again on the trip starting at 42,598,288,270,788. This time they all read 9. On the trip at 42,664,479,359,992 the two rows shifted six cells west. Four of the old sites, at x = −6 and −5 on both rows, read 0. They still turned right on that visit. They now hold 1.

At 43 trillion the four registered poses lie on two reflected circuits of length 12. On separate copies, impose each registered arrival and run until returning inside the two rows. These [four tests](../data/laterGates43.csv) reach y = 47 or −48 and return in five or ten moves. They give a concrete reason to track a possible next outward turn separately from reaching the perimeter.
