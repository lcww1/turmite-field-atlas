"""Inspect the first ordinary run within the post-contact trace at site 12."""

from broad import *
from race import events, initial, future, slot
import csv

D = [(0, 1), (1, 0), (0, -1), (-1, 0)]
clocks = [a[0] for a in A]


def check(t):
    x, y, h, w, p, n, b, r, z, j, m, l = cases[t]
    k = bisect_left(clocks, r)
    if k == len(A):
        return
    s, X, Y, H, N = A[k]
    if s - r >= 1024 or h != H:
        return
    u, v = [(X - x) * D[l % 4][0] + (Y - y) * D[l % 4][1] for l in (h, h + 1)]
    if (u, v) != (-4, 4):
        return
    g = bytearray(initial[t], "ascii")
    for _, i, lane, _, c in events[t]:
        ind = slot(i, lane)
        assert g[ind] == 48 + c
        g[ind] = 48 + (c + 1) % 7
    a, b, d = -4, 3, j
    for c in future[t][: s - r]:
        assert not (0 <= b - a <= 8 and max(a, b - 5) >= 0)
        d = (d + (1 if c in R else -1)) % 4
        a += D[d][1]
        b += D[d][0]
    assert (a, b, d) == (-4, 4, 0)

    def cap():
        return forecast("".join(g[i : i + 9].decode() for i in range(12, len(g), 11)))[
            0
        ]

    assert cap() == m
    cnt = Counter()
    for i in range(N - 1):
        ind = slot(i, 8)
        c = chr(g[ind])
        assert c in R
        if i < m:
            cnt[c] += 1
        g[ind] = 48 + (int(c) + 1) % 7
    return t, m, s - r, s, N, min(m, N - 1), cnt["2"], cnt["3"], cap()


if __name__ == "__main__":
    with open("competition.csv") as f:
        sel = [
            int(o["start"])
            for o in csv.DictReader(f)
            if o["outcome"] == "gain" and o["site"] == "12" and not o["reversed_start"]
        ]
    assert len(sel) == 24
    results = [row for t in sel if (row := check(t))]
    assert len(results) == 8 and all(a[1] == a[-1] and a[5] == a[6] for a in results)
    assert sum(a[6] for a in results) == 8447
    print(
        "Site 12 parallel runs",
        len(results),
        "shared departures",
        sum(a[6] for a in results),
        "length minus capacity",
        sorted(Counter(a[4] - a[1] for a in results).items()),
    )
    with open("parallel.csv", "w") as f:
        out = csv.writer(f, lineterminator="\n")
        out.writerow(
            "preparation capacity delay parallel_start parallel_length shared_sites old_2 old_3 capacity_after".split()
        )
        out.writerows(results)
