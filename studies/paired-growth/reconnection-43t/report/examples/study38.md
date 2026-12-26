# Which connection survived?

Liam Welsh (lcww1) · RLLLLRRRRR · 26 December 2026

Open [the experiment](study38.html) in a browser. To check the arithmetic and walk the short trips, run these commands from the extracted folder with Python 3.10 or later. Only the standard library is used.

```sh
python3 resolve38.py
python3 chain38.py
```

* [resolve38.py](resolve38.py) replays the four earlier trips containing the last four gate visits before 34 trillion, the later 388-move trip and the two proposed edits. The cumulative ledgers supply visit numbers. The four earlier right turns are recovered from poses. The right turn four visits back on either gate singles out starting digit 9 for that gate. A reachable home has equal digits at reflected gates.
* [chain38.py](chain38.py) replays the fourteen trips that changed the gate circuit. It checks each turn change against the 112-row [switch log](switches38.csv). Turn agreement at every circuit site during the gaps follows from successive cumulative counts. Both gate poses remain on one circuit. The last four-move trip replaces three poses of the 388-pose circuit and makes it the next physical trip.
* The [previous examples](study37.md) give the context for the six disputed states of the 348-move trip beginning at 35,581,028,190,820. Re-run `history37.py` to reconstruct the 100 four-site choices and their membership histories. The new tests resolve the remaining choice within that model.

All times count completed moves. At time t the ant is about to read the cell. The changed position is normally visible at t+1 going forward and t−1 going backward. Fields use full cumulative departure counts. The colour at a cell is its count modulo ten. One compressed snapshot record contains a little-endian unsigned 64-bit move count followed by 20,064 unsigned 64-bit departures in increasing y then x order, x from −55 to 76 and y from −76 to 75. `start37.bin` uses the original interleaved count and last-write format.

These examples need the supplied counts and snapshots. They do not simulate the long gaps or prove that a particular edited state is reachable from blank. The full report adds the native replay across the 2,763,385,744 moves from the opening approach until the gate trip, the larger search, physical logs and Lean proofs.
