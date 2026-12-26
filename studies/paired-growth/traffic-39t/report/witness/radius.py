"""Check a last cut and a prefix of the OLD circuit, then verify the result."""

from chain import *
from itertools import groupby


def left(c):
    return 1 <= c <= 4


def explain(boards, rows, steps):
    byclock = {t: f for t, u, k, f in boards}
    goals = {name: p for name, p, _ in TARGETS}
    out = []
    for r in rows:
        if not r["failed"]:
            continue
        name, t = r["target"], r["home"]
        f = byclock[t]
        z = goals[name]
        path = ring(f, z)
        d = min(map(dist, path))
        n = next(j for j, p in enumerate(path) if dist(p) == d)
        e = f.copy()
        trip = home(e)
        finalcut = next(
            s for s in reversed(steps) if s["home"] == t and s["target"] == name
        )
        require(finalcut["event"] == "cut")
        cut = trip[finalcut["offset"]][:3]
        require(cut == r["last_cut"] and dist(cut) == r["last_cut_radius"])
        # Compare net turn changes only up to the first old minimum.
        changes = [
            (j, p)
            for j, p in enumerate(path[:n])
            if left(f[ix(*p[:2])]) != left(e[ix(*p[:2])])
        ]
        proof = "cut" if dist(cut) <= d else "prefix" if not changes else "open"
        # Score independently of the tests above.
        final = ring(e, z)
        m = min(map(dist, final))
        require(d == r["radius_before"] and m == r["radius_after"])
        require(proof == "open" or m <= d)
        require(changes or final[: n + 1] == path[: n + 1])
        out.append(
            dict(
                target=name,
                home=t,
                moves=len(trip),
                before=d,
                nearest=path[n],
                prefix=n,
                cut=cut,
                cut_radius=dist(cut),
                changed=len(changes),
                first_change=changes[0][1] if changes else "",
                certificate=proof,
                after=m,
                delta=m - d,
                kept_nearest=int(path[n] in final),
            )
        )
    return out


def summary(results):
    rows = []
    for name, _, _ in TARGETS:
        for label, start, stop in [
            ("early", 0, 2 * 10**12),
            ("historical", 0, 23999999999988),
            ("new", 23999999999988, 25 * 10**12),
            ("combined", 0, 25 * 10**12),
        ]:
            a = [
                r for r in results if start <= r["home"] < stop and r["target"] == name
            ]
            q = Counter(r["certificate"] for r in a)
            row = dict(
                target=name,
                interval=label,
                failures=len(a),
                closer=sum(r["delta"] < 0 for r in a),
                same=sum(not r["delta"] for r in a),
                farther=sum(r["delta"] > 0 for r in a),
                cut=q["cut"],
                prefix=q["prefix"],
                open=q["open"],
            )
            rows.append(row)
            print(*row.values())
    return rows


def check(boards):
    results = explain(boards, *analyse(boards))
    return results, summary(results)


if __name__ == "__main__":
    check(list(frames()))
