"""Lift the strip by one row and shift one column west to retain heading parity.
Only finite edited starts. This script checks existence, not minimality.
"""

from delayed import (
    supplied,
    setting,
    home,
    ix,
    projection,
    crossing,
    P,
    faults,
    require,
    json,
)
from collections import Counter


def load(key, n):
    f = bytearray(20064)
    for x, y, c in json.loads((P / f"lift-{key}-{n}.json").read_text()):
        require(y >= 0 and 0 < c < 10 and f[ix(x, y)] == 0)
        f[ix(x, y)] = f[ix(x, -1 - y)] = c
    return f


def test():
    totals = Counter()
    for g in [*range(65, 91), *range(130, 141)]:
        key, old = setting(g)
        n = 19
        f = load(key, n)
        strip, log = supplied(g, 13)
        require(any(faults(f)) == (key == 65))
        lengths = []
        for j in range(n):
            tr = home(f)
            require(len({r[:3] for r in tr}) == len(tr))
            seen = {}
            for x, y, h, c in tr:
                if (x, y) in seen:
                    before, heading = seen[x, y]
                    require(before % 2 == 1 and h == (heading ^ 2))
                else:
                    seen[x, y] = c, h
            ref = log[j] if j < 12 else log[12] if j == n - 1 else []
            obs = [(x + 1, y - 1, h, c) for x, y, h, c in projection(tr, 4)]
            require(obs == ref, "strip", g, j + 1)
            if ref:
                i = min(j, 12)
                first, end = crossing(tr, 4)
                extra = int((i == 5 and key == 65) or (i == 11 and key != 76))
                require(
                    first == (-2 + 2 * (i // 6), 4, 0)
                    and end == (-3 - 2 * (i // 6) - 2 * extra, 3, 2)
                )
            lengths.append(len(tr))
            if key == g:
                require(any(faults(f)) == (key == 65), g, j)
        require(all(v > 4 for v in lengths[:12]))
        require(lengths[12:18] == [4] * 6)
        totals[key, n, old] += 1
        if key == g:
            print(g, lengths)
    print("Translated groups (template, new trip, height-three bound)", totals)


if __name__ == "__main__":
    test()
