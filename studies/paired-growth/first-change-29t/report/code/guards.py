"""Successive closed circuits and a conservative upper search between first switches."""

from walk21 import *


def radius(p):
    return max(abs(p[0]), p[1], -1 - p[1])


def colour(z, d):
    x, y, h = z
    line = (
        sum(d[ix((x, v))] for v in range(y + (h == 2), 76))
        if h % 2 == 0
        else sum(d[ix((v, y))] for v in range(x + (h == 3), 77))
    )
    return (x + int(h in (1, 2)) + line) % 2


from functools import lru_cache


def search(guard):
    return _reach(frozenset(guard))


@lru_cache(maxsize=32)
def _reach(guard):
    todo = [H]
    seen = {H}
    escaped = False
    for z in todo:
        for left in (0, 1):
            p = advance(z, left)
            if p[1] < 0 or p in seen or p in guard:
                continue
            if p[1] > 75 or p[0] < -55 or p[0] > 76:
                if not escaped:
                    escaped = True
                    # If an exit to the exterior is possible, permit re-entry at every edge.
                    for y in range(76):
                        for x in range(-55, 77):
                            if x not in (-55, 76) and y != 75:
                                continue
                            for h in [(x + y) % 2, 2 + (x + y) % 2]:
                                v = (x, y, h)
                                if v not in seen and v not in guard:
                                    todo.append(v)
                                    seen.add(v)
                continue
            seen.add(p)
            todo.append(p)
    return seen, escaped


def build(d, initial=False, band=34, extra=()):
    orbits = []
    locked = set()
    stages = []
    failed = []

    def add(p):
        if p in locked:
            return False
        u = orbit(p, d)
        if H in u or min(map(radius, u)) < band:
            failed.append(p)
            return False
        locked.update(u)
        orbits.append(u)
        return True

    def pair(p):
        if not add(p):
            return False
        if flip(p) not in locked:
            need(add(flip(p)), "reflection")
        return True

    for z in [CENTRE, KEY]:
        pair(z)
    for z in extra:
        if z not in locked and min(map(radius, orbit(z, d))) >= band:
            pair(z)
    while True:
        seen, outside = search(locked)
        ports = sorted(opposite(q) for q in locked if opposite(q) in seen)
        ready = [p for p in ports if d[ix(p)] in (0, 4)]
        stages.append((len(orbits), len(locked), len(seen), len(ports), ready))
        new = [pair(p) for p in ready]
        if not any(new):
            break
    need(all(flip(p) in locked for p in locked), "flip")
    return dict(
        guard=locked,
        sites={p[:2] for p in locked},
        loops=orbits,
        allowed=seen,
        outside=outside,
        ports=ports,
        stages=stages,
        failed=sorted(set(failed)),
    )


def preceding(home, d):
    f = d.copy()
    p = H
    for j in range(1, 2 * SIZE + 1):
        x, y, h = p
        dx, dy = D[h]
        x -= dx
        y -= dy
        k = ix((x, y))
        c = f[k] = (f[k] + 9) % 10
        p = x, y, (h + (3 if R[c] == "R" else 1)) % 4
        if p == H:
            return home - j, f
    raise ValueError("no prior home")


def changes(home, d, targets):
    f = d.copy()
    end = d.copy()
    tr = tape(H, end)
    path = orbit(H, f)
    need(path == [p for p, c in tr], "initial path")
    events = []
    for j, (p, c) in enumerate(tr):
        k = ix(p)
        need(f[k] == c, "update")
        f[k] = (c + 1) % 10
        if c not in (0, 4):
            continue
        new = orbit(H, f)
        for q in targets:
            if (q in path) != (q in new):
                events.append(
                    dict(
                        home=home,
                        clock=home + j,
                        site=p,
                        read=c,
                        target=q,
                        opened=int(q in new),
                        old=len(path),
                        new=len(new),
                        offset=new.index(q) if q in new else "",
                    )
                )
        path = new
    need(f == end, "end")
    return events
