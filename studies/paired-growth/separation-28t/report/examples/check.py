"""Run with Python 3.10 or later. No dependencies, network or writes.
Coordinates increase northward. Directions are N,E,S,W. Both examples
are rotated by 180 degrees, so the monitored passages point south."""

from pathlib import Path
import csv
from collections import Counter

base = Path(__file__).resolve().parent
H = (0, 0, 0)
moves = ((0, 1), (1, 0), (0, -1), (-1, 0))


def check(ok):
    if not ok:
        raise ValueError("witness mismatch")


def index(p):
    x, y = p[:2]
    check(-55 <= x <= 76 and -76 <= y <= 75)
    return 132 * (y + 76) + x + 55


def load(name):
    d = bytearray(int(c) for c in (base / name).read_text() if not c.isspace())
    check(len(d) == 20064)
    return d


def step(d, p, write=False):
    x, y, h = p
    j = index(p)
    c = d[j]
    h = (h + (-1 if 1 <= c <= 4 else 1)) % 4
    if write:
        d[j] = (c + 1) % 10
    dx, dy = moves[h]
    return x + dx, y + dy, h


def circuit(d, p):
    a = [p]
    while (q := step(d, a[-1])) != p:
        check(len(a) < 40128)
        a.append(q)
    return a


def trip(d):
    ps = [H]
    while (q := step(d, ps[-1], True)) != H:
        check(len(ps) < 40128)
        ps.append(q)
    return ps


def forecast(d, p, q):
    with (base / "traffic.csv").open() as f:
        traffic = {int(j): int(v) for j, v in list(csv.reader(f))[1:]}

    def best(ps):
        scores = []
        for j, n in Counter(index(z) for z in ps).items():
            if n != 1:
                continue
            c = d[j]
            cost = 1 + ((4 - c) if 1 <= c <= 4 else (-c) % 10)
            scores.append(traffic[j] / cost)
        return max(scores)

    a, b = set(circuit(d, p)), set(circuit(d, q))
    return round(150036688885.75 / best(a | b), 4), (best(a) > best(b)) - (
        best(a) < best(b)
    )


def first():
    t = 27100000141312
    p, q = (15, 5, 2), (15, 7, 2)
    a, b = index((15, 6)), index(q)
    d = load("opening.txt")
    check(d[a] == d[b] == 8 and forecast(d, p, q) == (36.0284, 0))
    print("Opening", t, "estimate", forecast(d, p, q)[0])
    n = both = 0
    separation = None
    changes = []
    shared = True
    short = True
    while t < 27100001684964:
        path = trip(d)
        n += 1
        t += len(path)
        check((d[a] == d[b]) == ((p in path) == (q in path)))
        if d[a] != d[b]:
            check(separation and p in path and q not in path)
            break
        both += int(p in path)
        if shared:
            ring = circuit(d, q)
            shared = p in ring
            now = ring[4 % len(ring)] == p
            if now != short:
                changes.append(t)
                print(
                    "Four moves",
                    now,
                    "at",
                    t,
                    "Q to P",
                    ring.index(p) if shared else "separate",
                )
            short = now
            if not shared:
                separation = (n, both)
                check((t, n, both) == (27100001509648, 100354, 4))
                check((p in path) and (q in path))
                check(forecast(d, p, q) == (7829.3425, 1))
                print(
                    "Separate after",
                    n,
                    "trips. Revised estimate",
                    forecast(d, p, q)[0],
                    "side A",
                )
    check(len(changes) == 3 and changes[0] == 27100000440280)
    check((t, n, both, d[a], d[b]) == (27100001684964, 113243, 6, 8, 7))
    wait = n - separation[0]
    misses = wait - (both - separation[1]) - 1
    check(wait == 12889 and misses == 12886 and not misses % 2)
    print("Split at", t, "remaining trips", wait, "misses", misses, "side A")


def silent():
    t = 24580160526556
    p, q = (-14, 22, 2), (-14, 24, 2)
    d = load("silent.txt")
    old = circuit(d, p)
    j = old.index(q)
    b = d.copy()
    path = trip(b)
    check(t + len(path) == 24580160527032 and p not in path and q not in path)
    check(p not in circuit(b, q) and q not in circuit(b, p))
    a = index((-14, 23))
    check(d[a] == d[index(q)] and b[a] == b[index(q)])

    def changed(arc):
        return {u[:2] for u in arc if step(d, u) != step(b, u)}

    u, v = changed(old[:j]), changed(old[j:])
    check(u == {(-14, 22)} and v == {(-13, 23)})
    for z in u | v:
        check(d[index(z)] in (0, 4) and b[index(z)] == d[index(z)] + 1)
        check(sum(w[:2] == z for w in path) == 1)
    print("Silent separation at", t + len(path), "one site per arc", u, v)


if __name__ == "__main__":
    first()
    silent()
    print("Both checks passed.")
