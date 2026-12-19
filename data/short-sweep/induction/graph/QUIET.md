# Exact quiet windows for LRL

A finite sequence of consecutive reads is quiet at r if every nonzero read obeys the following condition. Since the preceding departure from its site **within the window**, the head must have stayed within distance r of that site in the maximum norm. For a first read within the window use the window start as the beginning of the test. This convention also tests first reads of arbitrary initial paint.

The [computed maxima](quiet.csv) allow arbitrary initial colours. All the listed lengths are attained by finite seeds. The last column below gives a uniform witness interval for sufficiently late parts of any finitely painted walk, including blank.

| r | Longest quiet window | Every interval of this many reads forces radius ≥ r+1 |
|---:|---:|---:|
| 0 | 5 | 6 |
| 1 | 27 | 28 |
| 2 | 63 | 64 |
| 3 | 164 | 165 |
| 4 | 279 | 280 |

To pass to real nonzero returns, start past the last first visit to any initially painted site that is ever read. Each nonzero read then has a preceding departure, which may be earlier than the interval. A quiet failure is a real witness, since testing only the suffix of a trip cannot increase its radius. On blank this works from clock zero. The table makes no claim that the maximum gaps between actual witnesses are attained from blank.

## Why this is another decision procedure

Quiet words are closed under taking contiguous subwords. At the start of any quiet window, a site farther than r from the head cannot be read for the first time in the window with a nonzero colour. All such initial colours can be set to zero without changing the window. Only finitely many initial boards remain after putting the head at the origin facing north. Consequently arbitrary lengths of quiet windows at fixed r would give a single finite seed with an infinite quiet path. Conversely a path with all sufficiently late nonzero radii ≤ r is quiet on every interval beyond the threshold and any first reads of initial paint. Thus the existence of a maximum is equivalent to exclusion of the passing cycles in the [moving square](README.md).

## Exhaustion

Rotate and translate to start at the origin heading north. At each node in the search tree the turn string so far fixes the complete visited path. Possible initial phases at different sites are independent, since the read and quiet tests at each site depend only on its local phase and the fixed path. The choices for the next turn are therefore exactly those admitted by the current site's possible phases after filtering for the quiet condition. Updating the current phase by one modulo three and descending gives every continuation. A node with no permitted phase terminates its branch. The maximum depth counts reads already successfully performed.

[quiet.cpp](quiet.cpp) uses three-bit masks for the current phase. It scans the preceding positions back to the last departure, or to the start when there is none. Only phase zero can survive a visit outside the designated radius. Phase one gives R and leaves phase two. Phases zero and two give L and leave one and zero respectively. Assignment and path changes are rolled back on backtracking.

[axisquiet.cpp](axisquiet.cpp) uses a different representation and vector rotations. It recognises excessive distance on a first read from the extrema so far. Between visits to the same site the path exceeds the radius exactly when it hits at least one of the four coordinate lines at offsets ±(r+1). The checker tests their last visit clocks. The only unresolved phase following a first turn is the pair zero or one after an unrestricted first L. The second turn resolves it. The two programs agree on branch count, terminal count, maximum length and an attaining turn word. A guard overrun is an error.

The CSV columns are r, two-child nodes, terminal nodes, maximum length and an attaining word. The Python checker assigns an initial phase to each site by trying all three possibilities against all visits in the supplied word. It then replays the resulting finite seed. Use Python 3 and a C++17 compiler.

    python3 -B quiet.py --seeds
    python3 -B quiet.py --small
    python3 -B quiet.py --full

The first command displays initial nonzero cells as (x,y,colour). The second reruns both searches through radius three. The third reruns every row. These computations are independent of the moving-square graph enumeration and have no Lean kernel proof.
