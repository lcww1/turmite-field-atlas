"""Allow the last 908 stretch to rejoin the original graph.

Exploratory. This module did not participate in the frozen comparison.
"""

from routes import *


def split_top(row, cut):
    crosses = []
    for x, h, g in row:
        if h >= 2:
            crosses.append((x - DX[h], h, x >= cut))
        if g < 2:
            crosses.append((x, g, x >= cut))
    gap = (
        min(x for x, h, m in crosses if m) - max(x for x, h, m in crosses if not m) - 1
    )
    x0 = crosses[0][0] - gap * crosses[0][2]
    tags = [(-int(h >= 2), x - x0 - m * gap + DX[h], h, m) for x, h, m in crosses]
    return [tags[j : j + 2] for j in range(0, len(tags), 2)]


def reconnect():
    table, edges = build("third")
    w, t, r = read(ROOT / "inputs" / "LLRLRRLLLRLLLLLRRL.proof")
    ((_, rows),) = frames(t)
    for j in range(3):
        table[907 + j] = split_top(rows[46 + j], 23 + j)
    for u, v in ((523, 907), (907, 908), (908, 909), (909, 31)):
        (e,) = movable(table, u, v, H)
        check_edge(e, table, H)
        edges.append(e)
    return table, edges


class Full(Routes):
    def __init__(self):
        _, self.edges = reconnect()
        self.name = "full"
        self.adj = defaultdict(list)
        for i, e in enumerate(self.edges):
            self.adj[e[0]].append(i)


def forward(g, limit=996):
    """Find a flexible lead up to the first B control."""
    rows = [{} for _ in range(limit + 1)]
    rows[3][1, 0, False] = None
    for p, d in enumerate(rows):
        for (u, z, begun), _ in d.items():
            if u in (60, 76):
                continue
            for i, v, w, x, r, k in g.options(u, z):
                if p + len(r) > limit or (begun and not g.edges[i][5]):
                    continue
                rows[p + len(r)].setdefault(
                    (v, w, begun or (v, w) == (4, 1)), (i, u, z, begun, p)
                )
    return rows


def leads(g, rows, period):
    """All B0 seats with a flexible lead, and the available suffix counts."""
    opts = []
    for p in range(period + 1):
        for u, z, m in rows[p]:
            if u != 60 or not m or z < 2:
                continue
            n = g.count(u, z, period - p)
            if n:
                opts.append((n, p, z))
    return sorted(opts, reverse=True)


def path(rows, p, z):
    k = (60, z, True)
    out = []
    while info := rows[p][k]:
        i, u, a, b, p = info
        out.insert(0, (i, u, a, b))
        k = (u, a, b)
    return out


if __name__ == "__main__":
    g = Full()
    rows = forward(g)
    for p in range(872, 1000, 4):
        n, t, z = leads(g, rows, p)[0]
        print(p, n, t, z)
