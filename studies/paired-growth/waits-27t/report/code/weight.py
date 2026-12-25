"""Construct potentials and the Lean table. Only local inequalities are trusted by the proof."""

from guards import *
from heapq import heappush, heappop


def calculate(d, s, cap, discount=False):
    area = s["allowed"]
    graph = defaultdict(list)

    def add(p, q, w):
        graph[p].append((q, w))
        graph[q].append((p, w))

    def cost(p):
        c = d[ix(p)]
        return next(j for j in range(1, 11) if R[(c + j) % 10] != R[c])

    for x, y in sorted({p[:2] for p in area}):
        z = x, y, (x + y) % 2
        for p in z, opposite(z):
            q = advance(p, d[ix(p)])
            if q in area:
                add(p, q, 0)
        if (x, y) not in s["sites"]:
            add(z, opposite(z), 0 if discount and y == 0 and x in (0, 1) else cost(z))
    dist = {H: 0}
    todo = [(0, H)]
    while todo:
        n, p = heappop(todo)
        if n == dist[p]:
            for q, w in graph[p]:
                if n + w < dist.get(q, cap):
                    dist[q] = n + w
                    heappush(todo, (n + w, q))

    def level(p):
        return dist.get(p, cap)

    for p in area:
        for c in (0, 1):
            q = advance(p, c)
            if q in area and level(q) > level(p):
                need(
                    level(q) <= min(level(opposite(p)), level(p) + cost(p))
                    and R[c] != R[d[ix(p)]],
                    "slope",
                    p,
                )
    costs = {p: min(level(opposite(p)), level(p) + cost(p) - 1) for p in s["ports"]}
    return costs, level, cost
