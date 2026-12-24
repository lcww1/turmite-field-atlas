"""Small literal replays of both closures, a sustained route, and a near miss."""

from splice import boards, route, home, ix, require, CENTRE, MARK
from centre_controls import T


def check():
    old, hit = list(boards("prior-centre"))
    n, d = old
    require(len(home(d)) == 4 and n + 4 == hit[0] and d == hit[1])
    require(home(d)[172] == (*CENTRE, 5))
    cases = dict(boards("candidate"))
    for t, j, s, pose, length in [
        (22155414948784, 214, "35994", (42, 2, 2), 4),
        (22255353304204, 164, "38074", (42, 6, 2), 12),
    ]:
        d = cases[t].copy()
        tr = home(d.copy())
        require("".join(str(z[3]) for z in tr[j : j + 5]) == s)
        for x, y, h, c in tr[: j + 5]:
            k = ix(x, y)
            require(d[k] == c)
            d[k] = (c + 1) % 10
        require(len(route(d, pose)) == length)
        print("Close", t + j + 4, s, pose, length)
    first, second = list(boards("release"))
    t, d = first
    a = home(d)
    require(len(a) == 332 and d == second[1] and t + 332 == second[0])
    require(a[161] == (41, 2, 1, 0) and route(d)[136] == (42, 2, 2))
    b = home(d)
    require(len(b) == 284 and b[136] == (42, 2, 2, 0) and b[139] == (40, 1, 3, 4))
    require(len(route(d)) == 4 and (42, 2, 0) not in route(d))
    d = cases[T].copy()
    require(d == dict(boards("guard-clocks"))[T])
    tr = home(d)
    require(tr[156][:3] == (42, 2, 2) and tr[162] == (43, 1, 2, 0))
    require(
        "".join(str(z[3]) for z in tr[156:165]) == "117782052"
        and tr[165] == (41, 2, 3, 4)
    )
    require({CENTRE, MARK}.isdisjoint(r[:3] for r in tr))
    require(CENTRE not in route(d) and MARK not in route(d))
    print(
        "Released at",
        t + 161,
        "arrived at",
        t + 332 + 136,
        "first pass",
        T + 156,
        "centre cut",
        T + 165,
    )


if __name__ == "__main__":
    check()
