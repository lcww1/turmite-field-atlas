from table import *
from bisect import bisect_left

A = [tuple(map(int, l[:5])) for l in rows("turns")]
by = defaultdict(list)
for t, x, y, h, n in A:
    by[x, y, h].append((t, n))


def follow(t):
    a = cases[t]
    r = a[7]
    v = by[tuple(a[:3])]
    i = bisect_left(v, (r, 0))
    return None if i >= len(v) else v[i]
