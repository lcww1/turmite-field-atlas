"""Compare strip excursions, and enumerate interventions on copies, never on the walk."""

from shift import START, test
from feeding import *
from itertools import combinations


def turn(c):
    return "L" if 1 <= c <= 4 else "R"


def route(d, edits=()):
    f = d.copy()
    for x, y, c in edits:
        require(y >= 3)
        f[ix(x, y)] = c
    x, y, h = 1, 3, 0
    trace = []
    while y >= 3:
        k = ix(x, y)
        c = f[k]
        trace.append((x, y, h, c))
        f[k] = (c + 1) % 10
        h = (h + (-1 if turn(c) == "L" else 1)) % 4
        x += (h == 1) - (h == 3)
        y += (h == 0) - (h == 2)
        require(len(trace) < 40128)
    require((y, h) == (2, 2))
    return trace, x


def sources():
    f = field(START)
    for j in range(1, 34):
        d = f.copy()
        q = home(f)
        if j in (27, 28, 33):
            path, out = route(d)
            i = next(k for k, r in enumerate(q) if r[1:3] == (3, 0))
            require(
                path == q[i : i + len(path)] and q[i + len(path)][:3] == (out, 2, 2)
            )
            yield j, d, path, out


def hits(d, limit=2, patch=()):
    # The next modified cell must be on the present path for the edit to
    # make a difference. Enumerate all alternative initial digits there,
    # including changes whose first turn stays the same.
    tr, x = route(d, patch)
    if x == -4:
        yield patch, tr
        return
    if len(patch) == limit:
        return
    already = {(x, y) for x, y, c in patch}
    for x, y in sorted({r[:2] for r in tr} - already):
        for c in range(10):
            if c != d[ix(x, y)]:
                yield from hits(d, limit, patch + ((x, y, c),))


def assignment():
    # Fix the immediate strip crossing, irrespective of later returns to it.
    test()
    first, second, third = list(sources())
    x, y, z = [r[2] for r in (first, second, third)]

    def first_difference(a, b, what):
        return next(j for j, (u, v) in enumerate(zip(a, b)) if what(u) != what(v))

    require(len(x) == len(y) == 18 and len(z) == 10)
    for a, b, expected in [(x, y, (0, 3, 4)), (x, z, (0, 2, 3)), (y, z, (0, 2, 3))]:
        require(
            tuple(
                first_difference(a, b, what)
                for what in [lambda p: p[3], lambda p: turn(p[3]), lambda p: p[:2]]
            )
            == expected
        )
    require([p[:3] for p in x[9:]] == [p[:3] for p in y[9:]] and x[9][:3] == (-4, 5, 3))
    # Same cell at step eight, regardless of elapsed time or heading.
    f = field(START)
    history = []
    for j in range(1, 34):
        for k, (u, v, h, c) in enumerate(home(f)):
            if (u, v) == (0, 4):
                history.append((j, k, h, c))
    require(history == [(j, 8, 0, c) for c, j in enumerate([1, 2, 27, 28, 33], 1)])
    traces = []

    def trace(j, label, path, out):
        for i, (x, y, h, c) in enumerate(path):
            traces.append(
                dict(
                    trip=j,
                    case=label,
                    offset=i,
                    x=x,
                    y=y,
                    h=h,
                    read=c,
                    turn=turn(c),
                    landing=out,
                    moves=len(path),
                )
            )

    for j, d, a, out in (first, second, third):
        trace(j, "observed", a, out)
        p, b = route(d, [(0, 4, 5 if j != 33 else 4)])
        require((len(p), b) == ((74, 2) if j == 33 else (10, 2)))
        trace(j, "reverse turn at (0,4)", p, b)
    d = third[1]
    require(not list(hits(d, 1)))
    ways = list(hits(d, 2))
    require(len(ways) == len({frozenset(e) for e, tr in ways}) == 20)
    results = []
    for e, tr in ways:
        (x1, y1, c1), (x2, y2, c2) = e
        require((x1, y1) == (0, 4) and 1 <= c1 <= 4 and x2 == -5)
        require(
            (y2 == 4 and c2 in range(1, 5) and len(tr) == 14)
            or (y2 == 5 and c2 == 4 and len(tr) == 74)
        )
        results.append(
            dict(
                first=(x1, y1),
                old=5,
                new=c1,
                second=(x2, y2),
                other_old=7,
                other_new=c2,
                steps=len(tr),
            )
        )
        if c1 == 4 and c2 == 4:
            trace(33, "two changes via " + str((x2, y2)), tr, -4)
    return traces, results


def earlier():
    # A separate intervention on the board BEFORE the first shifted contact.
    # Both changed sites still turn the same way on trips 27 and 28.
    from balance import faults

    start = list(sources())[0][1]
    e = start.copy()
    for x, old, new in [(0, 3, 1), (-5, 5, 9), (-55, 1, 5)]:
        for y in (4, -5):
            require(e[ix(x, y)] == old)
            e[ix(x, y)] = new
    require(not any(faults(e)))
    for j in range(27, 34):
        a = home(start)
        b = home(e)
        require(not any(faults(e)))
        if j < 33:
            require([q[:3] for q in a] == [q[:3] for q in b])
        else:
            require(
                len(b) == 52
                and [q[0] for q in b if q[1:3] == (3, 0)] == [1]
                and [q[0] for q in b if q[1:3] == (2, 2)] == [-4]
            )
            require(
                [q[:3] for q in a[:9]] == [q[:3] for q in b[:9]]
                and a[9][:3] != b[9][:3]
            )


if __name__ == "__main__":
    traces, results = assignment()
    earlier()
    print("Matched all five reads, three natural crossings and three single reversals.")
    print(
        "Minimum repair uses two starting digits.",
        len(results),
        "assignments and two distinct pairs of sites.",
    )
