# Forced returns after leaving a neighbourhood

Suppose one ant follows a word in the table, with arbitrary heading and any finite initial colouring on the square lattice. At a **nonzero read** at time t, let s be the immediately previous departure from that site, when it exists. Write z(u) for the position just before departure u. Define

    radius(s,t) = max { ‖z(u)−z(t)‖∞ : s≤u≤t }.

For the nine research words below, **arbitrarily late nonzero reads at distinct sites have radius at least four**. The ant leaves the 7 by 7 square centred on the site between those consecutive departures. This holds even outside every fixed finite set. Age and radius estimates from separate searches can refer to different reads. Recurrence to a fixed site and unbounded radii remain open.

| Word | Forced radius | Slice width W | States including reset |
|---|---:|---:|---:|
| LRL | 4 | 7 | 28,709 |
| LRR | 4 | 7 | 78,811 |
| LRLL | 4 | 6 | 275,427 |
| LRRR | 4 | 7 | 1,494,143 |
| LLLRR | 4 | 6 | 15,992,263 |
| LLRRL | 4 | 6 | 11,254,554 |
| LLRRR | 4 | 7 | 9,311,525 |
| LRRLL | 4 | 6 | 7,625,903 |
| LRRRL | 4 | 6 | 9,962,028 |
| LLR (control) | 2 | 2 | 4 |
| LLLR (control) | 3 | 6 | 735 |

## Quantifiers and relation to memory age

Choose any of the four axis directions as positive x by rotating the board. If the ant and all initial nonzero cells are in x<j, it must produce a qualifying read in j≤x<j+W before first reaching x=j+W, should it get there. Both departures at this site occur at or after first reaching x=j. The intermediate motion may cross back into x<j. Given an initial upper bound B on x of the head and ink, reaching R≥B+1 therefore forces at least floor((R−B−1)/W) such reads at different sites, with pairwise disjoint intervals [s,t]. Take j=B+1+kW for successive k≥0. The [mixed-word no-trap theorem](https://github.com/lcww1/turmite-lean/blob/2f9e597075ba7234190c3e9b0aa0c8505f4b1632/studies/short-powers/Memory/NoTrap.lean) ensures the head is unbounded in some such direction. Every exact positive power inherits the result since reducing colours modulo the root length preserves the head trajectory and a nonzero root colour requires a nonzero power colour.

**Unbounded radius is equivalent to unbounded age** for these reads. A radius of m requires at least 4m moves since there must be at least 2m moves along one axis and equally many along the other. Conversely, a path segment staying in a square of N=(2r+1)² cells sees at most 4N n^N local configurations for an n-colour rule, counting position and heading. The exterior is fixed during this segment. Repeating a local configuration would trap the ant forever by determinism, impossible for a mixed word. Thus a radius bound yields a finite age bound, even if it is very large. This equivalence also holds when restricted to sufficiently late reads. First reads of initially painted cells make at most finitely many exceptions.

## Exhaustive argument

Translate j to zero and let r be one less than the claimed forced radius. Look at excursions in x≥0 starting on entry at (0,0) heading east and ending at the first exit at (−1,y) heading west. The y coordinate is shifted anew on each entry. The ant turns by the old colour, advances that colour modulo the word length and moves one unit.

1. After an exit retain a list of nonzero writes with positions relative to the exit height. All lie in 0≤x<r and |vertical offset|≤r. The blank list represents a fresh start. An actual omitted nonzero colour must have already seen the head go farther than r from it since its last write. This includes old paint in any number of disconnected components.
2. Let b be the signed height change to the next entry. Exterior moves start vertically and end horizontally. Their horizontal count is odd since their total horizontal displacement is +1. Their vertical count is equal, so b is odd. A nonzero write can be retained only within distance r of both exit and entry. For |b|>2r there are none. Enumerate both signs of each positive odd |b|<2r and filter by the entry position. Empty results give the same blank entry already tested. Ignoring the intermediate exterior motion may keep additional nonzero writes. Each retained colour is still exact because exterior moves do not write in the half-plane.
3. Within an excursion keep each nonzero colour until overwritten, marking it if the head ever goes farther than r from its site. A newly written nonzero colour begins unmarked. Stop the branch on reading a marked nonzero. On exit, discard marked cells and record the other nonzero colours. Every discarded nonzero would itself give the desired witness if queried again, before any possible overwrite. Resets to colour zero need no history.
4. Consequently any actual path agrees with the corresponding simulation through the arrival position of its first qualifying read, or as long as none occurs. A simulated stop can only occur at or after a real witness. All simulated states are finite colourings of the exit rectangle. Exhaust them from the blank list until no new states remain.

In the completed computations each simulated excursion either returned or stopped at a marked read. The greatest x reached, counting the stopping positions, is W−1. Thus first reaching depth W requires an earlier witness.

## Audit and limitations

The two C++17 implementations use complete keys with equality after hashing. [boxes.cpp](boxes.cpp) scans live tiles on each move, stores a dense exit rectangle and searches breadth first. [trails.cpp](trails.cpp) scans the actual path since a write on demand, uses a sparse key and searches depth first. The [boxes receipt](boxes.csv) and [trails receipt](trails.csv) agree on all seven fields per row, in order, word, tested r, states, simulated exits, simulated stops, maximum depth and latest departure clock queried relative to entry.

The nine research rows sum to 56,023,363 states, 263,192,680 simulated exits and 16,585,008 simulated stops per implementation. A guard failure invalidates a run. Both implementations permit 16 million states per case and their respective excursion limits are 4,096 and 1,024 moves. A separate attempt with LRL and r=4 exhausted the state budget. No conclusion is drawn at that radius. This is a computer-assisted argument without a Lean kernel check of the search.

Run the first command to check agreement and the sharp control trajectories, the second to rebuild and run the control searches, or the third for all cases sequentially.

```sh
python3 -B verify.py
python3 -B verify.py --controls
python3 -B verify.py --full
```

For the two controls started on blank heading east, [verify.py](verify.py) checks translated blocks beginning at move 1,000 of lengths 18 and 52 with displacements (−1,1) and (−2,2). On every forward ray of block departure sites it checks that colour and nonzero age at the start agree with the translated values at the end. Beyond the tested range the rays are wholly outside both finite supports. Together with the heading this repeats the entire block and its nonzero ages by induction. Each such age is at most the block length, and the preceding block of positions translates to the checked block. Hence the intervening paths also repeat, with maximum radii exactly 2 and 3 respectively. These sharp controls provide no upper bounds for the nine other words.
