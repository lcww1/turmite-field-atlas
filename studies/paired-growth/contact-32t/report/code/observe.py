"""State reader and literal steppers. Time is in physical moves."""

import csv, struct, sys, hashlib
from collections import Counter
from pathlib import Path
from statistics import median

P = Path("report/data")
R = "RLLLLRRRRR"
H = (0, 0, 0)
D = ((0, 1), (1, 0), (0, -1), (-1, 0))


def need(ok, *tag):
    if not ok:
        raise ValueError(tag)


def save(f, rows):
    with open(P / f, "w") as dest:
        a = csv.DictWriter(dest, fieldnames=rows[0], lineterminator="\n")
        a.writeheader()
        a.writerows(rows)


def read(f):
    with open(f) as src:
        return list(csv.DictReader(src))


def records(pref):
    for r in read(str(pref) + ".csv"):
        yield dict(
            {k: int(v) for k, v in r.items() if k != "kind"},
            kind=r["kind"],
            src=Path(str(pref) + ".bin"),
        )


def pose(r):
    return r["x"], r["y"], r["h"]


def board(r, last=False):
    width = r["east"] - r["west"] + 1
    with r["src"].open("rb") as f:
        f.seek(r["off"])
        buf = f.read(r["len"])
    grid = {
        (r["west"] + j % width, r["south"] + j // width): (k, z) if last else k
        for j, (k, z) in enumerate(struct.iter_unpack("<QQ", buf))
        if k
    }
    if not last:
        need(
            sum(grid.values()) == r["t"]
            and len(grid.keys() | {pose(r)[:2]}) == r["visited"],
            "mass",
            r,
        )
    return grid


def move(w, z, f, frozen=False):
    x, y, h = z
    k = f.get((x, y), 0)
    h = (h + (1 if w[k % len(w)] == "R" else -1)) % 4
    if not frozen:
        f[x, y] = k + 1
    dx, dy = D[h]
    return x + dx, y + dy, h


def undo(w, z, f):
    x, y, h = z
    dx, dy = D[h]
    x -= dx
    y -= dy
    k = f[x, y] - 1
    if k:
        f[x, y] = k
    else:
        del f[x, y]
    return x, y, (h + (-1 if w[k % len(w)] == "R" else 1)) % 4


def nearest(w, r, inverse=False):
    f = board(r)
    start = f.copy()
    z = pose(r)
    k = 0
    while z != H:
        need(k < 50000, "local cap", r)
        z = (undo if inverse else move)(w, z, f)
        k += 1
    need(
        all(f.get((x, -1 - y)) == v for (x, y), v in f.items()),
        "reflection",
        w,
        r["side"],
    )
    g = f.copy()
    for i in range(k):
        z = (move if inverse else undo)(w, z, g)
    need(z == pose(r) and g == start, "round trip", w, r)
    return r["t"] + (-k if inverse else k), f


def flux(a, b):
    return sum(
        (1 if y % 2 == 0 else -1) * (k - a.get((x, y), 0))
        for (x, y), k in b.items()
        if y >= 0 and (x + y) % 2 == 0
    )
