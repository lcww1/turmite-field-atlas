"""Compare every read and turn with the registered centre hypotheses."""

from splice import *

T = 22930523354260


def run():
    d = dict(boards("guard-clocks"))
    start = T - 396
    a = d[start].copy()
    p = home(a)
    require(len(p) == 396 and p[182] == (37, 3, 2, 0) and a == d[T])
    after = sum(r[3] in (0, 4) for r in p[183:])
    natural = home(a)
    require(
        len(natural) == 348
        and natural[134][:3] == (41, 3, 2)
        and natural[136][:3] == (42, 2, 2)
    )
    require(
        natural[144] == (*CENTRE, 6) and T % 8 == 4 and natural[149][:3] == (41, 2, 3)
    )
    require(CENTRE not in route(a))
    expected = "3388941760264"
    seen = "".join(str(r[-1]) for r in natural[136:149])
    require(seen == "3398941760204")
    rows = []
    for j, (wanted, got) in enumerate(zip(expected, seen)):

        def side(x):
            return "L" if 1 <= int(x) <= 4 else "R"

        require(side(got) == side(wanted))
        rows.append(
            dict(
                offset=j,
                clock=T + 136 + j,
                pose=natural[136 + j][:3],
                expected=wanted,
                observed=got,
                turn=side(got),
                equal=int(wanted == got),
            )
        )
    require([r["offset"] for r in rows if not r["equal"]] == [2, 11])
    print(
        "Centre",
        T + 144,
        "home offset 144, via (41,3,S) +10 and (42,2,S) +8",
        seen,
        after,
        "later switches on the approach",
    )
    return rows


if __name__ == "__main__":
    run()
