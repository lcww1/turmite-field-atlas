"""Test the closed forms at physical sample clocks, without stepping between them."""

from polygon import *
from pathlib import Path
import gzip, csv, bisect, math


def project(ex, requests):
    forms, blocks, fixed, added = prepare(ex)
    t, x, y, h = ex["first"]
    w = ex["word"]
    r = ex["north_in_frame"]
    starts = []
    for R, S, pts in blocks:
        starts.append(h)
        prior = h
        for _, _, a in pts:
            h = (h + (1 if w[a] == "R" else -1)) % 4
        if S:
            assert prior == h
    assert h == ex["first"][-1]

    def clock(n):
        return t + n * fixed + n * (n - 1) // 2 * added

    def one(time):
        n = bisect.bisect_right(range(10**8), time, key=clock) - 1
        assert 0 <= n and clock(n) <= time < clock(n + 1)
        offset = time - clock(n)
        for d, (R, S, pts) in zip(starts, blocks):
            span = (n if S else 1) * len(pts)
            if offset >= span:
                offset -= span
                continue
            j, k = divmod(offset, len(pts))
            x, y, c = pts[k]
            for _, _, a in pts[:k]:
                d = (d + (1 if w[a] == "R" else -1)) % 4
            p = combo(R, n - j, S or R, j)
            pos = (x + p[0], y + p[1])
            for _ in range(r):
                pos = rot(pos)
            return *pos, (d - r) % 4
        raise ValueError

    return [(time, one(time), requests[time]) for time in sorted(requests) if time >= t]


