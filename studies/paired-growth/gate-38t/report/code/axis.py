from observe import *


def reverse_arc(w, z, f):
    path = []
    seen = set()
    while True:
        x, y, h = z
        dx, dy = D[h]
        x -= dx
        y -= dy
        h = (h + (1 if w[f.get((x, y), 0) % len(w)] == "L" else -1)) % 4
        z = x, y, h
        if z in seen:
            return []
        need(y >= 0 and len(path) < 50000, "upper region", z)
        seen.add(z)
        path.append(z)
        if y == 0 and h == 0:
            return path


def sprout(e):
    return 2 * (e // 4) + 1, -1, 2


def cuts(w, r):
    f = board(r)
    z = pose(r)
    t = r["t"]
    while z != H:
        z = undo(w, z, f)
        t -= 1
        need(r["t"] - t < 50000)
    return t, f
