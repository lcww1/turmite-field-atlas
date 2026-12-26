"""Small replay functions. Digit fields are mutable arrays. Clocks are pre-read."""

from prepare import *
import ast
from collections import defaultdict

T0 = 41000000000000
T1 = 42000000000000
CENTRE = (44, 0, 2)
KEY = (48, 10, 0)
ROOT = (42, 2, 2)
ORIGIN = T0 - 12
SIZE = 132 * 152


def ix(p):
    x, y = p[:2]
    need(-55 <= x <= 76 and -76 <= y <= 75, "out", p)
    return x + 55 + 132 * (y + 76)


def digitfield(f):
    return bytearray(f.get((j % 132 - 55, j // 132 - 76), 0) % 10 for j in range(SIZE))


def advance(p, c):
    x, y, h = p
    h = (h + (1 if R[c] == "R" else 3)) % 4
    dx, dy = D[h]
    return x + dx, y + dy, h


def opposite(p):
    return p[:2] + (p[2] ^ 2,)


def flip(p):
    x, y, h = p
    dx, dy = D[h]
    return x - dx, dy - 1 - y, (-h) % 4


def turn(p, L):
    return advance(p, int(L))


def orbit(z, d):
    p = z
    path = []
    while True:
        path.append(p)
        p = advance(p, d[ix(p)])
        if p == z:
            return path
        need(len(path) < 2 * SIZE, "escaped")


def tape(start, d):
    z = start
    events = []
    while True:
        j = ix(z)
        c = d[j]
        events.append((z, c))
        d[j] = (c + 1) % 10
        z = advance(z, c)
        if z == H:
            return events
        need(len(events) < 2 * SIZE, "late")


def frames(upto=T1):
    for path in sorted(Path("work/capture").glob("*/check")):
        if int(path.parent.name) > upto:
            continue
        with path.with_name("frames.bin").open("rb") as f:
            for row in csv.reader(path.with_name("frames.csv").open()):
                t, home, rank, x, y, h, off = map(int, row)
                f.seek(off)
                d = bytearray(f.read(SIZE))
                need(
                    len(d) == SIZE
                    and (home - ORIGIN) % 8 == 4 * (rank % 2)
                    and t - home < 2 * SIZE,
                    "frame",
                )
                p = x, y, h
                for _ in range(t - home):
                    x, y, h = p
                    dx, dy = D[h]
                    x -= dx
                    y -= dy
                    j = ix((x, y))
                    c = d[j] = (d[j] + 9) % 10
                    h = (h + (3 if R[c] == "R" else 1)) % 4
                    p = x, y, h
                need(p == H, "undo")
                yield home, rank, d


def initial_guards():
    rows = read("report/reference/next-loops.csv")
    keys = [ast.literal_eval(q["seed"]) for q in rows if int(q["home"]) == ORIGIN]
    start = digitfield(cuts(R, seed())[1])
    loops = [orbit(p, start) for p in keys]
    need(len(keys) == 12 and len(set(sum(loops, []))) == 896, "guard")
    return keys, loops


def csvout(filename, rows, keys):
    with (P / filename).open("w") as f:
        w = csv.DictWriter(f, fieldnames=keys.split(","), lineterminator="\n")
        w.writeheader()
        w.writerows(rows)
