# The last 1,024 moves of an irregular crossing

[The 19-letter break](../README.md) · [Four input strips](parity.json) · [Test cases](test.csv) · [Recorded plan](plan.md)

Both open 21-letter walkers now have complete clock and position records through **eight billion moves**. At the previously untimed legs, the final 1,024 reads split into two sequences per rule. The parity of the distance on the departing edge selects the sequence exactly on this sample. The duration of the preceding excursion is still unknown in advance.

| Literal word | Untimed leg | Training legs | New legs | Exact final read strings | Area at 8 billion |
|---|---|---:|---:|---:|---:|
| `LLRLRRLLLRLLLLLLLLLRL` | west to east | 6,375 | 1,818 | 1,818 | 792,419,519 |
| `LLRLRRLLLRLLLLRRLLLRR` | north to west | 4,560 | 1,291 | 1,291 | 794,918,604 |

The direct simulation from blank reproduced every earlier edge in the [seven-billion archive](https://github.com/lcww1/turmite-field-atlas/tree/aba673f8d781bb1646cca7c53b756be6e2bac657/data/short-sweep/decisions/edges). It then matched all **10,619** new predictions for area, position and heading from the published table, including all **7,510** issued durations. [First extension](1-new.csv.gz) · [Second extension](2-new.csv.gz) · [Scoring log](score.log)

## What the test used

I fixed the 1,024-step capture length and residue groups before starting. The first leg is grouped by departing distance modulo 4, the second modulo 182. The training interval is arrival after four billion through seven billion and the held-out interval is after seven through eight billion. Both were collected in one run, with separate files. The [model](locked.json) was frozen before scoring the held-out data. The training extraction was repeated after file closure because a buffered stream was incomplete on the first attempt. This is a held-out score on the archived run. The parity simplification came afterwards.

The unrestricted common suffix has **length zero** for both words, so an empty-suffix match has no predictive value. Every fitted group instead reached the full 1,024-byte cap. The parity reduction reproduced all 3,183,616 new bytes including the distinction between virgin sites and old sites at colour zero. These are terminal segments conditioned on the next edge event. No advance arrival time is supplied.

## Local entry condition

Coordinates relative to the arrival site, north positive. Before the 1,024 steps, use the following pose with the first-read labels in [the four records](parity.json). Remaining sites are unconstrained for this finite passage. A zero is virgin. Byte 21 is previously visited and currently zero. [Direct verification](parity.py) checks every repeated read against the previous write, then checks the exact final pose.

| Word | Departing distance | Initial pose | Sites read | Virgin reads |
|---|---|---|---:|---:|
| First | even | (−442, 10) east | 932 | 1 |
| First | odd | (−430, 8) east | 910 | 0 |
| Second | even | (446, −10) west | 941 | 0 |
| Second | odd | (418, −12) west | 898 | 1 |

The next test should vary the suffix length and determine which part of the strip the previous edge regenerates. An all-time proof would also require a guarantee that the excursion reaches the strip with the correct heading and no earlier boundary event.

## Reproduction

In a fresh copy set `D` to the decisions tree, `tmp` to an empty scratch directory. This runs 16 billion physical steps. The output logs record the unbounded-lattice guard and checkpoints through the final poses. The simulation aborts on a grid-boundary hit.

~~~sh
clang++ -std=c++17 -O3 trace.cpp -o "$tmp/trace"
for w in LLRLRRLLLRLLLLLLLLLRL LLRLRRLLLRLLLLRRLLLRR
do
    mkdir -p "$tmp/$w"
    h=0
    if test "$w" = LLRLRRLLLRLLLLLLLLLRL
    then
        h=3
    fi
    "$tmp/trace" "$w" "$h" "$tmp/$w" 2>"$tmp/$w/timing"
done
python3 -B analyse.py "$tmp" "$D" fit
shasum -a 256 -c lock.sha256
python3 -B analyse.py "$tmp" "$D" score
python3 -B parity.py "$tmp"
~~~
