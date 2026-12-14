"""Direct controls for the first divergence and the 52-site plateau in both phases."""

from collections import Counter
from pathlib import Path
from certify import cyclic
from replay import VECTORS
from catalogue import put
import sys

if not __debug__:
    raise RuntimeError("assertions required")


def one(n, p):
    w = cyclic(n, p + 1)
    assert [i for i, c in enumerate(w) if c == "R"] == [p, n - 3 + p]
    x = y = d = t = rs = 0
    a = Counter()
    first = 4 * n + 32 * p
    entry = 8 * n + 80 + 72 * p
    cycles, r = divmod(n - p - 12, 3)
    limit = entry + cycles * (4 * n + 36)
    stop = limit + 4 * n + 9 + 4 * r
    # The first five runs last 18+12+1+12+(4n−34) moves.
    recorded = None
    while True:
        v = a[x, y]
        if t < first:
            assert v < n - 3 + p
        elif t == first:
            assert (x, y, d, v) == (0, 0, 0, n - 3 + p)
            if n < p + 12:
                return (n, p, first, "", "", "", "", "")
        if entry <= t <= limit and (t - entry) % (4 * n + 36) == 0:
            j = (t - entry) // (4 * n + 36)
            assert (x, y, d, rs, len(a)) == (0, 0, 0, 48 + 8 * j, 52)
            assert all(
                a[i, jj] == (2 + j) * n + p + 1 + 8 * i
                for i in (-1, 0)
                for jj in (-1, 0)
            )
            if j == 0:
                recorded = a.copy()
            for i in range(-2, 2):
                for jj in range(-2, 2):
                    if i in (-1, 0) and jj in (-1, 0):
                        continue
                    assert (
                        a[i, jj] == recorded[i, jj] + 3 * j
                        and p + 1 <= recorded[i, jj] <= 2 * p + 9
                    )
        if t == stop:
            assert (x, y, d, v, rs, len(a)) == (
                1,
                0,
                1,
                n + p - 3,
                48 + 8 * cycles + 5,
                52,
            )
        turn = w[v % n] == "R"
        if turn:
            rs += 1
        a[x, y] += 1
        d = (d + (1 if turn else -1)) % 4
        x += VECTORS[d][0]
        y += VECTORS[d][1]
        if t == stop:
            assert (x, y, d) == (1, -1, 2)
            return (n, p, first, entry, cycles, limit, stop, stop + 1)
        t += 1


if __name__ == "__main__":
    values = [
        one(n, p)
        for n in tuple(range(8, 65)) + (99, 100, 127, 128, 255, 256, 511)
        for p in (1, 2)
    ]
    put(
        Path(sys.argv[1]),
        "plateau.csv",
        "n p first_read T0 repeats after_repeats break_read break_arrival",
        values,
    )
    print(
        "Direct first divergence controls",
        len(values),
        "plateau exits",
        sum(int(r[-1] != "") for r in values),
    )
