"""Recompute the graph, the three Lean potentials and the short witnesses.
Python 3.10 or later. Standard library only. No output files or network.
"""

from functools import cache
from pathlib import Path
import csv
import re

P = Path(__file__).resolve().parent
H = (0, 0, 0)
SQUARE = [H, (1, 0, 1), (1, -1, 2), (0, -1, 3)]


def check(ok, *info):
    if not ok:
        raise ValueError(info)


def left(d):
    return 1 <= d <= 4


def active(v):
    return left(v // 10) or left(v % 10)


def successors(v):
    h, e = divmod(v, 10)
    if not active(v):
        return {10 * ((h + 1) % 10) + (e + 1) % 10}
    return {
        10 * ((h + i) % 10) + (e + j) % 10
        for i in [1, 2]
        for j in [0, 1, 2]
        if (i < 2 or h % 2 == 1)
        and (j < 2 or e % 2 == 1)
        and (j <= i if left(h) else j >= 1)
    }


V = range(100)
G = [successors(v) for v in V]


@cache
def budget(v):
    return 1 + max(budget(w) for w in G[v]) if active(v) else 0


@cache
def age(v):
    return 1 + max((age(u) for u in V if active(u) and v in G[u]), default=-1)


def credit():
    c = [0] * 100
    for _ in V:
        d = [max(0, max(c[w] for w in G[v]) + 6 * active(v) - 5) for v in V]
        if c == d:
            return c
        c = d
    raise ValueError("no fixed point")


def graph():
    C = credit()
    for v in V:
        check(age(v) + budget(v) <= 12 and C[v] <= 12, v)
        for w in G[v]:
            check(6 * active(v) + C[w] <= 5 + C[v], v, w)
            if active(v):
                check(age(v) < age(w) and budget(w) < budget(v), v, w)
    A = [age(v) for v in V]
    B = [budget(v) for v in V]
    for key, table in [("age", A), ("budget", B), ("credit", C)]:
        module = "PairRate" if key == "credit" else "PairBounds"
        raw = (
            (P / "lean" / (module + ".lean"))
            .read_text()
            .split("def " + key + " ")[1]
            .split("([")[1]
            .split("]")[0]
        )
        check(table == list(map(int, re.findall(r"[0-9]+", raw))), key)
    check(max(B) == max(A) == 12)
    ends = [v for v in V if A[v] == 12]
    check(ends == [55, 56, 57, 58, 59, 65, 75])
    for v in ends:
        check(not active(v) and not active(next(iter(G[v]))))
    cycle = [
        51,
        62,
        73,
        94,
        15,
        26,
        37,
        48,
        59,
        60,
        71,
        92,
        13,
        23,
        33,
        43,
        53,
        74,
        95,
        6,
        17,
        28,
        39,
        40,
    ]
    check(
        all(w in G[v] for v, w in zip(cycle, cycle[1:] + cycle[:1]))
        and sum(map(active, cycle)) == 20
    )
    print(
        "Graph",
        sum(map(active, V)),
        "active states,",
        sum(len(G[v]) for v in V if active(v)),
        "active edges. Possible terminal pairs",
        ends,
    )
    return B


def ix(x, y):
    check(-55 <= x <= 76 and -76 <= y <= 75, "boundary")
    return 132 * (y + 76) + x + 55


def pair(f):
    return 10 * f[ix(0, 0)] + f[ix(1, 0)]


def trip(f):
    x, y, h = H
    seen = set()
    path = []
    while True:
        p = x, y, h
        check(p not in seen, p)
        seen.add(p)
        path.append(p)
        j = ix(x, y)
        c = f[j]
        f[j] = (c + 1) % 10
        h = (h - 1 if left(c) else h + 1) % 4
        x += (h == 1) - (h == 3)
        y += (h == 0) - (h == 2)
        if (x, y, h) == H:
            return path


def example(t):
    f = bytearray((P / "examples" / f"{t}.bin").read_bytes())
    check(len(f) == 20064 and max(f) < 10)
    lengths = []
    path = [pair(f)]
    for _ in range(12):
        z = trip(f)
        lengths.append(len(z))
        path.append(pair(f))
        check(len(z) > 4 and path[-1] in G[path[-2]], t, path)
    squares = 0
    while not active(pair(f)):
        check(trip(f) == SQUARE, t, squares)
        squares += 1
    check(squares >= 2, t)
    nxt = len(trip(f))
    print(
        t,
        lengths,
        "pairs",
        " ".join(f"{v:02}" for v in path),
        "right squares",
        squares,
        "next",
        nxt,
    )
    return lengths, path, squares, nxt


def main():
    graph()
    L, A, n, _ = example(388970720)
    raw = [
        list(map(int, l.split()))
        for l in (P / "first.txt").read_text().splitlines()[1:]
    ]
    check(
        raw == [[i, 388970720 + sum(L[:i]), A[i]] for i in range(13)]
        and sum(L) == 400
        and n == 6
    )
    with (P / "examples/later.csv").open() as f:
        for r in csv.DictReader(f):
            t = int(r["first"])
            L, A, n, m = example(t)
            check(
                (sum(L) + t, A[0], A[-1], n, m)
                == tuple(
                    int(r[k])
                    for k in [
                        "after",
                        "initial",
                        "final",
                        "forced_squares",
                        "next_length",
                    ]
                )
            )
            check(L == list(map(int, r["lengths"].split())))
    print("All comparisons passed.")


if __name__ == "__main__":
    main()
