#!/usr/bin/env python3
"""Finite certificate for LRRRRLLR. Use Python 3 on the rim from entrance.cpp."""

import collections
import gzip
import hashlib
import mmap
import sys
from pathlib import Path

L, R, B, U = -20448, 20467, -20460, 20444
X, Y, D = 13857, 20425, 0
T, A = 14997281622, 1669590584
steps = 6223630
s = 19
w = 2 * s
cx, cy = 4000, -8000
W = R - L + 1
H = U - B + 1
dx = (0, 1, 0, -1)
dy = (1, 0, -1, 0)
turn = (-1, 1, 1, 1, 1, -1, -1, 1)


def require(ok, *notes):
    if not ok:
        raise ValueError(notes)


def rim(j):
    if j < B + 96 or j > U - 96:
        return [(L, R + 1)]
    return [(L, L + 96), (R - 95, R + 1)]


def at(i, j):
    return (j - B) * W + i - L


def images(v, cut):
    if v < cut:
        return (v - s,)
    if v >= cut + w:
        return (v + s,)
    return (v - s, v + s)


def check(raw):
    print("rim SHA256", hashlib.sha256(raw).hexdigest())
    # In these two maps 0 means unspecified, 1 virgin and 8+c visited.
    old = mmap.mmap(-1, W * H)
    field = mmap.mmap(-1, W * H)
    needed = mmap.mmap(-1, W * H)
    pos = 0
    require(not (set(raw) - {0, *range(8, 16)}), "bad encoding")
    raw = raw.replace(b"\x00", b"\x01")
    for j in range(B, U + 1):
        for a, b in rim(j):
            z = at(a, j)
            old[z : z + b - a] = field[z : z + b - a] = raw[pos : pos + b - a]
            pos += b - a
    require(pos == len(raw), "rim length")
    x, y, d = X, Y, D
    require(field[at(x, y)] == 8, "initial head")
    fresh = strip_fresh = strip_steps = 0
    entry = None
    passages = collections.Counter()
    box = [L + s, R - s, B + s, U - s]
    growth = []
    # Charge new cells on first departure and finally include the last head.
    for t in range(steps):
        require(L <= x <= R and B <= y <= U, "escaped envelope", t, x, y)
        horizontal = cx <= x < cx + w
        vertical = cy <= y < cy + w
        require(not (horizontal and vertical), "central tile", t)
        strip = horizontal or vertical
        if strip and entry is None:
            k = x - cx if horizontal else y - cy
            require(
                (horizontal and ((k == 0 and d == 1) or (k == w - 1 and d == 3)))
                or (vertical and ((k == 0 and d == 0) or (k == w - 1 and d == 2))),
                "entry",
                t,
                x,
                y,
                d,
            )
            entry = (t, x, y, d)
        if not strip and entry is not None:
            started, i, j, e = entry
            require(
                (x, y, d) == (i + w * dx[e], j + w * dy[e], e),
                "crossing",
                entry,
                t,
                x,
                y,
                d,
            )
            require(t - started == 76, "strip duration", entry, t)
            passages[e] += 1
            entry = None
        z = at(x, y)
        a = field[z]
        require(a != 0, "unspecified read", t, x, y)
        needed[z] = 1
        virgin = a == 1
        c = 0 if virgin else a & 7
        fresh += virgin
        if strip:
            strip_fresh += virgin
            strip_steps += 1
        field[z] = 8 + ((c + 1) & 7)
        d = (d + turn[c]) % 4
        x += dx[d]
        y += dy[d]
        if x < box[0] or x > box[1] or y < box[2] or y > box[3]:
            require(
                not strip and not (cx <= x < cx + w or cy <= y < cy + w),
                "box change in a strip",
            )
            growth.append(d)
        if x < box[0]:
            box[0] = x
        if x > box[1]:
            box[1] = x
        if y < box[2]:
            box[2] = y
        if y > box[3]:
            box[3] = y
    require(entry is None and (x, y, d) == (X + s, Y + s, D), "exit", x, y, d)
    require(growth == [3, 2, 1, 0] * 19, "lap order")
    require(box == [L, R, B, U], "bounding box", box)
    z = at(x, y)
    require(field[z] != 0, "unknown endpoint")
    needed[z] = 1
    if field[z] == 1:
        field[z] = 8
        fresh += 1
    print("exit", T + steps, x, y, d, "area", A + fresh, "box", W, H)
    print(
        "passages NESW",
        *[passages[i] for i in range(4)],
        "strip moves",
        strip_steps,
        "new",
        strip_fresh,
    )
    require(
        fresh == 3107716
        and strip_steps == 5776
        and strip_fresh == 2888
        and all(passages[i] == 19 for i in range(4)),
        "counts",
    )
    # Close reads under expansion. For every z in P, E(z) must have the
    # original value of z after the trace. In-envelope successors belong
    # to P too. Depth to the nearest edge strictly decreases by 19.
    comparisons = outside = sites = 0
    for depth in reversed(range(96)):

        def perimeter(depth=depth):
            for i in range(L + depth, R - depth + 1):
                yield i, B + depth
                yield i, U - depth
            for j in range(B + depth + 1, U - depth):
                yield L + depth, j
                yield R - depth, j

        for i, j in perimeter():
            z = at(i, j)
            if not needed[z]:
                continue
            sites += 1
            require(old[z] != 0, "missing dependency")
            for m in images(i, cx):
                for n in images(j, cy):
                    comparisons += 1
                    require(
                        min(m - L, R - m, n - B, U - n) == depth - s,
                        "nondecreasing depth",
                    )
                    if L <= m <= R and B <= n <= U:
                        target = at(m, n)
                        needed[target] = 1
                        a = field[target]
                    else:
                        outside += 1
                        a = 1
                    require(a == old[z], "future mismatch", i, j, old[z], m, n, a)
    print("closed domain", sites, "comparisons", comparisons, "outside", outside)
    print("PASS")


if __name__ == "__main__":
    f = Path(sys.argv[1])
    check(gzip.decompress(f.read_bytes()) if f.suffix == ".gz" else f.read_bytes())
