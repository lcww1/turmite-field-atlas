# Two connections return together

Liam Welsh (lcww1) · RLLLLRRRRR · Ryzen run from 50 trillion moves

Run `python3 -I replay.py` in this directory with Python 3.10 or newer. No additional packages are needed. The starting field contains 20,064 digits in order of increasing y from −76 through 75 and x from −55 through 76. North, east, south and west have codes 0 through 3. A departure at t changes the board at t + 1.

The natural trip starts at home at 50,007,077,461,200. Measure a route by the number of departures from home to a target pose when turns are frozen on the current board. The ant itself writes at every departure.

| Target | Opening offset | Initial distance | Cut offset | Return offset | Next physical read from home |
|---|---:|---:|---:|---:|---:|
| (36,4,N) | 182 | 156 | 187 | 189 | 160 |
| (38,1,E) | 186 | 167 | 187 | 189 | 171 |
| (37,3,N) | 189 | 158 | — | — | 158 |

The first two routes share a vulnerable exit. At offset 187 the walker reads 4 at (36,1,W) and both disappear. At 189 the read of 0 at (37,0,E) restores them, each four departures longer. The third row refers only to the opening at offset 189. The walker returns home at 50,007,077,461,580. It reads the three target poses at the indicated offsets in the following 348-move trip.

The complete first forecast block and its local pre-block digest are included. Each opening lists the stream, clock, opening pose, target pose, joined segment size, initial distance, remaining departures, shared departures, predicted first loss delay and pose, distance at return and next trip length. The forecasts cover first loss and the closing distances. The exact restoration clock was reconstructed afterwards. These three rows come from one trip, selected after inspection. They form one example. The timing evidence comes from the local run controller.

The [previous study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/home-return-50t/) gives the natural-trip proof and the motivation for this test. Thanks to Tim McNamara for the initial slow-grower census.
