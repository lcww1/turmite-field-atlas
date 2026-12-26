"""Forecast only. Use the saved home and the old traffic table."""

from collections import defaultdict

# An arrival is the unused heading at a single-heading site.
from heapq import heappush, heappop
from predict import price
from feeding import ix
from observe import need

cost = [price(c) for c in range(10)]
D = (132, 1, -132, -1)


def routes(d, targets):
    start = 4 * ix(0, 0)
    queue = [(0, start)]
    dist = {start: 0}
    left = set(targets)
    while queue and left:
        g, u = heappop(queue)
        if dist[u] != g:
            continue
        left.discard(u)
        j, h = divmod(u, 4)
        v = d[j]
        a = (h + (-1 if 1 <= v <= 4 else 1)) % 4
        for b, w in ((a, g), ((a + 2) % 4, g + cost[v])):
            if (b == 1 and j % 132 == 131) or (b == 3 and j % 132 == 0):
                continue
            n = j + D[b]
            if n < 0 or n >= len(d):
                continue
            p = 4 * n + b
            if w < dist.get(p, 10**9):
                dist[p] = w
                heappush(queue, (w, p))
    need(not left, "unreachable heading", left)
    return dist


def plan(a, b, d, traffic):
    if a == b:
        return {"reason": "shared"}
    if (0, 0, 0) in a | b:
        return {"reason": "attached"}
    sites = defaultdict(list)
    for ring, side in [(a, 1), (b, -1)]:
        for x, y, h in ring:
            sites[ix(x, y)].append((side, (h + 2) % 4))
    need(max(map(len, sites.values())) <= 2)
    outside = {j: v[0] for j, v in sites.items() if len(v) == 1}
    need(outside)
    dist = routes(d, [4 * j + h for j, (_, h) in outside.items()])
    rows = []
    for j, (side, h) in sorted(outside.items()):
        n = cost[d[j]]
        rows.append([j, h, side, d[j], n, traffic[j], dist[4 * j + h]])

    def ranks(fn):
        return [v[0] for v in sorted(rows, key=lambda r: (*fn(*r), r[0]))]

    plan = dict(
        reason="open",
        sites=rows,
        visit=ranks(lambda j, h, s, v, n, t, g: (-t,)),
        switch=ranks(lambda j, h, s, v, n, t, g: (-t * (60 // n),)),
        cheapest=ranks(lambda j, h, s, v, n, t, g: (n, -t)),
        route_visit=ranks(lambda j, h, s, v, n, t, g: (g, -t)),
        route_switch=ranks(lambda j, h, s, v, n, t, g: (g + n, -t * (60 // n))),
    )
    from paths31 import predictions
    return plan | predictions(plan, d)
