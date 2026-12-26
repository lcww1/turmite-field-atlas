"""Price the first guard switch with and without compulsory short trips."""

from horizon import *
import sys

sys.path.insert(0, "report/witness")
import pairs


def steps(start, count):
    # Unconstrained two-cell transitions. Use a maximum over all allowed
    # histories to bound how many trips can add to the spatial potential.
    cur = {start: 0}
    for rank in range(count):
        yield max(cur.values())
        future = defaultdict(lambda: -1)
        for v, n in cur.items():
            for w in pairs.EDGES[v]:
                future[w] = max(future[w], n + int(pairs.active(v)))
        cur = future


def improve(q, ref=False, band=34, extra=()):
    home, d0 = cuts(R, q)
    f = digitfield(d0)
    s = build(f, ref, band, extra)
    old, _ = thresholds(q, ref, band, extra)
    costs, D, cost = calculate(f, s, 10**6, True)
    for pos in ((0, 0, 0), (0, 0, 2), (1, 0, 1), (1, 0, 3)):
        need(D(pos) == 0, "origin")
    v = pairs.pair(f)
    c = pairs.CREDIT[v]
    dynamic = list(steps(v, 500))
    need(all(6 * n <= 5 * j + c for j, n in enumerate(dynamic)), "rate")
    if ref:
        need(v == 37 and c == 2 and min(costs.values()) == 35, "credit")
    result = []
    for z in old:
        p = z["x"], z["y"], z["h"]
        raw = costs[p]
        need(raw == D(p) + cost(p) - 1, "port")
        linear = max(0, (raw * 6 - c + 4) // 5)

        def phase(i):
            return (home + 4 * i) % 8 == z["phase"]

        bound = max(z["rank"], linear)
        bound += int(not phase(bound))
        best = next(
            i for i, n in enumerate(dynamic) if i >= z["rank"] and n >= raw and phase(i)
        )
        need(best >= bound, "relaxation")
        if ref:
            need(best >= 43 and (best != 43 or p in ((40, 1, 1), (40, 2, 2), (46, 6, 2), (48, 8, 2), (48, 9, 1))), "first")
        result.append(
            dict(
                home=home,
                source=f"{v:02}",
                credit=c,
                pose=p,
                guard=z["guard"],
                initial=z["digit"],
                visits=z["visits"],
                phase=z["phase"],
                old=z["rank"],
                required=raw,
                linear=linear,
                with_phase=bound,
                dynamic=best,
                improvement=best - z["rank"],
            )
        )
    print(
        "Discounted",
        home,
        v,
        c,
        len(result),
        "old, rate, dynamic",
        *(min(x[k] for x in result) for k in ("old", "with_phase", "dynamic")),
        "gains",
        Counter(x["improvement"] for x in result),
        "centre",
        [(r["pose"], r["visits"], r["dynamic"]) for r in result if r["guard"] == 0],
    )
    return result


def check(live=False):
    pairs.test()
    qs = list(scans())
    start = improve(qs[0], True, 27, [(-46, 7, 1)])
    frozen = read("report/reference/next-bounds.csv")
    need(
        [{k: str(v) for k, v in row.items()} for row in start] == frozen,
        "all 197 bounds",
    )
    last = improve(qs[-1])
    if live:
        return
    need(qs[-1]["t"] == T1, "cutoff")
    save("initial-bounds.csv", start)
    save("next-bounds.csv", last)
    inits = {r["pose"]: r for r in start}
    for r in (
        read(P / "guard-openings.csv") if (P / "guard-openings.csv").exists() else []
    ):
        if int(r["start"]) == ORIGIN:
            now = inits[ast.literal_eval(r["pose"])]
            need(int(r["rank"]) >= now["dynamic"], "switch")


if __name__ == "__main__":
    check("--live" in sys.argv)
