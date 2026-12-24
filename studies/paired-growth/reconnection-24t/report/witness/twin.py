"""Compare the two measured returns. No dependencies beyond Python 3."""

from pathlib import Path
import csv

P = Path(__file__).resolve().parent
HOME = (0, 0, 0)
V = (-1, 0, 1)
B = (-1, -1, 0)
A = (-1, 0, 3)
T = (0, -1, 1)
E = (1, 0, 1)
D = (0, -1, 3)
CASES = [
    ("centre", 19169271985008, (44, 0, 2), 348, 172, 232),
    ("marker", 23613960091848, (48, 10, 0), 1300, 284, 236),
]


def need(x, *args):
    if not x:
        raise ValueError(args)


def ix(x, y):
    need(-55 <= x <= 76 and -76 <= y <= 75)
    return (y + 76) * 132 + x + 55


def trip(f, p=HOME, write=True):
    start = p
    path = []
    while True:
        x, y, h = p
        j = ix(x, y)
        c = f[j]
        path.append((*p, c))
        if write:
            f[j] = (c + 1) % 10
        h = (h + (3 if 1 <= c <= 4 else 1)) % 4
        p = x + (h == 1) - (h == 3), y + (h == 0) - (h == 2), h
        if p == start:
            return path
        need(len(path) < 40128)


def measured(f, case):
    name, t, z, length, off, second = case
    start = t
    trio = []
    first = []
    events = []
    visits = []
    for i in range(12):
        trio.append("".join(str(f[ix(x, 0)]) for x in (-1, 0, 1)))
        if i == 8:
            loop = [p[:3] for p in trip(f, V, False)]
            interior = loop[1 : loop.index(B)]
            need(
                HOME not in interior
                and all(p[:2] not in [(-1, 0), (-1, -1)] for p in interior)
            )
            forecast = [HOME, A] + interior + [B, T]
        if i < 10:
            g = f.copy()
            path = trip(g)
            need(len(path) == 4)
            first += path
            for k, (x, y, h, c) in enumerate(path):
                f[ix(x, y)] = (c + 1) % 10
                linked = HOME in [q[:3] for q in trip(f, z, False)]
                if linked != (len(events) % 2 == 1):
                    events.append((t + k - start, (x, y, h), c))
            need(f == g)
        else:
            path = trip(f)
            poses = [p[:3] for p in path]
            if i == 10:
                need(
                    poses == forecast and len(path) == length and poses.index(z) == off
                )
                first += path
            else:
                need(poses.index(z) == second)
            j = poses.index(z)
            visits.append((t + j, path[j][3]))
        t += len(path)
    need(trio[:11] == "135 245 355 366 377 388 399 300 311 421 531".split(), trio)
    need(events == [(29, E, 0), (31, D, 0), (37, A, 4)], events)
    print(name, start, events, "then", length, "moves with visits", visits)
    return first


def check():
    data = (P / "twins.bin").read_bytes()
    need(len(data) == 40128)
    a, b = [
        measured(bytearray(data[i * 20064 : (i + 1) * 20064]), case)
        for i, case in enumerate(CASES)
    ]
    need(a[:42] == b[:42])
    changes = [
        next(k for k, (x, y) in enumerate(zip(a, b)) if fn(x) != fn(y))
        for fn in (lambda p: p[3], lambda p: 1 <= p[3] <= 4, lambda p: p[:2])
    ]
    need(changes == [42, 46, 47])
    print("First distinct read, turn and position at zero-based offsets", changes)
    print("Different read", a[42], b[42], "different turn", a[46], b[46])
    print("Trip 11 first different positions", a[47][:2], b[47][:2])


if __name__ == "__main__":
    check()
