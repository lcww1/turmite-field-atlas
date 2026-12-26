# Which later observations distinguish earlier histories?

Liam Welsh (lcww1) · RLLLLRRRRR · Position before departure t is the state at t. North, east, south and west are 0, 1, 2 and 3. A digit 1 through 4 turns left. Each departure advances its digit modulo ten before moving.

## What a history means

Freeze the field after each of the 348 successive departures of the trip starting at 35,581,028,190,820, and also before the first one. On each fixed field, start at H = (0,0,N) and follow the turns without writing. Record membership of C = (44,0,S) and W = (−45,46,W) in that orbit. One history is the sequence of those two yes/no answers at all 349 states. The walker can be elsewhere during a connection. A connection surviving until the next home is especially informative because the next physical trip from a reachable home follows the circuit frozen there.

The [36 trillion study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/histories-36t/) supplies the finite decision table. The earlier admissible edits are simultaneous independent digit choices at sites visited from the 34 trillion checkpoint, subject to the measured itinerary through 36 trillion. Keep the starting pose and all other digits fixed. This does not condition on the intermediate read colours. Edited fields are controls, with no assumption of reachability from a blank field. The [previous derivation](../examples/windows.md) explains why precisely two groups of offsets and two gate turns remain. The full reduction is retained as [input](../reference/transfer36.json). The new calculations use that reduction and independently reconstruct the four relevant digit domains and explicit witnesses.

## Projection to earlier turns

At a site with digit x at 34 trillion and n departures up to the cutoff, an edit y is initially allowed exactly when the first n turns from x and y agree. To preserve the earlier turn history while extending the physical itinerary, test the turn pending at the cutoff at each site actually read in the extension.

* Necessity follows from the first such read. The same physical itinerary up to it gives the same number of writes there. A turn disagreement forces different next positions.
* For sufficiency, restore measured starting digits at all sites used in the extension and retain every other edited digit. At each restored site the first n turns already agreed. The pending turn also agrees by hypothesis, covering every earlier state even between the last visit and the cutoff. This preserves the old frozen turn fields and therefore any statistic of them. On the extension every visited site now supplies the measured digits, so the same path follows by induction.

Thus later reads can still remove individual digit choices without eliminating additional earlier turn histories. This is a statement about existence of a representative within independent digit domains. It would not generally hold for correlated edits or histories of read colours. See [Projection37](../lean/Projection37.lean).

## The four sites

| Bit | Site | Starting digits at 34 trillion | Reads before cutoff | Pending digits | Role |
|---|---|---|---:|---|---|
| N | (43,1) | 5 or 6 | 5 | 0 or 1 | Enables offsets 169, 172, 173 |
| S | (43,−2) | 5 or 6 | 5 | 0 or 1 | Enables offsets 177, 180, 181 |
| U | (45,1) | 5 through 9 | 2 | 7, 8, 9, 0 or 1 | Upper gate |
| L | (45,−2) | 5 through 9 | 2 | 7, 8, 9, 0 or 1 | Lower gate |

Every measured pending digit is 1. Each next read eliminates all its right-turn alternatives. The two timing bits control which groups are active. For each active group, two left gates give W alone, two right gates give C alone and mixed turns give both. An inactive group has neither.

If s timing sites and g gates are still unread, put e = 1 when s = 2 and 0 otherwise. The number of histories is **(2^s − e)(1 + g) + e**. There are 2^s possible timing patterns. Each nonempty one admits 1 + g distinct memberships. The all-off pattern, when available, contributes just one history. [Histories37](../lean/Histories37.lean) counts all sixteen observation subsets and proves strict decrease for any new site. The executable [small test](../examples/history37.py) checks all 100 digit assignments with all 349 membership states, then filters them against the additional observed turns. These 100 are assignments at four sites, not the total number of permitted full fields.

## Two local alternatives

At a reachable home the physical trip follows the initial frozen orbit until it first returns, even when it changes turns along the way. This property comes from [Excursion](../lean/Excursion.lean) and [Axis](../lean/Axis.lean). Reflection in y = −½ reverses traversal. On a complete trip of length n, departure i has its partner at n − 1 − i. No northward crossing of the axis is possible away from home. All tests below concern the field at departure from home.

1. **The open corner.** With R L R L at (42,0), (43,0), (45,0), (46,0) respectively, northbound arrival at either upper site would require a northward crossing away from home. The two remaining southbound poses are joined by a four-move route if (43,1), (44,1), (44,2), (45,2) turn L L R R. Injectivity gives the reverse implication. Reflection gives both lower visits and their order. [Quartet37](../lean/Quartet37.lean) proves that a completed trip reading any one must read all four exactly once under these conditions. On the original route the fixed midpoint crossing at (−43,−1,S) is 416 moves from the first timing read. Reflection then gives the last timing read at 2 × 416 − 1 = 831. No claim that the circuit is connected to home follows from a segment of it.
2. **The closed square.** When the four sites (45,1), (46,1), (46,2), (45,2) turn left, (45,1,S) lies on a four-pose loop avoiding home. With R L at (45,0), (46,0), the remaining northbound approach is impossible. Neither gate can be read during a completed trip. The revised route places the same crossing 420 moves from the first timing read, giving 839 instead. [Bypass37](../lean/Bypass37.lean) proves the exclusion and spacing conditional on the stated local turns and finite prefix. The step-by-step checker supplies the board-specific evidence.

## Why a detached loop grows

Start on a closed circuit at the old successor of a changed edge. If all other outgoing edges on the original circuit agree after the trip, the entire old list of poses still occurs consecutively. The last edge now goes elsewhere, so a return requires more moves. On every legal pose (x,y,h), the residue 2x − (h mod 2) advances by one modulo four on each move. Hence a return needs a multiple of four moves, and the gain is at least four. [Detour37](../lean/Detour37.lean) proves this for any new return. It makes no assertion that the new circuit is separate from home. Multiple changed edges can split a circuit, so the empirical comparison follows all original poses.

The historical comparison uses archived first openings of refreshed protected circuits. Selection was made in the original studies and the protected sets changed over time. These are descriptive counts, without an independence assumption. Each record names the pose opposite the walker whose switch opens the loop. The [source manifest](../reference/opening-sources.csv) identifies each original interval. Fifteen missing starting fields from the first interval were rebuilt with the vector stepper, checking the full cell counts, timestamps and pose at the following checkpoint. All the starting fields needed to repeat the comparison are included.
