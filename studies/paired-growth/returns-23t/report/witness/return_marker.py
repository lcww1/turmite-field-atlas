"""Reconstruct the near miss, four squares, two short trips and two visits."""

from splice import boards, check, route, MARK, HOME, home, require, ix
from marker import events
from balance import faults

PREP = 22765673076564
T = 22767009205936
START = T - 276


def rewind(t, d):
    p = HOME
    f = d.copy()
    for j in range(1, 40129):
        x, y, h = p
        x -= (h == 1) - (h == 3)
        y -= (h == 0) - (h == 2)
        k = ix(x, y)
        c = f[k] = (f[k] - 1) % 10
        p = x, y, (h + (1 if 1 <= c <= 4 else -1)) % 4
        if p == HOME:
            return t - j, f
    raise ValueError("missing home")


def prior():
    f = dict(boards("guard-clocks"))[T]
    t = T
    for _ in range(7):
        t, f = rewind(t, f)
    require(t == START)
    return t, f


def delay(d):
    f = d.copy()
    for y in [6, -7]:
        for x in (42, -49):
            f[ix(x, y)] = (f[ix(x, y)] - 2) % 10
    require(not any(faults(f)))
    return f


def run():
    saved = dict(boards("guard-clocks"))
    a = saved[PREP].copy()
    b = delay(a)
    original = home(a)
    control = home(b)
    require(
        len(original) == 500 and [q[:3] for q in original] == [q[:3] for q in control]
    )
    require(
        [j for j, (p, q) in enumerate(zip(original, control)) if p != q] == [200, 299]
    )
    require(delay(a) == b)
    t, f = prior()
    for j, length in enumerate([236, 4, 4, 4, 4, 12, 12, 1196, 1060, 36]):
        if t in saved:
            require(f == saved[t])
        before = route(f)
        if 1 <= j <= 6:
            loop = route(f, MARK)
            require(len(loop) == 1196 and loop[965] == (1, 0, 3) and HOME not in loop)
            if j == 1:
                fixed = loop
            require(loop == fixed)
        shifts = events(f.copy())
        expected = {
            0: [(115, 8, 1, 1, 0, 168, 1284, 236), (234, 1, -1, 0, 4, 1200, 4, None)],
            6: [(5, 1, 0, 1, 0, 8, 1204, 232)],
            8: [(907, 44, -5, 3, 4, 1276, 424, None)],
        }
        require(shifts == expected.get(j, []), j, shifts)
        tr = home(f)
        require(len(tr) == length and before == [r[:3] for r in tr])
        hits = [(i, r[3]) for i, r in enumerate(tr) if r[:3] == MARK]
        require(hits == {7: [(232, 4)], 8: [(172, 5)]}.get(j, []))
        if j in (7, 8):
            k = 204 if j == 7 else 148
            require(tr[k] == (42, 6, 2, j - 6))
            if j == 7:
                require(sum(r[3] in (0, 4) for r in tr) == 216)
                require(tr[503] == (-44, 45, 3, 3))
        print(t, length, shifts, hits)
        t += length
    d = delay(saved[T])
    measured = home(saved[T].copy())
    for i in range(6):
        tr = home(d)
        if i == 0:
            require(len(tr) == 524 and tr[204] == (42, 6, 2, 9))
            require(tr[:204] == measured[:204] and tr[205][:2] != (measured[205][:2]))
            require(not any(r[:3] == MARK for r in tr))
        print(
            "Edited trip",
            i + 1,
            len(tr),
            [j for j, r in enumerate(tr) if r[:3] == MARK],
        )


if __name__ == "__main__":
    run()
