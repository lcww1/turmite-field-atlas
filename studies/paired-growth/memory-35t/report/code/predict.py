"""Predict the ordering of waits from the board at the first home after a switch.
No information from a later step enters a feature. Higher scores mean a longer wait."""

from waits import *
from walk21 import orbit, opposite, R, D, H, advance
from itertools import combinations
from collections import defaultdict
from math import log10
from heapq import heappop, heappush


def counts(n):
    source = (
        ROOT
        / ("input" if n == 26 else "reference")
        / ("twenty-" + {24: "four", 25: "five", 26: "six"}[n] + "-trillion.bin")
    )
    v = [a for a, b in struct.iter_unpack("<QQ", source.read_bytes())]
    need(sum(v) == n * 10**12)
    return v


def exposure(n):
    a, b = counts(n - 1), counts(n)
    q = [j - i for i, j in zip(a, b, strict=True)]
    need(min(q) >= 0 and sum(q) == 10**12)
    return q


def price(c):
    return next(i for i in range(1, 11) if R[c] != R[(c + i) % 10])


def levels(field):
    # Distances of poses reachable through arbitrary upper-half tracts.
    # The left, right and upper edges are joined for free.
    edges = defaultdict(list)
    outside = (200, 200, 0)

    def edge(a, b, c):
        edges[a].append((b, c))
        edges[b].append((a, c))

    for y in range(76):
        for x in range(-55, 77):
            z = x, y, (x + y) % 2
            c = field[ix(x, y)]
            edge(z, opposite(z), 0 if (x, y) in ((0, 0), (1, 0)) else price(c))
            for p in z, opposite(z):
                q = advance(p, c)
                if -55 <= q[0] <= 76 and 0 <= q[1] <= 75:
                    edge(p, q, 0)
                if x in (-55, 76) or y == 75:
                    edge(p, outside, 0)

    def walk(unit):
        level = {H: 0}
        todo = [(0, H)]
        while todo:
            cur, v = heappop(todo)
            if level[v] != cur:
                continue
            for w, c in edges[v]:
                j = cur + (min(1, c) if unit else c)
                if j < level.get(w, 10**9):
                    level[w] = j
                    heappush(todo, (j, w))
        need(len(level) == 20065)
        return level

    return walk(True), walk(False)


def features(meta, field, traffic):
    x, y, k = [meta[z] for z in ("x", "y", "rotation")]
    dx, dy = D[k]
    p = (x + dx, y + dy, k)
    q = (x - dx, y - dy, k)
    u, v = orbit(p, field), orbit(q, field)
    hops, cost = levels(field)

    def score(circuit, z):
        sites = Counter(pos[:2] for pos in circuit)
        edge = [ix(*cell) for cell, m in sites.items() if m == 1]
        need(edge and all(m <= 2 for m in sites.values()))
        return dict(
            near=min(map(chain.dist, circuit)),
            hops=hops[z],
            cost=cost[z],
            traffic=-sum(traffic[j] for j in edge),
            priced=-sum(traffic[j] * (60 // price(field[j])) for j in edge),
            ports=-len(edge),
            first=-max(traffic[j] * (60 // price(field[j])) for j in edge),
        )

    a = score(u, p)
    b = score(v, q)
    r = score(set(u) | set(v), min((p, q), key=lambda z: cost[z]))
    r["hops"] = min(hops[p], hops[q])
    return dict(
        radius=max(abs(x), y),
        **r,
        **{"a_" + s: j for s, j in a.items()},
        **{"b_" + s: j for s, j in b.items()},
    )


KEYS = "radius near hops cost traffic priced first ports".split()


def concord(a, k, out="gap", censor="complete"):
    wins = loss = ties = 0
    for x, y in combinations(a, 2):
        if x[out] > y[out]:
            x, y = y, x
        if x[out] == y[out] or not x[censor]:
            continue
        if x[k] < y[k]:
            wins += 1
        elif x[k] == y[k]:
            ties += 1
        else:
            loss += 1
    return wins, loss, ties


def scores(a):
    rows = []
    for k in KEYS:
        v, w, t = concord(a, k)
        row = dict(
            predictor=k,
            order=v,
            reversed=w,
            tied=t,
            concordance=(v + t / 2) / (v + w + t),
        )
        for event in ("first_touch", "first_switch", "first_pair"):
            label = dict(
                first_touch="touched", first_switch="changed", first_pair="pair"
            )[event]
            i, j, h = concord(
                [q | {"observed": bool(q["complete"] or q[label])} for q in a],
                k,
                event,
                "observed",
            )
            row[event] = (i + h / 2) / (i + j + h)
        if k != "radius":
            test = [
                q
                for q in a
                if q["complete"]
                and not q["start_together"]
                and q["a_" + k] != q["b_" + k]
            ]
            row["side_wins"] = sum(
                (q["a_" + k] < q["b_" + k]) == (q["side"] == 1) for q in test
            )
            row["side_cases"] = len(test)
        else:
            row.update(side_wins="", side_cases="")
        print(
            k,
            *(
                round(row[k], 3)
                for k in ("concordance", "first_touch", "first_switch", "first_pair")
            ),
            row["side_wins"],
            row["side_cases"],
        )
        rows.append(row)
    return rows


def run(new):
    name = "new-" if new else "old-"
    traffic = exposure(26 if new else 25)
    meta = {q["trial"]: q for q in [integer(r) for r in read(P / (name + "waits.csv"))]}
    data = []
    for i, r, f, *_ in catalog(P if new else ROOT / "reference"):
        info = features(r, f, traffic)
        v = meta[i]
        need(info["near"] == min(v["start_r1"], v["start_r2"]))
        if v["complete"]:
            need(info["cost"] <= v["gap"] - 1)
        data.append(v | info)
    save(name + "predictors.csv", data)
    save(name + "scores.csv", scores(data))


if __name__ == "__main__":
    run("--new" in sys.argv)
