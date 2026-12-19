# Independent check of the LRL turnover bound

This is a finite, conditional test. Assume the late radius-seven cap, a translating tail with positive eastward displacement and the consecutive-height constraint in the [main argument](README.md). Write tᵢ for the final entrance into x ≥ i and Cᵢ for the number of distinct sites whose first read in [tᵢ, tᵢ₊₁) is nonzero. A later read of that same site in this interval adds nothing. Its first read in a new interval can count again, after a new write.

Suppose the mean of C over one translation period is at most a/b. Form the periodic increments b Cᵢ − a. Start just after a prefix of maximum sum in one cycle. Every prefix from there has sum at most zero, since a wrap adds a nonpositive full cycle. Translate that entrance to the eastward step from (−1,0) to (0,0), and set its arrival clock to zero. The search asks if such a prefix condition can persist.

## How the checker represents possible last crossings

At a query clock t in column x ≥ 0, let k be the minimum column of the **entire remaining path**, including the current position. It is unknown but belongs to {0,…,x}. If k is the true minimum, then the most recent eastward entrances into levels 0 through k are their last entrances. The walk has already completed intervals 0 through k−1 and is partway through interval k. This follows from unit moves and the future visit to k.

[chrono.cpp](chrono.cpp) stores one record for each possible k. Its entrance clock is the most recent crossing of level k. The stored high is the greatest offset east of k since that crossing. It also stores the high of the interval immediately before that crossing, under this candidate's assumption. The very first preceding high is set to seven, imposing no condition involving unobserved history.

After processing a departure the allowance for k, provided previous tests have passed, is

    a (k + 1) − b (sum of charges in completed intervals + charges so far in k).

The record also has to remember a failed earlier test. A negative allowance is enough to do that, as a disqualified record can never issue credit to a child. On the true path a partial interval cannot have spent more than the corresponding complete interval.

* The checker keeps each site's last departure clock plus one, using zero before the first query. A nonzero read costs b precisely for the records whose entrance clock is at least that stored value. The current interval's high is then available for each candidate.
* An east step from x to x + 1 opens a new candidate at x + 1, leaving lower candidates in place. To inherit credit, the candidate for x must have nonnegative allowance and the two just completed highs must satisfy Hₓ₋₁ ≥ 7 or Hₓ ≥ 6. The new allowance is the inherited amount plus a. If either test fails, the new record starts negative.
* A west step discards the highest record. Any later eastward entry into that level creates a replacement. A vertical step keeps the same set of levels.

The test prunes on cost or height only when **every** candidate is negative after the charge. At that point even the true suffix minimum would fail. The argument works at each query independently. It needs no prediction of which local high will become permanent.

## A bound on every block of crossings

Write M for the largest queried x in the tree for integer allowance a. The same exhaustion gives more than an exclusion of a particular mean. Start at **any** sufficiently late final entrance, without rotating the period. Follow its true path as long as the checker allows. An exit west, stale nonzero read or inconsistent entry parity is impossible under the hypotheses. At the first rejection the candidate with the true suffix minimum k must therefore have a deficit, perhaps one inherited from a completed prefix. The height tests pass for the actual final entrances. If the deficit concerns an unfinished interval, completing it only adds charges. Consequently some q with 1 ≤ q ≤ k + 1 has a sum of at least a q + 1 in the first q intervals.

If k ≥ 2, both intervals k−2 and k−1 are complete before this query. Their height condition implies a visit to at least k + 5, since

    (k − 2) + 7 = (k − 1) + 6 = k + 5.

That earlier departure contributes to M. Thus q ≤ M − 4. For k = 0 or 1 the bound q ≤ 2 suffices. Put Q = max(2, M − 4). In particular, **every** sufficiently late block of Q consecutive intervals contains one with at least a + 1 charges. The prefix conclusion is stronger because it requires the total gain even if some of the earlier intervals had very few charges.

Concatenate these prefixes, applying the same test again at their endpoints. Each complete block of q ≤ Q intervals contributes at least (a + 1/Q) q. For a finite window of length n the leftover suffix has fewer than Q intervals, so the whole window contributes at least (a + 1/Q) max(0, n − Q + 1). Taking arbitrarily long windows proves a lower bound a + 1/Q on the limiting inferior mean. In a periodic tail this applies to the exact period average.

## Two implementations and one partition

[turnover.cpp](turnover.cpp) maintains a stack of entrance records and tests completed prefixes against the possible current gap. It updates highs on returning west. The independent checker copies the array of allowances at each departure and updates every high directly. It also uses different representations for two checks shared with the earlier radius-seven work.

* The radius test in the independent checker reads the most recent departure clocks on the four lines offset by eight in x or y. A unit path leaves the square of radius seven exactly when it reaches one of these lines. For the initial, unseen colour the search also accounts for (−1,0), so only x ≤ 6 and |y| ≤ 7 can allow a nonzero first read. The primary checker counts outward crossings instead.
* On first query, the colour's occupancy bit fixes the exclusive-or of two opposite face labels at entry. The independent checker explicitly relabels the smaller connected component, joining two circular lists. The primary checker uses parent pointers. Both roll back changes after each branch. This constraint refers to occupancy **at the original entrance** even many intervals later.

At each possible three-way initial choice both checkers count two extra branches. For a split of s bits, the j-th nonzero initial choice, numbered from zero, is routed for j < s by

    job bit j = (colour − 1) XOR ((x XOR t XOR floor(t/4)) mod 2).

A zero choice consumes no bit. Both initial nonzero colours are thus covered, and every unsplit path belongs to the union of jobs. Shared events before all bits have been assigned are counted only in the job with unused bits zero. A query and its extra branches belong to the parent prefix. A parity or cost rejection belongs to the selected child. Maxima are local and aggregate by maximum. The identity

    1 + extra branches = west exits + radius stops + parity conflicts + budget stops

holds for the whole tree. It need not hold in an individual job. Budget stops include failures inherited from the consecutive-height test. The maximum initial nonzero count is taken at query entry, before deciding the current colour. It differs from the interval charges because later intervals also test cells already queried since the original crossing.

## Reproduction

Run from this directory with Python 3 and a C++17 compiler. The default command checks SHA-256 digests, coverage and all aggregate counts, then rebuilds both programs in a temporary directory. Each replays controls 2 through 4, another 16-job split of control 3 and jobs 546, 2338 and 1381 at 7 with the 13-gap guard enabled. The second command repeats every row, including the unsplit controls through 6. At 7 it uses the guard on every job. Set the worker count to fit the machine. A single worker is supported.

    python3 -B verify.py
    python3 -B verify.py --full --jobs 4

To compare a single job manually, the two executable interfaces use different positions for the worker count. These commands test job 546 with one worker and a half-open job range.

    c++ -O3 -std=c++17 -pthread turnover.cpp -o /tmp/lrl-turnover
    c++ -O3 -std=c++17 -pthread chrono.cpp -o /tmp/lrl-chrono
    /tmp/lrl-turnover 7 1 1 12 546 547
    /tmp/lrl-chrono 7 1 12 546 547 1

The programs report one row per job without a header. Sort numerically on field four for a multithreaded run. Both executables abort on exceeding a coordinate or clock guard. Such an abort leaves a computation incomplete and cannot certify an exclusion. The finite calculations are external to the Lean kernel.

## Shorter prefixes from the candidate test

The raw maximum depth 19 gives Q = 15 for allowance 7. A second pass checks a stronger statement at the same allowance. Compile with `-DAUDIT_LIMIT=13`. When a candidate k ≥ 13 has all earlier completed gaps within budget and satisfies their height constraints, entering that candidate's test aborts the audit. In `chrono.cpp` the guard runs before charging the current read and only if the allowance was still nonnegative. If the actual suffix minimum first becomes 13 with every prefix through 13 affordable, the new record at that entrance has nonnegative inherited credit. Its first query must pass the radius and parity tests on the true path. The guard would therefore trigger there.

Any such candidate would have reached x ≥ 18 by the preceding-height argument. It suffices to repeat the 134 jobs with maximum x at least 18. The maximum includes shared prefixes in **each** job, even when an event was counted elsewhere. The guarded runs must finish normally and reproduce the original rows. They imply that some q ≤ 13 has at least 7q + 1 charges at every sufficiently late start. Concatenation gives mean consumption at least 92/13.
