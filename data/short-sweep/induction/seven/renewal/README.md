# Can successive LRL crossings keep supplying fifteen sites?

**Still open.** A walk that maintains exactly fifteen active sites cannot get by replacing seven or fewer at each crossing. In every **13 consecutive gaps** at least one must replace **eight or more**. This rules out carrying eight writes intact at every transition, even if their identities change. The argument allows the walk to renew more sites, or to maintain a larger active set.

These are necessary conditions for a finite-seed LRL walk whose sufficiently late nonzero reads all have return radius at most seven. Radius means the greatest maximum-norm distance from the site between consecutive departures there. The [earlier argument](../) forces a translating tail. Rotate a direction of greatest drift to the east and let D > 0 be the advance per period P. For a power such as LRLLRL apply the tests to colours reduced modulo three. All counts below concern the projected walk.

## Which writes count?

Let tᵢ be the **arrival** at the last eastward crossing from column i−1 to i. Gap i consists of departure clocks tᵢ through tᵢ₊₁−1. Use sufficiently distant crossings, beyond the initial head and the finite paint present when the cap starts.

| Count | Meaning |
|---|---|
| Sᵢ | Sites with nonzero paint at tᵢ which the ant will actually visit at or after tᵢ. Call these active. |
| Cᵢ | Active sites at tᵢ visited during gap i. Only the first read in this gap counts. |
| Bᵢ | Sites written in gap i that are active at tᵢ₊₁. Only the last write in this gap counts. |

Untouched sites keep their paint and have the same future visits at both ends. A site may count towards both Cᵢ and Bᵢ, even if its colour changes. Consequently

    Sᵢ₊₁ = Sᵢ − Cᵢ + Bᵢ.

By [the earlier tests](../), 15 ≤ Sᵢ ≤ 56. Active sites occupy offsets 0 through 6, with at most eight per column by the pairwise diameter bound. Every active site at tᵢ₊₇ was written during those seven gaps. Otherwise its return trip would include the point in column i−1 just before tᵢ, at least eight columns away. The same observation forces all sites active at tᵢ to be used within those seven gaps.

## A bound starting at every last entrance

**For each sufficiently large i, some n from 1 through 13 satisfies**

    Cᵢ + … + Cᵢ₊ₙ₋₁ ≥ 7n + 1.

Here is how to test the opposite assumption without guessing the last crossing in advance.

1. Place this entrance at (0,0), heading east from (−1,0). Follow all possible LRL paths in x ≥ 0. At first contact try each entry colour consistent with the [boundary parity equations](../../six/) and the radius restriction. An unseen site outside the radius-seven square of any position since (−1,0) can only be zero. At a repeat the colour is determined. A known nonzero outside the radius restriction ends that branch.
2. At a departure in column x, the minimum future column g, including the departure, lies in 0 through x. If g is the actual minimum, the most recent entrances at levels 0 through g are final. The first g gaps have been completed and the next is in progress. For every candidate g, charge a nonzero read once in its gap if the preceding departure there predates the entrance. A return west invalidates higher tentative entrances.
3. For each pair of completed gaps j and j+1, one must have reached column j+7. Indeed, [six columns](../columns/) at entrance j+2 require a site at offset at least five. Its previous write must follow the head's visit to column j−1 just before entrance j. That write was in one of the two gaps.
4. Reject a candidate when a completed prefix of n gaps has cost above 7n, a completed pair fails the height test, or the partial cost through the current departure exceeds 7(g+1). Reject the branch only when **all** candidates fail. A partial bill can only increase on completion. The actual g passes the height tests, so a failure for that g implies a strict excess in a genuine prefix.

The [primary checker](turnover.cpp) keeps a stack of tentative entrances and restores the preceding peak on retreat. It counts outward crossings of lines at distance eight to detect lost paint. The [independent checker](chrono.cpp) maintains a separate remaining allowance for each possible future minimum, stores the last visits to offset lines and uses a different representation of parity components. [Implementation notes](PROFILE.md) describe the partition and the counting convention. Hitting an array or time guard aborts the computation.

### How far can a failed prefix extend?

The two searches agree on all [4,096 jobs](jobs.csv), including 320,839,833,474 queries counted once. The [summary](summary.csv) records the controls and all terminal cases. No queried offset exceeds 19. If g ≥ 2, the completed pair beginning at g−2 has already reached offset g+5. This alone gives n ≤ 15.

For the sharper bound, recheck the **134 jobs** reaching offset 18 or beyond. With `AUDIT_LIMIT=13` the checkers abort if they reach a candidate for gap 13 with the preceding 13 bills and height tests still valid. The guard runs before the next charge. Every other job has maximum offset at most 17, too small for such a candidate. Both guarded checks reproduce the same rows without an abort. If the real walk had afforded 13 complete gaps, it would pass every earlier test by prefix feasibility and reach precisely this candidate at tᵢ₊₁₃. This proves the 13-gap statement. See the [guard argument](PROFILE.md#shorter-prefixes-from-the-candidate-test).

## From consumption to replacement

* **Exactly fifteen.** For any 13 consecutive gaps starting and ending each gap with 15 active sites, Bᵢ = Cᵢ throughout. Some gap supplies at least eight, so at most seven earlier writes survive it untouched. The eight-supply conclusion holds at any constant stock size. Even a starting stock of 15 alone suffices for the eight-supply conclusion, since the final stock cannot be smaller.
* **Varying stock.** Any run in which every Bᵢ ≤ 7 loses at least one active site per successive over-budget block of length at most 13. After the first seven gaps the stock is at most 49, since every remaining active write was supplied within those gaps. This gives an eight-supply gap in every 462 gaps. The [local column argument](pressure/) shortens this to **379 gaps**. At least one of the first two gaps reaches offset six. At most 36 sites survive that gap untouched. With at most seven supplies, the next stock is at most 43. A further 29 blocks of at most 13 gaps would bring it below 15.
* **Mean over a period.** The counts repeat after D gaps. The last entrances translate by the period displacement once the cuts lie beyond the transient. At a late first contact the previous departure, if any, is determined by the repeating path. For a given phase only finitely many earlier period offsets can reach its cell because of the nonzero drift. The transient paint is eventually behind the cut. The old colour is then fixed by the number of preceding departures modulo three. Thus C repeats, and so does S by matching the finite set of sites used after each entrance. The balance equation gives ΣB = ΣC over a period. Rotate the periodic C sequence at a maximum of the centred cumulative sum. Every prefix there has average at most the period mean, while one such prefix costs at least 7n+1. Hence

      13 Σ Bᵢ = 13 Σ Cᵢ ≥ 92 D.

  In particular, every period advancing D columns must supply at least **7D + ⌈D/13⌉** useful writes. One site can contribute in multiple gaps only through multiple writes.

The [local offset tests](pressure/) additionally constrain which columns supply those writes. The [earlier excursions](slab/) force at least 20 exits across each fresh cut, giving **P ≥ 82D**, and constrain the nonzero reads connecting separate excursions. These counts can overlap and cannot simply be added to C.

## Verification and limits

The [Lean proofs](https://github.com/lcww1/turmite-lean/tree/1a33ff211901aa6b1bfc1f7285fb1ea393d6cc51/studies/radius-induction/#replacement-between-last-crossings) check the balance, seven-gap turnover, pair of peaks, prefix feasibility and the conversion to a period rate and finite replacement window. They take the relevant bounds as premises. The finite search, its coverage, the specific constants and the applications to translating paths are external arguments. No physical walk has been constructed at these limits.

Use Python 3 and a C++17 compiler. The default checks hashes, receipts, controls and selected jobs. The second command reruns both complete turnover searches. Run the other two to verify the additional studies.

    python3 -B verify.py
    python3 -B verify.py --full --jobs 4
    python3 -B pressure/verify.py --full
    python3 -B slab/verify.py --full --jobs 4

The outstanding question is whether **one history of actual LRL colours** can sustain the required rate and placement of writes indefinitely. Neither the count of active sites nor the new lower bound on their turnover supplies an upper bound on what that history can write.
