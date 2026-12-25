"""Score the original pair and both new loops at the last home. No timing extrapolation."""

from pairgate import *
import predict
from observe import read
from collections import Counter

START = 26738158958220
END = START + 588
SEEDS = [(47, 10, 3), (47, 9, 0), (47, 10, 1), (47, 11, 2)]


def next_cases(t, d):
    import chain

    s = bytearray(Path("report/witness/preparation.bin").read_bytes())
    need(START + len(chain.home(s)) == END)
    _, dist = predict.levels(d)
    dyn = list(steps(pairs.pair(d), 500))

    def lower(n, phase):
        return (
            next(j for j, a in enumerate(dyn) if a >= n and (t + 4 * j) % 8 == phase)
            + 1
        )

    routes = {}
    for tag, z, n in zip(
        ("upper", "lower", "square", "north"), SEEDS, (4, 12, 4, 12), strict=True
    ):
        old = orbit(z, s)
        need(len(old) == n and old == orbit(z, d))
        for p in old:
            need(p not in routes)
            routes[p] = tag
    occ = Counter(q[:2] for q in routes)
    need(max(occ.values()) == 2 and all(occ[47, y] == 2 for y in (9, 10, 11)))
    active = []
    for p, part in routes.items():
        if occ[p[:2]] == 2:
            continue
        port = opposite(p)
        c = d[ix(p)]
        phase = (t + 4 * int(colour(p, d) == colour(H, d))) % 8
        n = predict.price(c)
        a = dist[port] + n - 1
        active.append(
            dict(
                circuit=part,
                port=port,
                initial=c,
                visits=n,
                read=(c + n - 1) % 10,
                phase=phase,
                entry_cost=dist[port],
                active=a,
                bound=lower(a, phase),
            )
        )
    active.sort(key=lambda v: v["bound"])
    print(t, "poses", len(routes), "sites", len(occ), "ports", len(active))
    for q in active[:4]:
        print(q)
    for p in [(46, 9, 1), (46, 10, 2)]:
        need(d[ix(p)] == 5)
    need(d[ix((47, 10))] == d[ix((47, 9))] == 0)
    west = min(dist[p] for p in ((46, 9, 1), (46, 10, 2)))
    # Only if the original pair is intact at intervening home clocks.
    # Six earlier trips on one western heading are necessary (Prepared27.six).
    print(
        "Earlier active trips for west",
        west,
        "+ 6. If A-east is first, earliest trip",
        lower(max(west + 6, dist[(47, 10, 1)]), 0),
    )
    return active


if __name__ == "__main__":
    r = [u for u in scans() if u["kind"] in ("I", "C")][-1]
    t, f = cuts(R, r)
    rows = next_cases(t, digitfield(f))
    if "--live" not in sys.argv:
        need(r["t"] == T1)
        save("junction.csv", rows)
