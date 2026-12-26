"""Rebuild the local two-circuit prediction from a single home board.
The outer rim is collapsed for free. Travel outside the stored area has no cost."""

from discount import steps
from guards import (
    H,
    R,
    ix,
    need,
    advance,
    opposite,
    orbit,
    colour,
    scans,
    cuts,
    digitfield,
    T1,
    P,
    save,
)
from pathlib import Path
from heapq import heappush, heappop
from collections import defaultdict
from functools import cache
import ast, sys
import pairs


def bound(t, d):
    gates = (P.parent / "lean/PairGate26.lean").read_text()

    def lean(name):
        return ast.literal_eval(
            gates.split(f"def {name} : List Pose :=", 1)[1].split("\n\n", 1)[0].strip()
        )

    up = (47, 10, 3)
    north = (47, 9, 0)
    a, b = orbit(up, d), orbit(north, d)
    circuit = a + b
    need(circuit == lean("circuit"))
    ports = [opposite(p) for p in circuit if opposite(p) not in circuit]
    need(ports == lean("ports"))
    # Both 9s became 0 together on the measured preparation trip.
    need(d[ix(up)] == d[ix(north)] == 0)
    for p in circuit:
        need((R[d[ix(p)]] == "L") == (p[:2] in [(47, 7), (47, 8)]))

    @cache
    def mark(p):
        x, y, h = p
        if not (-55 <= x <= 76 and -76 <= y <= 75):
            return (x + int(h in (1, 2))) % 2
        return colour(p, d)

    # Compare both parts of Paint.linked including edges across the rim.
    # Beyond the one-site collar the labels are exactly the blank checkerboard.
    need(max(d) < 10 and len(d) == 20064 and t % 4 == 0)
    for x in range(-56, 78):
        for y in range(-77, 77):
            v = d[ix((x, y))] if -55 <= x <= 76 and -76 <= y <= 75 else 0
            for h in range((x + y) % 2, 4, 2):
                p = x, y, h
                need(mark(p) == mark(advance(p, v)))
                need((mark(p) == mark(opposite(p))) == (v % 2 == 1))
    need(all((mark(H) == mark(z)) == (t % 8 == 4) for z in circuit))

    def cost(p):
        v = d[ix(p)]
        return next(k for k in range(1, 11) if R[(v + k) % 10] != R[v])

    graph = defaultdict(list)
    outside = (-100, 0, 0)

    def edge(p, q, n):
        graph[p].append((n, q))
        graph[q].append((n, p))

    def here(p):
        x, y = p[:2]
        return -55 <= x <= 76 and 0 <= y <= 75

    for x in range(-55, 77):
        for y in range(76):
            p = (x, y, (x + y) % 2)
            edge(p, opposite(p), 0 if (x, y) in ((0, 0), (1, 0)) else cost(p))
            for z in (p, opposite(p)):
                q = advance(z, d[ix(z)])
                if here(q):
                    edge(z, q, 0)
                if x in (-55, 76) or y == 75:
                    edge(z, outside, 0)
    todo = [(0, H)]
    dist = {H: 0}
    while todo:
        j, p = heappop(todo)
        if dist[p] != j:
            continue
        for w, q in graph[p]:
            if j + w < dist.get(q, 10**6):
                dist[q] = j + w
                heappush(todo, (j + w, q))
    need(len(dist) == 20065)
    for p, u in dist.items():
        if p == outside:
            continue
        if p[0] in (-55, 76) or p[1] == 75:
            need(u == dist[outside])
        if p[:2] in ((0, 0), (1, 0)):
            need(u == 0)
        for v in (0, 1):
            q = advance(p, v)
            if q[1] < 0:
                continue
            l = dist.get(q, dist[outside])
            if l > u:
                need(R[v] != R[d[ix(p)]] and l <= min(u + cost(p), dist[opposite(p)]))

    pair = pairs.pair(d)
    dynamic = list(steps(pair, 500))
    rows = []
    for p in ports:
        need(R[d[ix(p)]] == "R" and (d[ix(p)] + cost(p) - 1) % 10 == 0)
        first = dist[p]
        active = first + cost(p) - 1
        rank = next(
            j for j, v in enumerate(dynamic) if v >= active and (t + 4 * j) % 8 == 0
        )
        rows.append(
            dict(
                home=t,
                initial=f"{pair:02}",
                circuit="upper" if opposite(p) in a else "lower",
                port=p,
                eligible=int(p != (47, 9, 2)),
                digit=d[ix(p)],
                visit=cost(p),
                first=first,
                active=active,
                prior_trips=rank,
                switch_trip_bound=rank + 1 if p != (47, 9, 2) else "",
                phase=0,
            )
        )
    print("Exterior", dist[outside], "active trips. Initial pair", pair, "at", t)
    for r in sorted(rows, key=lambda r: r["prior_trips"]):
        print(
            r["port"], r["digit"], r["visit"], r["first"], r["active"], r["prior_trips"]
        )
    return rows


def make(live):
    # The two-circuit theorem prices the initial experiment only. Its
    # hypotheses expire at the first change. Always re-create the fixed list.
    from observe import records
    r=next(records('work/run/walk' if live else 'report/raw/walk'))
    need(r["kind"]=="I")
    t, f = cuts(R, r)
    d = digitfield(f)
    rows = bound(t, d)
    from observe import read
    need(t == r["t"] == 36*10**12)
    need([{k:str(v) for k,v in u.items()} for u in rows]==read('report/reference/pair-gates.csv'))
    print('Reproduced original two-circuit register at',t)


if __name__ == "__main__":
    make("--live" in sys.argv)
