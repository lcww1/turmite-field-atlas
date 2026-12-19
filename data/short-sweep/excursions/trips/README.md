# Excursions measured in disjoint windows

[Explore the first nine trips](https://lcww1.github.io/turmite-field-atlas/studies/short-sweep/returns/) · [All 273 records](trips.csv)

A row gives two consecutive departures from the same site (x,y) at clocks a and b, with a nonzero read at b. The radius is the maximum of |X−x| and |Y−y| along the trip. The peak column gives one attaining clock. There may be ties. The return heading need not match the departure heading.

The first window contains departures 0 through 16,383 relative to each start. Subsequent windows end at successive powers of two, with 128 extra moves in the final one. For every row lo ≤ a < peak < b < hi. Each run has 21 disjoint windows, covering 17,179,869,312 moves. The last three columns give the head after reaching hi, with north, east, south, west numbered 0, 1, 2, 3. Coordinates are physical, with north increasing y.

| Word | Final blank window radius | Final continuation window radius | Age of that continuation read |
|---|---:|---:|---:|
| LRL | 6,459 | 37,155 | 1,739,739,388 |
| LRR | 4,767 | 38,988 | 1,483,046,536 |
| LRLL | 4,673 | 28,573 | 3,818,450,068 |
| LRRR | 4,110 | 25,392 | 3,596,495,824 |
| LLLRR | 57 | | |
| LLRRL | 59 | | |
| LLRRR | 67 | | |
| LRRLL | 61 | | |
| LRRRL | 59 | | |

For example, in the retained LRR continuation the ant left (−19,578, −3,679) at 10,015,584,050,703. It reached (19,410, 876) at 10,015,904,782,124 and first revisited the departure site at 10,017,067,097,239, reading colour 1. This is a finite witness conditional on the checkpoint. No extrapolation to unbounded radii follows.

## Two replay methods

[Search](radius.cpp) keeps the previous departure time at each site and the last visit to each x and y level. With best radius r, a new record requires visiting one of x±(r+1), y±(r+1) strictly between a and b. A unit path cannot skip a level. Climb each successful direction until the first missing level. Thus the first program finds the exact maximum over qualifying trips contained in each window. The early age filter is conservative since reaching distance r+1 and coming back takes at least 2(r+1) steps.

[Direct replay](replay.cpp) uses a separate row-based tape, vector rotations and no last-visit table. It checks every intervening move for the reported trip, including absence of an earlier visit, peak attainment, radius, colour and terminal pose. Both programs completed all 13 runs. The direct replay verifies the witnesses themselves. Maximality uses the first algorithm. Golly 5.0 RuleLoader and pinned TurmiteCore additionally agreed with a sparse replay on the complete physical states at departure, peak and return in the first window for each blank word. Those 27 endpoints measure neither visited history nor the intervening first-return condition.

## Run

```sh
python3 -B verify.py
python3 -B verify.py --bits 22
python3 -B verify.py --bits 34
python3 -B verify.py --bits 34 --streams /path/to/first-access-streams
```

The first command checks the file structure, geometry and [published endpoints](../../short-powers/summary.csv). The next two reproduce the blank runs to the indicated clocks using both programs. The last also requires the four historical first-access streams, checked against the [SHA-256 receipts](../../short-powers/streams.sha256) and [checkpoint poses](../../short-powers/checkpoints.csv). The streams are external to this checkout. See [format and provenance](../../short-powers/). The small public suffix files there begin much later and cannot replace the full streams. Allow substantial time for full runs and about 12 GB of free memory for one continuation.
