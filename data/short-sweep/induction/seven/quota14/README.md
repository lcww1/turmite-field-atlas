# At least fifteen sites reused after the last entrance

The [original quota test](../) excluded a continuation with at most eleven nonzero first reads. Increasing the allowance to fourteen still leaves **no quiet continuation that stays ahead forever**. At a sufficiently distant last crossing, at least fifteen distinct cells must read nonzero on first contact after entry. The fifteenth is required by relative clock 927 and before first reaching offset 20. For finite prefixes each deadline applies when the head stays ahead and quiet through the following arrival or the indicated depth, respectively.

The [two programs](qcolumns.cpp) implement the same three-colour quota tree as the [earlier check](../columns.cpp). The first uses coordinate clocks and XOR parent links. [The second](qepochs.cpp) uses crossing counters and explicit recolouring of equivalence classes. Even a first L must distinguish colours zero and two, which use different amounts of the allowance. Every site first queried outside the memory rectangle, or after any intervening position too far from it, must read zero. Every assigned initial colour must satisfy the entrance parity equations. See [the conservation argument](../../six/).

The [512 jobs](jobs.csv) encode the first nine nonzero choices, low bit first. There is no split on a zero choice. At decision number k, counted from zero, the chosen nonzero colour minus one is bit k of the job XOR the low bit of x XOR the low bit of n XOR bit two of n. Here n is the entry-relative query clock plus one. These fixed flips balance work across the jobs. For every partial history the two bit values still select exactly the two possible nonzero colours.

Shared prefixes belong to the job with zero unused bits. A conflict when selecting an occupied site removes both nonzero choices, since they impose the same equation. The owner of the parent counts that pair once. After the split all choices run normally. The maximum depth and clock include stopping positions. Both checkers matched every job.

| Queries counted once | Excess branches | Exits | Forbidden reads | Parity conflicts |
|---:|---:|---:|---:|---:|
| 245,250,367,466 | 21,485,549,174 | 1,863,654,432 | 510,615,819 | 19,111,278,924 |

The three terminal counts add up to the excess branches plus one. Every allowed three-colour choice contributes two excess branches. A guard abort invalidates a run. Neither implementation prunes on elapsed time. This result is an external finite computation.

Run `python3 -B verify.py` for a split control and one full job, `python3 -B verify.py --range 12 16 --jobs 2` for a half-open range or `python3 -B verify.py --full --jobs 4` for every job in both programs.
