"""Secondary comparison frozen before 29.5T. No later measurements as inputs."""

from plan30 import cost, D, ix, heappop, heappush, need


def order(plan, d):
    rows = plan["sites"]
    start = 4 * ix(0, 0)
    dist = {start: (0, 0)}
    left = {4 * j + h for j, h, *_ in rows}
    queue = [(0, 0, start)]
    while left:
        c, steps, u = heappop(queue)
        if dist[u] != (c, steps):
            continue
        left.discard(u)
        j, h = divmod(u, 4)
        v = d[j]
        a = (h + (-1 if 1 <= v <= 4 else 1)) % 4
        for b, w in ((a, c), ((a + 2) % 4, c + cost[v])):
            if (b == 1 and j % 132 == 131) or (b == 3 and j % 132 == 0):
                continue
            m = j + D[b]
            if not 0 <= m < len(d):
                continue
            p = 4 * m + b
            score = (w, steps + 1)
            if p not in dist or score < dist[p]:
                dist[p] = score
                heappush(queue, (*score, p))
    lengths = {}
    for j, h, side, digit, n, t, g in rows:
        c, s = dist[4 * j + h]
        need(c == g)
        lengths[j] = s

    def sorted_by(fn):
        return [r[0] for r in sorted(rows, key=lambda r: (*fn(*r), r[0]))]

    return dict(
        order_visit=sorted_by(lambda j, h, s, v, n, t, g: (g, lengths[j], -t)),
        order_switch=sorted_by(
            lambda j, h, s, v, n, t, g: (g + n, lengths[j], -t * (60 // n))
        ),
    )
