# Deep reads in a single gap

The [subsequent offset-five search](../beyond/) removes the three-entrance option for the required read. The offset-four calculation below also covers additional reads and bounds the overlap of longer writes.

**Every gap reaching offset six must use old paint at offset four or farther east during that gap.** Such a write can have crossed at most **three** last entrances. At least one occurs in every two consecutive gaps. Of the six possible ways to supply these reads, five require use within one or two entrances. The only three-entrance case needs a write at offset seven, exactly three gaps earlier.

Assume the [radius-seven setting](../../../) for LRL, with finite initial paint and all sufficiently late nonzero returns staying within seven in maximum norm. Take the principal drift axis east and use sufficiently late gaps. For an exact power of LRL, count nonzero colours after projection modulo three. This is a necessary condition for a hypothetical translating tail. Its existence remains open.

## Which earlier writes can feed a deep read?

Use tᵢ for the last eastward arrival into column i. Gap i contains departure clocks tᵢ through tᵢ₊₁−1. Its peak Hᵢ is the largest offset x−i reached there. A useful write supplies a nonzero first visit to its site in a later gap. For a read in column x, write x−q for the gap of its preceding write and x−f for the gap of the read. By the [lifetime argument](../../), 0 ≤ f < q ≤ 7, and the write crosses exactly q−f entrances. In particular f is the offset **at consumption**, and q is the offset at the earlier write.

Count N(q,f) such writes over a period advancing D columns. The six possibilities with f ≥ 4 are

| Lifetime | Pairs (q,f) | Total |
|---|---|---|
| 1 | (5,4), (6,5), (7,6) | V₁ |
| 2 | (6,4), (7,5) | V₂ |
| 3 | (7,4) | V₃ |

The [paired tests](#checking-the-peak-condition) below exclude Hᵢ ≥ 6 with every nonzero first contact in that gap restricted to offsets 0 through 3. These contacts use earlier departures because the initial head and seed were west of the cut. Any such earlier nonzero paint read for the first time in this gap therefore counts as a useful write.

## Consequences for one, two and three entrances

Let A be the set of gap indices with Hᵢ ≥ 6 and J the subset with Hᵢ ≥ 7. Work cyclically modulo D by [translation of the last entrances](../../../#from-consumption-to-replacement). The [six-column condition](../../../../columns/) requires Hᵢ ≥ 6 or Hᵢ₋₁ ≥ 7. In particular two gaps outside A cannot be adjacent. Hence

    V₁ + V₂ + V₃ ≥ |A| ≥ ⌈D/2⌉.

For each i in A with i−3 outside J, a lifetime of three cannot supply its required deep read. Thus, with J+3 denoting a cyclic shift,

    V₁ + V₂ ≥ |A ∖ (J+3)| = #{i : Hᵢ = 6} + |(J+3) ∖ A|.

A second estimate uses the spacing of the D−|A| low gaps outside A. Any three consecutive gaps i, i+1, i+2 contain at most one low gap unless i and i+2 are both low. In that case i+3 belongs to A while i lies outside J, forcing a different read within two entrances for each such triple. Summing the low counts over the D triples gives 3(D−|A|) ≤ D + V₁ + V₂. Combining the two estimates gives

    V₁ + V₂ ≥ 2D − 3|A|,       4(V₁ + V₂) + 3V₃ ≥ 2D.

In particular, if V₁ + V₂ = 0 then A ⊆ J+3. Since J ⊆ A, equality of cardinalities forces A = J = J+3. Either all gaps reach offset seven, or D is divisible by three and precisely two residue classes modulo three reach seven while the other stays at most five. This follows since a shift by three has one or three orbits and low gaps cannot be adjacent. In this case **each gap reaching seven must supply a write at its offset seven to its third successor**, which consumes that write at offset four.

### Where a third successor must reach seven

Let B count just the writes among V₃ whose **consuming** gap also reaches seven. A separate bound distinguishes this subset.

    5(V₁ + V₂ + B) ≥ 2D.

Mark every gap in J and every gap consuming a write counted in V₁ or V₂. Each mark accounts for a distinct write in V₁, V₂ or B by the peak condition. Each unmarked gap outside A follows a mark in J. Each unmarked gap in A must use a (7,4) write from a mark in J three gaps earlier. Thus every gap lies zero, one or three places after a mark.

Read the marks on the periodically repeated line. The distance between successive marks is at most four. For a distance of at least three beginning at i, position i+2 can be covered only by a mark at i−1. Such distances therefore pair with distinct preceding distances of one. Each pair sums to at most five, and the unpaired distances are at most two. The mean distance is at most 5/2, so there are at least ⌈2D/5⌉ marks per period.

## Overlap constraints including four entrances

For one physical column x, consider the seven arrivals tₓ₋d for d = 0,…,6. Call d a slot. A useful write (q,f) in column x is active in exactly the slots f,…,q−1. All writes sharing a slot have distinct sites. Their rows differ pairwise by at most seven because the earlier of two first reads occurs within the excursion ending at the later read. Thus at most eight such writes share a slot.

If the writes share slots r−1 and r, they survive untouched through gap x−r. For 1 ≤ r ≤ 6 and x−r in A, this gap reaches column x and takes a vertical step there before returning to its starting column. Both rows of the step are forbidden to the untouched writes. By the [vertical pair argument](../../#why-long-lived-writes-fall-short) at most six can remain. If the writes share r−1, r and r+1 for 1 ≤ r ≤ 5, they survive two full gaps. One belongs to A, so the same six-site bound always applies.

Sum over D consecutive columns in the translating regime. The same counts apply whether grouped by the read gap or by column, since shifting the gap by D shifts x by D and preserves the pair (q,f). Thus

    Σ N(q,f) over q ≥ r+1, f ≤ r−1    ≤ 8D − 2|A| ≤ 7D   (r = 1,…,6)
    Σ N(q,f) over q ≥ r+2, f ≤ r−1    ≤ 6D               (r = 1,…,5).

Every first sum omits at least ⌈D/13⌉ useful writes by [13U ≥ 92D](../../../). For r = 3 the second sum includes every lifetime of five or more, the four-entrance pairs (5,1) and (6,2), and the three-entrance pair (5,2). At least ⌈14D/13⌉ useful writes must lie **outside that larger set**.

Write Lₖ for the total number of useful writes lasting k entrances. Each interval of length k contains exactly max(0,k−2) triples. Every interval of length at least three meets slot 2 or 4, and every one of length at least five meets both. Therefore

    L₃ + 2L₄ + 3L₅ + 4L₆ + 5L₇ ≤ 30D,
    L₃ + L₄ + 2(L₅ + L₆ + L₇) ≤ 16D.

There is also a local restriction. In column x let K count writes lasting at least four. They share slot 3, so K ≤ 8. If x−4 belongs to A, at least K−6 of them must be (4,0), since all others share slots 3 and 4. If x−3 belongs to A, at least K−6 must be (7,3) by slots 2 and 3. At least one of these tests applies, and both apply when both gaps reach six.

## Checking the peak condition

The [two-stage method](../../../pressure/#exhaustion-and-replay) is used with a wider first-stage allowance. Translate tᵢ to clock zero, at (0,0) arriving from (−1,0). Before a proposed tᵢ₊₁, require x ≥ 0 and try all possible first colours consistent with the following conditions.

* A first query can be nonzero only at x ≤ 6, |y| ≤ 7 and within seven of every position from (−1,0) onwards. In this first stage also impose x < 4 for any such nonzero.
* At each site's first query, including a zero query, enforce the [entry parity equations](../../../../../six/). Unqueried colours are unspecified. Repeated queries use the actual colour from the most recent departure. Reject a known nonzero read after the head has left its radius-seven square.
* At **every** eastward arrival at x = 1 following a peak of at least six, branch before reading that site. The second stage requires x ≥ 1 and removes the x < 4 restriction on all still unqueried sites. Keep the entire earlier board, parity constraints and distance history. Continue the original first stage separately to allow a later final crossing.

An actual violating gap would survive up to its true second crossing and then continue indefinitely in the second stage. Both programs exhaust every branch by a west exit, stale nonzero or parity contradiction. Array and clock guards abort on contact. The searches are external to Lean.

[direct.cpp](direct.cpp) uses direction vectors, last visits to lines at distance eight and a reversible forest of parity potentials. [counter.cpp](counter.cpp) uses indexed headings, counts outward crossings and relabels linked lists of parity components. They agree on all [128 jobs](jobs.csv). Split the first seven nonzero initial colour choices across both stages, numbering them k from zero. At choice k the colour minus one is the XOR of bit k of the job, bit zero of x and bits zero and two of the clock. Zero remains available in every job. Count a shared node only in the job whose unused bits are zero. A contradictory nonzero parity constraint eliminates both colours, charged to the parent.

In total there are 28,323,919,775 first-stage queries, 307,497,150 proposed final crossings and 154,020,655,224 second-stage queries. The largest first-stage offset is 16. The final query clocks are at most 888 and 857 respectively, relative to their own stage starts. These are search counts. A branch can represent many initial colourings.

The CSV records the exclusive offset limit, required peak, split depth and job number. Next come first-stage queries, proposed crossings, second-stage queries, extra branches from colour choices, west exits, stale reads and parity conflicts. The final three columns give the maximum first-stage x, maximum first-stage clock and maximum relative second-stage clock. Each stage starts at clock zero. Across jobs, exits plus stale reads plus conflicts must equal one plus candidate crossings plus extra branches.

Use Python 3 and a C++17 compiler. The default checks the slot arithmetic, local height patterns and table, reproduces the earlier offset-limit-two control with and without splitting, and replays a small job twice. The full run repeats the entire search in both implementations. A selected range is half open.

    python3 -B verify.py
    python3 -B verify.py --full --jobs 4
    python3 -B verify.py --range 8 12 --jobs 2
