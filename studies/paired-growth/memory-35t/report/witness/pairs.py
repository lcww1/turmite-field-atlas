"""Rebuild all two-cell bounds from their local inequalities. No solver required."""

from functools import cache
from feeding import (
    HOME,
    P,
    ix,
    home,
    require,
    field,
    supplied,
    projection,
    crossing,
    EDITS,
    json,
)
from collections import Counter

EAST = (1, 0, 1)
SQUARE = [HOME, EAST, (1, -1, 2), (0, -1, 3)]


def left(d):
    return 1 <= d <= 4


def active(v):
    return left(v // 10) or left(v % 10)


def pair(f):
    return 10 * f[ix(0, 0)] + f[ix(1, 0)]


def options(v):
    h, e = divmod(v, 10)
    if not active(v):
        return {10 * ((h + 1) % 10) + (e + 1) % 10}
    return {
        10 * ((h + i) % 10) + (e + j) % 10
        for i in (1, 2)
        for j in (0, 1, 2)
        if (i != 2 or h % 2) and (j != 2 or e % 2) and (j <= i if left(h) else j >= 1)
    }


EDGES = [options(v) for v in range(100)]


@cache
def budget(v):
    return 0 if not active(v) else 1 + max(budget(w) for w in EDGES[v])


@cache
def age(v):
    return 1 + max(
        (age(w) for w in range(100) if active(w) and v in EDGES[w]), default=-1
    )


def credits():
    d = [0] * 100
    for _ in range(100):
        e = [
            max(0, max(d[w] for w in EDGES[v]) + 6 * active(v) - 5) for v in range(100)
        ]
        if e == d:
            return d
        d = e
    raise ValueError("no certificate")


CREDIT = credits()
FINAL = {55, 56, 57, 58, 59, 65, 75}


def test():
    require({v for v in range(100) if age(v) == 12} == FINAL)
    for v in range(100):
        require(budget(v) + age(v) <= 12 and CREDIT[v] <= 12)
        for w in EDGES[v]:
            require(6 * active(v) + CREDIT[w] <= 5 + CREDIT[v])
            if active(v):
                require(budget(w) < budget(v) and age(w) > age(v))
        if v in FINAL:
            require(not active(v) and all(not active(w) for w in EDGES[v]))


def replay(f):
    start = pair(f)
    rows = []
    for k in range(12):
        v = pair(f)
        path = home(f)
        w = pair(f)
        require(active(v) and len(path) > 4 and w in EDGES[v], k, v, w)
        require(age(v) == k and budget(v) == 12 - k)
        rows.append(path)
    final = pair(f)
    require(final in FINAL)
    # Count the guaranteed right squares until at least one digit turns left.
    delay = 0
    while not active(pair(f)):
        v = pair(f)
        q = home(f)
        require([z[:3] for z in q] == SQUARE and pair(f) in EDGES[v])
        delay += 1
    require(delay == 11 - max(divmod(final, 10)) >= 2)
    return rows, start, final, delay


def controlled():
    by_case = Counter()
    for g in [*range(65, 91), *range(130, 141)]:
        key = 65 if g in (65, 130) else 66 if g in (66, 131) else 76
        patch = (
            EDITS["12"]
            if key == 76
            else json.loads((P / f"case-{key}-12.json").read_text())
        )
        strip, want = supplied(g, 13)
        f = field(patch=patch, strip=strip)
        rows, start, final, delay = replay(f)
        for i, tr in enumerate(rows):
            a, b = crossing(tr)
            require(
                projection(tr) == want[i]
                and a == (-1 + 2 * (i // 6), 3, 0)
                and b[0] < 0,
                g,
                i,
            )
        require(want[12][0][:3] == (3, 3, 0))
        by_case[key, start, final, delay] += 1
        if g == key:
            z = bytearray(len(f))
            for x, y, c in json.loads((P / f"balanced-{g}-12.json").read_text()):
                z[ix(x, y)] = z[ix(x, -1 - y)] = c
            require(replay(z) == (rows, start, final, delay))
    require(sum(by_case.values()) == 37)
    return by_case


if __name__ == "__main__":
    test()
    print("Maximum consecutive trips longer than four moves", max(map(age, range(100))))
    print("Possible pairs immediately afterwards", sorted(FINAL))
    print(
        "Controlled cases by template, initial pair, final pair and forced squares",
        dict(controlled()),
    )
