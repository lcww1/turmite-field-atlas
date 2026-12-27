# How few switch pairs can reconnect home?

Liam Welsh (lcww1) · RLLLLRRRRR · December 2026

Each switch changes the turn at a cell. In the reachable heading parity this swaps two outgoing edges. At a reflected home cut a site above the seam has a partner immediately reflected below y = −½. Count the two changes together as one choice. All interventions here are on copies of frozen boards. They change no recorded physical move.

## Replay in Python

Extract the files together. Use Python 3.10 or later. No packages are required.

```sh
python3 routes43.py
python3 north43.py
python3 east43.py
python3 centre43.py
```

A clock counts completed moves before the specified read, and offsets start at zero. Headings 0, 1, 2, 3 denote N, E, S, W. Home is (0,0,N). All digits are row-major, x = −55…76 and y = −76…75, starting at low y. The ten turns in digit order are RLLLLRRRRR. Use the current turn, advance the digit modulo ten and move. On a frozen board omit the digit change. The scripts share stepping functions from seam41.py.

### Restoring the original turn

routes43.py starts with the [previous 26-circuit example](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/order-42t/). It should recover the same unique 13 pairs. It then runs five short examples from routes43.gz, each stored as an unsigned little-endian 64-bit home clock and 20,064 digit bytes. For each, hold the middle changes fixed and try to reconnect the original last upper pose to home. The program compares a shortest route with all subsets of the other changes, including a separate check on the opposite heading.

| Home clock | Old circuits | Minimum | What to check |
|---:|---:|---:|---|
| 42,000,000,038,876 | 7 | 2 | Offsets 14 and 16 are the unique minimum. Only 16 is unavoidable if a third change is allowed. |
| 42,000,000,128,148 | 5 | 1 | Restore either offset 1 or offset 6. Neither is necessary by itself. |
| 42,000,000,324,012 | 4 | 5 | There are three minimum sets. The choices at successive levels cannot all be combined independently. |
| 42,000,001,444,440 | 3 | 1 | Restore either offset 10 or 15. The opposite heading is already on the home circuit. |
| 42,000,002,229,508 | 3 | 2 | Both minimum sets use 19. A longer solution avoids it. No single choice is indispensable. |

### Applying a switch to reach a gate

north43.py runs in the other direction. It starts from the original digit board at 42,075,589,478,292 in north43.gz. The next trip lasts 212 moves. A choice now means **applying** one of that trip's 21 reflected pairs. The target is (−6,46,N). All pairs except those at offsets 16, 19, 35, 86 and 87 can be left unspecified. The script tries all 32 combinations of the five, allowing the remaining choices to vary independently at each visit. For every combination just one outcome is reachable. On the unedited walk, the following trip has 836 moves and 16 gate departures.

The 212-move example involves 18 original circuits. The full study checks the same result with literal full-board enumeration of all 2,097,152 paired settings and a reverse reconstruction from the next physical ledger.

### The brief eastern connection

east43.py starts at 42,384,074,790,152 in east43.gz. Follow the first 788 moves, then trace the next 636. The write at offset 273 of the second trip prepares a six-move route from (45,4,E) to (48,7,E). Two moves later the turn at (44,3) separates a 28-pose circuit containing that route. The home circuit eventually shrinks to 12.

Now allow all 69 reflected pairs of the second trip to be restored on the final frozen board. The program checks all eight shortest solutions on the full map. Each restores 12 pairs. The eight arrival offsets run from 215 to 227. These arrivals are hypothetical. The eastern Lean files check the lower bound and the requirements at each of the twelve levels, and verify all eight choices on the compressed graph.

### Distinguishing connection from arrival

centre43.py reads three 20,064-byte boards in centre43.gz in clock order. At 42,632,966,894,482 the centre (44,0,S) connected for just one move. At 42,699,116,085,528 the ant physically read it. The third example reaches it on a 396-move trip just after a four-move trip exchanged two circuit lengths. The checks use the old and new frozen maps as well as physical writes.

### Formal scope

The accompanying Lean 4.35.0 files prove the general budget equivalence for disjoint pairs of tails, the reduction under explicit reflection hypotheses, and the two opposite-heading implications under path hypotheses. The northern example includes the exact five-variable rule on a 42-tail graph. Python constructs the graph and checks its physical correspondence. In the small ZIP run `sh check-lean.sh` from this directory to compile and kernel-check these modules. The full archive provides its own verification script.

Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch) that prompted the investigation.
