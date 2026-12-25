"""Sparse witnesses for RLLLLRRRRR. Python 3.10+, standard library.
A missing digit is an error, including when it would be zero.
The witnesses certify local implications from the supplied snapshots."""

from collections import Counter
from pathlib import Path
import json

H = (0, 0, 0)
C = (44, 0, 2)
P = (0, 12, 0)
Q = (0, 10, 0)
A = (0, 11)
B = (0, 10)
V = [(0, 1), (1, 0), (0, -1), (-1, 0)]


def need(ok):
    if not ok:
        raise ValueError("Witness failed")


def step(d, p):
    x, y, h = p
    h = (h + (-1 if 1 <= d[x, y] <= 4 else 1)) % 4
    dx, dy = V[h]
    return x + dx, y + dy, h


def orbit(d, p):
    out = [p]
    q = step(d, p)
    while q != p:
        need(len(out) < 40128)
        out.append(q)
        q = step(d, q)
    return out


def radius(p):
    x, y, _ = p
    return max(abs(x), y, -1 - y)


def size(a):
    return min(map(radius, a))


def burst(d, t):
    hits = []
    trips = []
    for j in range(3):
        route = orbit(d, H)
        loop = orbit(d, C)
        start = t
        q = H
        for p in route:
            need(p == q)
            if p == C:
                hits.append([t, d[p[:2]]])
            q = step(d, p)
            d[p[:2]] = (d[p[:2]] + 1) % 10
            t += 1
        need(q == H)
        new = orbit(d, C)
        need((H in loop) == (j > 0) and (H in new) == (j < 2))
        trips.append([start, len(route), size(loop), size(new)])
    return dict(hits=hits, trips=trips)


def shortcut(d, t):
    old = orbit(d, C)
    n = min(range(len(old)), key=lambda k: radius(old[k]))
    route = orbit(d, H)
    p = H
    for q in route:
        need(p == q)
        p = step(d, q)
        d[q[:2]] = (d[q[:2]] + 1) % 10
    need(p == H)
    p = C
    j = k = 0
    changes = []
    while j < n:
        m = 0
        while True:
            p = step(d, p)
            m += 1
            need(m <= 40128)
            if p in old:
                break
        r = old.index(p)
        need(j < r <= n)
        if r != j + 1 or m > 1:
            changes.append([j, r, m])
        j = r
        k += m
    need(p == old[n] and changes == [[101, 109, 4]])
    return dict(
        home=t, bridge=changes, old=n, new=k, nearest=list(p), minimum=size(orbit(d, C))
    )


def split(d, t):
    start = t
    need(d[A] == d[B] == 5)
    a = orbit(d, P)
    b = orbit(d, Q)
    need(H not in a + b)
    ports = Counter(q[:2] for q in set(a + b))
    first = None
    signs = []
    touches = Counter()
    links = []
    for j in range(1, 128):
        p = H
        before = (H in orbit(d, P), H in orbit(d, Q))
        seen = []
        while True:
            if p in (P, Q):
                seen.append(p)
            c = d[p[:2]]
            q = step(d, p)
            d[p[:2]] = (c + 1) % 10
            if first is None and p[:2] in ports:
                need(ports[p[:2]] == 1)
                touches[p[:2]] += 1
                if c in (0, 4):
                    first = [t, j, *p, c, touches[p[:2]]]
                    need(H in orbit(d, Q))
            p = q
            t += 1
            need(t - start <= 1932)
            if p == H:
                break
        after = (H in orbit(d, P), H in orbit(d, Q))
        need(before == (P in seen, Q in seen))
        if before != after:
            links.append([j, *after])
        if seen:
            signs.append(j)
        need((d[A] == d[B]) == (j < 127) == (before[0] == before[1]))
    need(signs == [127] and (d[A], d[B]) == (5, 6))
    return dict(
        first_change=first,
        passages=signs,
        links_at_home=links,
        split=t,
        moves=t - start,
    )


def prepare(d, t):
    upper = (47, 10, 3)
    lower = (47, 9, 0)
    s = (47, 10, 1)
    old = orbit(d, upper), orbit(d, lower)
    route = orbit(d, H)
    need(len(route) == 588 and s in route)
    pair = ((47, 10), (47, 9))
    west = ((46, 9), (46, 10))
    need([d[p] for p in pair + west] == [9, 9, 3, 3])
    q = H
    events = []
    for i, p in enumerate(route):
        need(q == p)
        if p[:2] in pair + west:
            events.append([i, *p, d[p[:2]]])
        q = step(d, p)
        d[p[:2]] = (d[p[:2]] + 1) % 10
    need(q == H and [d[p] for p in pair + west] == [0, 0, 5, 5])
    need(old == (orbit(d, upper), orbit(d, lower)))
    square = orbit(d, s)
    need(square == [s, (47, 9, 2), (46, 9, 3), (46, 10, 0)])
    return dict(
        start=t, end=t + len(route), reads=events, new_loop=[list(p) for p in square]
    )


CASES = [
    (prepare, 26738158958220),
    (burst, 26128437782900),
    (burst, 26143517108156),
    (shortcut, 26128316481244),
    (split, 26250000003436),
]
if __name__ == "__main__":
    data = json.loads(Path(__file__).with_name("cases.json").read_text())
    for (check, t), case in zip(CASES, data, strict=True):
        d = {(x, y): v for x, y, v in case["digits"]}
        need(
            t == case["start"]
            and len(d) == len(case["digits"])
            and all(0 <= c < 10 for c in d.values())
        )
        found = check(d, t)
        need(found == case["expected"])
        print(check.__name__, t, len(d), "cells", found)
