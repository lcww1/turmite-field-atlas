# One finite pattern produces triangles for an entire family

**One north-facing start with 26,188 painted sites works unchanged for every nonempty palette whose cyclic repetition begins LLRLRRLLL.** The [common-grid theorem](Shared.lean) proves exact equality of every head position and heading. It uses only colours 1 through 6 on a background of colour 0. This gives a common expanding triangle across the entire family. The resulting path never becomes an eventual translation, has discovery rate tending to 3/20, and fills half its growing bounding box in the limit.

These statements concern the constructed starts. The [blank theorem](../README.md) applies to the literal nine-letter word. No blank-entry assertion for the other words is needed.

[Common grid with seven-letter rule](../examples/shared/LLRLRRL.json.gz) · [Same grid with eight-letter rule](../examples/shared/LLRLRRLL.json.gz) · [Native endpoint comparisons](../examples/shared/golly.csv) · [Kernel audit](../checks/Shared.log)

## Why nine letters suffice

The long blank history can include much larger departure counts. Its behaviour changes when the six-column description starts. From move 500,195 onward **every departure reads a raw count from 0 through 8**. This is a bound on the number of previous departures from the particular cell, before taking any modulus.

The [budget calculation](Cap.lean) checks the final board of the reference block on the half-plane $x\ge142$. Its largest count there is at most nine. Counts only increase. The last departure from a site reads one less than its final count. Thus all reference moves there read at most eight. The proof transports this bound to every copy of every passage, using the same translated states as in the blank proof. [Generated comparisons](../generated/Nines.lean) · [Kernel replay](../checks/Nines.log).

This fact separates the long blank transient from the dynamics of sustained expansion. Only the first nine decisions of the infinite cyclic word are used during the expansion. For the seven-letter word LLRLRRL, for instance, the eighth and ninth decisions are its first and second letters again. Changing any later decisions preserves every future turn on the prepared grid.

## Constructing the seed

1. Replay LLRLRRLLL on the blank grid through exactly 500,195 moves. Store the **unreduced departure count** $c(x,y)$ at every site. At this instant the head is at $(238,-239)$ facing east.
2. Drop everything west of $x=142$. The [moving-frame bound](../Shape.lean) proves that all later departures occur to its east or on that line.
3. Move each retained count at $(x,y)$ to $(-y-239,x-238)$. This prescribed rotation and recentering takes the entrance pose to the origin facing north.
4. For the **common pattern**, paint the retained counts 1 through 6 as written. Set all other sites to zero.

Why is step 4 valid? No eligible palette can have fewer than seven letters, since each possible period from 1 through 6 contradicts at least one letter of the required opening. At a site initially carrying count seven or more, any remaining old counts are 7 or 8. Their turns are both L. After clearing that site, the corresponding turns come from indices 0 and possibly 1, also L. Each site of count nine or higher is never read again. The simultaneous pose theorem proves this argument for every clock. The evolving colours can differ.

The [first construction](Family.lean) used a different fourth step. For a palette of length $m$ it painted $c(x,y)\bmod m$. This is still a valid seed and serves as a control. [Seven-letter control](../examples/LLRLRRL.json.gz) · [Eight-letter control](../examples/LLRLRRLL.json.gz) · [Original kernel audit](../checks/Family.log).

[Transfer.lean](Transfer.lean) proves the physical evolution agrees, at every clock, with the transformed nine-letter suffix. The grid colours lie in the literal target palette. All nonzero entries lie inside the proved finite rectangle $[-470,9]\times[-96,13]$. The actual files have smaller support. Lean proves finite support, the six-colour bound for the shared start and its exact trajectory. The following support counts come from the exported coordinate lists, which [review.py](../review.py) reconstructs and compares.

| Palette | Common grid | First construction | Head at 1,000,000 |
|---|---:|---:|---|
| LLRLRRL | 26,188 | 34,673 | (−86, 216), west |
| LLRLRRLL | 26,188 | 32,261 | (−86, 216), west |

These are sufficient patterns. No minimality is asserted.

The prepared walk reaches $(6k,6k)$ facing north at $19\,104k+240k^2$ moves. At these joins, for $k\ge4$, the inclusive box measures $451+12k$ by $97+6k$. For every prepared clock $j\ge80\,256$, take the original nine-letter box $[-43,r]\times[b,u]$ at $500\,195+j$. The prepared box is exactly

$$[-u-239,-b-239]\times[-96,r-238].$$

The new bottom at −96 follows from a proved visit to the previous abscissa 142 and exclusion of everything to its west.

The area convention is important. Initial paint contributes no visits. The [cardinality proof](PreparedArea.lean) counts only the head positions from the prepared start. Removing the original prefix changes the count by at most 500,195 at each corresponding later time. The [box proof](PreparedBox.lean) uses the trimmed dimensions above. Together they yield the two limits for the prepared path without identifying nonzero support with visited history.

## Independent controls

Both versions for each of the two supplied words were run at moves 1, 1,809, 19,343, 19,344, 19,345, 80,256 and 1,000,000. The native Golly 5.0 RuleLoader, the frozen production TurmiteCore bridge and a separate sparse replay agreed at all 28 endpoints. Each check covers the exact head, heading and all nonzero colours. The Golly endpoints do not measure visited history. The bridge is validated only for literal words of length 1 through 8. The formal argument covers the longer palettes.

The [seed utility](../seed.py) regenerates an example from the parent directory.

~~~sh
python3 -B seed.py --shared LLRLRRL example.json.gz
~~~

Omitting `--shared` selects the first construction. The program accepts any eligible L/R string. Its compressed JSON contains a sorted list of nonzero cells as x, y and colour triples. A longer palette uses the same file layout outside the Golly bridge's supported word range.

For the optional native checks, supply the source directory of a **fresh copy** of the validated bridge with its CPU executable and the pinned native runner installed. The runner needs a new destination and may generate rules in the copy.

~~~sh
python3 -B seed.py --check "$fresh_bridge/src" new-comparison
cmp examples/golly.csv new-comparison/golly.csv
python3 -B seed.py --shared --check "$fresh_bridge/src" shared-comparison
cmp examples/shared/golly.csv shared-comparison/golly.csv
~~~

[Binary and bridge hashes](../examples/engines.txt) · [Back to the blank result](../README.md)
