"""Recreate the preregistration, then compute a fresh one at the last physical home."""

from weight import *


def thresholds(q, reference=False, band=34, extra=()):
    t, f = cuts(R, q)
    d = digitfield(f)
    s = build(d, reference, band, extra)
    if s["outside"] or s["failed"]:
        print("incomplete shell", s["outside"], s["failed"])
    need(not s["outside"], "unbounded upper search")
    costs, level, cost = calculate(d, s, 1000000)
    loops = []
    owner = {}
    for j, u in enumerate(s["loops"]):
        need(len(set(colour(z, d) for z in u)) == 1, "cycle")
        loops.append(
            dict(home=t, guard=j, seed=u[0], length=len(u), label=colour(u[0], d))
        )
        for p in u:
            owner[p] = j
    rows = []
    for p in s["ports"]:
        m = opposite(p)
        phase = 1 - colour(m, d)
        c = d[ix(p)]
        need(colour(p, d) == (phase + c) % 2, "bit")
        need(level(p) < 1000000 and costs[p] == level(p) + cost(p) - 1, "distance")
        rank = costs[p] + ((phase - t // 4 - costs[p]) % 2)
        rows.append(
            dict(
                home=t,
                guard=owner[m],
                x=p[0],
                y=p[1],
                h=p[2],
                digit=c,
                visits=cost(p),
                cycle=len(orbit(p, d)),
                first=level(p),
                rank=rank,
                phase=phase * 4,
                raw=costs[p],
                switch=(c + cost(p) - 1) % 10,
            )
        )
    print(
        "Home",
        t,
        "circuits",
        len(loops),
        "protected",
        len(s["guard"]),
        "sites",
        len(s["sites"]),
        "upper",
        len(s["allowed"]),
        "ports",
        len(rows),
        "least",
        min(r["raw"] for r in rows),
        min(r["rank"] for r in rows),
        "visits",
        sorted(Counter(r["visits"] for r in rows).items()),
    )
    print(
        "Closest",
        [
            (r["x"], r["y"], r["h"], r["digit"], r["rank"], r["phase"])
            for r in sorted(rows, key=lambda r: r["rank"])[:5]
        ],
    )
    if reference:
        actual = [
            r for r in read("report/reference/next-ports.csv") if int(r["home"]) == t
        ]
        need(len(rows) == len(actual) == 194, "ports")
        for r, a in zip(rows, actual):
            for k in (
                "home",
                "x",
                "y",
                "h",
                "digit",
                "visits",
                "cycle",
                "first",
                "rank",
                "phase",
            ):
                need(r[k] == int(a[k]), "precommit", r, k, a[k])
    return rows, loops


def check(live=False):
    q0 = list(scans())[0]
    initial, _ = thresholds(q0, True, 34, [(-45, 46, 3)])
    q = list(scans())[-1]
    rows, loops = thresholds(q)
    if not live:
        need(q["t"] == T1, "cutoff")
        save("initial-ports.csv", initial)
        save("next-ports.csv", rows)
        save("next-circuits.csv", loops)
        t, f = cuts(R, q)
        g = digitfield(f)
        for site in [CENTRE, KEY, (44, 4, 2), (44, 6, 2)]:
            print(
                "Site",
                site,
                "digit",
                g[ix(site)],
                "loop",
                len(orbit(site, g)),
                "phase",
                colour(site, g) * 4,
            )
        need(all(r["home"] == t for r in rows), "home")


if __name__ == "__main__":
    check("--live" in sys.argv)
