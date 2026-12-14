# A cubic entrance time from blank

*Computer-assisted theorem for review · 13 December 2026*

Let k be an integer, n = 6k + 3 and K = n − 3. The cyclic rule `L^(n−4) RLLR` on background K becomes `LLR L^(n−4) R` on background zero. Its right turns occur exactly at prior departure counts congruent to 2 or −1 modulo n. Take a north-facing head at (0,0), with east and north positive.

**For every k ≥ 9, the first arrival at y = 10 takes**

**T₁₀ = 48k³ + 120k² + 264k + 2,184 moves.**

There have been 16k² + 32k + 396 right turns. The head faces north at (−6,10). The visited box is [−11,10] × [−10,10] and the visited area is exactly 403 cells, including the current head. At that instant the raw departure counts everywhere outside [−7,6] × [−6,6] agree with those of the fourteen-letter east template at move 2,804. Both the head path and the visited set agree thereafter at equal elapsed times.

This is a statement about **one arithmetic progression in the east phase**. It places no restriction on the other phases or residues. The cubic clock describes the delay before entering the same growing square. Its leading coefficient in n is 2/9. The subsequent square has visited area asymptotic to one cell per six moves, for each fixed n.

## Direct boundary cases

The [small replays](small.csv) start from blank and record the first arrival at y = 10. They check the theorem directly for 9 ≤ k < 20. For 3 ≤ k ≤ 8 the pose, visited set and entire exterior raw board are still identical at this arrival. The delays relative to the cubic are 256, 88, 76, 36, 24 and 24 moves in increasing order of k. Thus k = 8 already rules out continuing the formula one step backwards. At k = 2 the area is 455 and 210 exterior sites disagree with the template.

The rest of the entrance proof applies to **every k ≥ 20**, with no maximum word length. It uses integer arithmetic and the explicit [schedule](schedule.json). The [searcher](search.py) proposed the schedule by inspecting a few small examples. The [verifier](check.py) and [separate audit](audit.py) check it without assuming any generalisation from those examples.

## Encoding the walk

Each packet lists the numbers of left turns before successive right turns. A packet of entries L₁,…,Lₛ represents L₁ left turns and one right turn, then L₂ left turns and one right turn, and so on. Each integer triple [c,a,b] means the affine expression c + au + bv, for independent nonnegative integer parameters u and v. The schedule stores each group as a repetition count and one packet. A final `tail` gives additional left turns on the last copy in a list. Both finishing lists have one such turn and all other lists have zero. Every packet begins at the origin facing north. Each copy returns to that pose except the final copy of a finishing list, which ends at (−6,10) facing north.

To check one run of L left turns followed by a right turn, write L = 4q + j with 0 ≤ j < 4. The verifier checks that the coefficients of u and v are multiples of four and that L is nonnegative for all u,v. Thus j is constant. Four left turns would take the head around a unit square and restore its pose. Label the four departure sites of that loop z₀,…,z₃ in order. Site zᵢ must make q + [i < j] left turns, then only zⱼ makes a right turn. The right turn takes place at zⱼ with the heading after j left turns. For the final left-only tail, omit the last right turn and end at zⱼ without taking another step.

This accounting gives the sites, entrance headings, turn order and exact number of departures at each site even for a very large q. It still requires a check that the stored colours actually prescribe every turn.

## The five lists and their joins

Use j now as a stage index, from 20 to k inclusive. For j = 20 + e + 2u with e ∈ {0,1}, the schedule's `anchor0` or `anchor1` gives the board modulo n at the stage entrance. In these tables a row [x,y,c,a,b] prescribes the representative c + au + b(k−j) at site (x,y). Any omitted site has representative zero. Matching two representatives means proving their difference is an **integer multiple of the current n**, which varies with the parameters.

| List | Domain and parameters | Start and end conditions | Groups | Site checks |
|---|---|---|---:|---:|
| `start` | k = 20 + u | Blank to stage 20 with anchor parameters (0,u) | 251 | 9,707 |
| `step0` | j = 20 + 2u, k = j + 1 + v | Even anchor (u,v+1) to odd (u,v) | 19 | 699 |
| `step1` | j = 21 + 2u, k = j + 1 + v | Odd anchor (u,v+1) to even (u+1,v) | 18 | 667 |
| `end0` | j = k = 20 + 2u | Even anchor (u,0) to y = 10 | 11 | 1,269 |
| `end1` | j = k = 21 + 2u | Odd anchor (u,0) to y = 10 | 11 | 1,269 |

The start and both finishing lists have no dependence on v. The parameterisation covers all transitions including the last transition at v = 0. It also covers k = 20, when the start is followed directly by `end0`. The anchor tables impose no claim about equality of the raw departure counts inside the old core.

## Why the finite checks cover every length

There are 310 groups and 3,642 right-turn entries if each group is read once. The 13,611 checks count affected site and run pairs in those copies, including the final left-only tails. No loops are simulated at a large numerical cutoff.

**The stored affine coefficients.** For an expression c + au + bv, checking c ≥ 0, a ≥ 0 and b ≥ 0 is equivalent to nonnegativity everywhere on the domain. Strict positivity over integers uses the same test with c ≥ 1. We apply these tests to each group multiplicity R ≥ 1, each left-turn length and all threshold inequalities below.

**Repetitions.** For any group with more than one possible copy, the total increment at each affected site in a single packet has the form dn + s with integers d and s constant across that group's domain. This identity is checked coefficient by coefficient. The colour at the start of copy h can therefore be represented by its entrance count plus hs. The terms hdn are exact multiples of the target length. The representative after the whole group increases by Rs. No assumption of a common modulus across lengths is needed.

**Every old read.** For an affected site in a particular run, let C be its entry representative plus the increment from preceding runs in the packet and the hs adjustment. Suppose it must make l left turns and possibly one final right turn. Consecutive right-turn indices in the integer lift are …, dn − 1, dn + 2, (d+1)n − 1, …. The verifier chooses a consecutive pair P,Q from this sequence and checks

- P < C and C + l ≤ Q
- C + l = Q if a final right turn is required.

The first inequalities exclude any right turn on the l reads at C through C+l−1. The last equality forces the right turn on its specified read. These conditions apply even when a run ends with no left turns at that site. For fixed u,v each difference being checked is affine in h. It suffices to check h = 0 and h = R−1 using the **same** P,Q. Both substitutions leave affine expressions in u,v, so the coefficient checks apply. This proves the entire ordered packet, and restoring the pose and updating each representative proves all its copies by induction.

At a join, the difference from the next anchor is compared coefficient by coefficient with dn for a single integer d for that site. The initial state is blank. Induction through the grouped runs, then through the stage index, proves the complete motion to the endpoint.

## Raw counts and the first northern arrival

Let J = [−7,6] × [−6,6]. The start departs from exactly 82 sites inside J. Each step list uses only 36 sites from that initial set. Each finishing list uses 387 sites. These sets are checked by comparing the sites of positive count at u = v = 0 with all sites having a possibly positive gain. Nonnegativity of the count coefficients makes these lower and upper sets equal throughout each domain.

For either parity the union has exactly the same 402 departure sites as the independent fourteen-letter reference. No departure occurs above y = 9. Each earlier arrival would have to be a subsequent departure, so the terminal site is necessarily the **first** arrival at y = 10. The current head adds one site to the count.

All departures outside J occur in **unrepeated packets of the finishing list**. The checker tallies these increments as actual unwrapped integers. It verifies that all 220 nonzero exterior counts are constant in the parameters and equal the literal reference counts, with no other exterior departures. The remaining 182 departure sites fill J. This is stronger than the equality of colours needed for the physical walk. The independent audit checks the same equality against a separate 2,804-step literal simulation. No seed colours are reclassified as visits.

## Clock calculation

The duration of a group is R times the sum of its left-turn lengths and its number of right turns, with the tail counted only in a singleton final group. Its degree in u,v is at most two. The verifier checks the coefficient identities by equality at the six integer points with u + v ≤ 2. These determine a quadratic since first and second differences on the axes give all coefficients except uv, supplied by (1,1). The independent audit instead multiplies the coefficients explicitly.

| Portion | Moves | Right turns |
|---|---:|---:|
| Start | 960k² + 1,920k + 3,052 | 320k + 542 |
| Each step of either parity | 48k² + 96k + 144 | 16k + 24 |
| Finish of either parity | 24k² + 120k + 2,012 | 8k + 334 |

Adding the start, k−20 steps and the finish gives the stated cubic time and quadratic count of right turns. These are identities of the verified packet schedule.

## Why the next moves are determined

The [east template](../East.lean) uses the pose and required exterior labels at y = 10. Its two-lap block takes 980 moves and gains 176 visited sites. The 360-site dependency set stays outside J. There are 428 comparisons, and only raw indices 0 through 6 occur on subsequent departures. All words here have the same turns `LLRLLLL` on those indices. The [strip induction](../INDUCTION.md) supplies the complete common continuation. The two-lap block at index i adds 192i moves and 32i discoveries to the reference amounts. The first lap takes 454 + 96i moves and adds 82 + 16i sites.

At the first arrival at every y = h ≥ 10, with p = h mod 2, the formulas are

- Tₕ = T₁₀ + 24h² − 38h − 2,020 − 12p
- A(Tₕ) = 4h² + 3 − 2p
- The head faces north at (4 − h − 2p, h). The box is [−h−1,h] × [−h,h].

The formula also applies to 3 ≤ k ≤ 8 with their measured T₁₀. The limiting visited area per move is 1/6 and the box fill tends to one.

## Verification boundary

The unbounded integer-affine proof is computer-assisted. The Lean kernel verifies the reference dynamics from the prepared exterior and the repeated joins. It does not check the cubic approach from blank or the visited-area accounting. The two integer checkers share the proposed schedule. Their independent tests use different coordinate representations and different arithmetic criteria. The audit excludes each residue by checking equality of integer quotients at the endpoints of the occupied range.

[Stress checks](stress.csv) give 52 endpoint comparisons at two heights for 26 lengths. The event-based engine traverses maximal left-turn runs on the physical blank board. The ordinary one-move engine also reproduces all raw counts at 26 of these endpoints. At k = 2,000 the event replay reaches y = 67 at 384,480,633,342 moves. These are additional checks and do not supply the universal quantifier. The tests also reject six intentionally damaged schedules and accept a change of representative by precisely n at one anchor site.
