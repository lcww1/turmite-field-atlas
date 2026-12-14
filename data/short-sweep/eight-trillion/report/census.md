<section id="census">

<div class="kicker">03 &nbsp; / &nbsp; Slow growth and paired crossings</div>

## Two rare turns, 115 starting phases

Take the primitive cyclic words of lengths 11 and 12 containing two minority turns. Group them by the shorter circular separation g between those turns, with adjacent letters one place apart. At each length there are five families. The opposite pair at length 12 repeats a shorter word, so it is excluded. We completed the missing 69 starts and joined them to the earlier 46.

We measured the longer side s of the visited box. A direct finish is called slow here if log₁₀(s at 100 billion / s at 10 billion) is below 0.20. A period with verified translation takes precedence. The remaining direct finishes are labelled growing, including the known growing squares. The labels describe this particular time window.

CENSUSFIG

The totals are **61 slow, 43 growing and 11 verified highways**. Of 52 previously unresolved starts in the new group, 29 were slow and 23 were growing. The other 17 repeated seven known highways and ten growing squares. All twelve phases at length 12 and gap two were slow. Moving the threshold to 0.15 or 0.225 leaves all 115 labels unchanged.

Three families contain both slow and growing direct finishes. When we restrict the comparison to walks that would have fitted the earlier 32,768-cell-wide board, just one mixed family remains. It has eleven letters and gap three. Its K = 3 phase grew from side 205 to 245 while K = 4 grew from 272 to 469.

### One cell breaks an apparently regular square

In a separate follow-up we traced these two phases through a trillion moves. On the K = 4 walk, 196 of the 197 side increases in the first comparison occurred in just **1,404,266 moves**, starting at move 31,375,401,322. From 100 billion to one trillion the contrast disappeared. K = 4 grew from 469 to just 474, while K = 3 grew from 245 to 270. Their new side slopes were 0.0046 and 0.0422 respectively. Both now fall in the slow band. The earlier labels remain in the census.

BURSTFIG

Write T(s) for the first clock at side s and Aₛ for the number of sites then visited. In 66 overlapping tests from side 333 through 406 we found exactly the same second differences. The time difference T(s + 8) − 2T(s + 4) + T(s) was 432 and the corresponding area difference was 36.

That area law **cannot continue indefinitely**. At sides 333 + 4j it predicts a quadratic with leading term 18j². The entire enclosing square can hold at most (333 + 4j)² cells, whose leading term is only 16j². By side 1,889 the formula would demand 132 more cells than the whole square contains.

The first observed timing discrepancy came much sooner. At side 404, three wrong read colours at (97, 33) all still produced the expected left turns. During the passage from side 406 to 407, a wrong read there finally changed a turn. Two small loops cost exactly eight moves. The timing difference became 440. By side 411 the area law had failed too.

DETOURFIG

One change on a copy of the board removed this detour. It did not preserve the later recurrence. Even an arbitrary prepared field could not sustain this particular projected read sequence. The first three projected departures from (149, −196) would need colours 7, 8 and 0 in that order. After 7 and 8 the next colour has to be 9. The blank example illustrates why the square proofs must control the colours that will be read again, even when the observed path still fits.

### A promising rule of thumb with a known exception

We compared the census with [Tim McNamara’s shorter-word data](https://github.com/timClicks/turmite-autoresearch/tree/9f933d66bcbdf405a81095a7c95a655773cf95b4/experiments/active/2026-11-survivor-slow-growers) and earlier atlas records. The rule “slow when n ≥ 4g − 1” agrees with 169 of 170 measured starts at lengths 5–12 that had only finite evidence in the pinned ledger. The exception is the eleven-letter K = 4 walk above. One additional finite record lacks a comparable endpoint. Across all 223 measured pairs, including prior exclusions, agreement drops to 217. We chose the boundary after inspecting the data, so these counts describe the sample used to find it.

### Do two changed cells predict the next crossing?

The [paired-growth study](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/) found a recurring way to grow the enclosing box. During a long wait the ant changes exactly two sites on the path it will need. Starting at odd side s with a corner offset d, the next crossing then takes **4s − 4d − 2 moves**. We checked the incoming pose, ordered turns, reads, field, wait departures and exact landing. Simply reaching the right spot on time can give a false positive.

We froze each rule’s last qualifying offset at ten billion moves. The 17 primary words were selected from known slow survivors beginning LRR. Their later side lengths were known, while the intermediate events were the test. We applied the same procedure separately to four additional eligible words from the new census.

| Evidence through 100 billion | Primary | Separate replication |
| --- | ---: | ---: |
| Early matches / completed crossings | 99 / 868 | 11 / 190 |
| Words with a frozen offset | 11 / 17 | 3 / 4 |
| Later crossings with no forecast | 83 | 22 |
| Correct at the frozen offset | 2 / 51 | 1 / 22 |
| Correct mechanism at another offset | 4 | 1 |

CROSSINGFIG

Both primary hits came from `LRRRRLLLLLL` at sides 69 and 71. They took exactly 246 and 254 moves. Four of the five words ending their early observations on a linked streak supplied no further completed crossing to test. The fifth supplied both hits. The other 49 scored predictions all missed. At the cutoff all 17 primary walks had an open wait. The replication had one crossing spanning the cutoff, outside the scored set.

The mechanism is real and the frozen offset was a poor general predictor in these panels. The strongest unresolved question is whether a **linked streak that gets another opportunity** tends to continue. The primary panel supplied just one such walk. The replication supplied no continuation.

</section>
