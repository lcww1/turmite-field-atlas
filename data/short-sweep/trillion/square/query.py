#!/usr/bin/env python3
"""Exact clocks after the certified entrance. See PROOF.md. Standard library."""

import csv
import gzip
import hashlib
import mmap
import sys
from pathlib import Path

from check import (
    A,
    B,
    H,
    L,
    R,
    T,
    U,
    W,
    X,
    Y,
    at,
    cx,
    cy,
    dx,
    dy,
    require,
    rim,
    steps,
    turn,
)


def clock(n):
    return T + steps * n + 2888 * n * (n - 1)


def area(n):
    return A + 3107716 * n + 1444 * n * (n - 1)


def block(t):
    require(t >= T, "before entrance", t)
    a, b = 0, 1
    while clock(b) <= t:
        b *= 2
    while b > a + 1:
        j = (a + b) // 2
        if clock(j) <= t:
            a = j
        else:
            b = j
    return a


def field():
    raw = gzip.decompress(Path(__file__).with_name("rim.bin.gz").read_bytes())
    require(
        hashlib.sha256(raw).hexdigest()
        == "456b63b27c508fa078c6127455dbacf4388370babc04700fd0bca3d353fb22e1",
        "wrong rim",
    )
    g = mmap.mmap(-1, W * H)
    p = 0
    for y in range(B, U + 1):
        for a, b in rim(y):
            j = at(a, y)
            g[j : j + b - a] = raw[p : p + b - a]
            p += b - a
    return g


def segment(x, y):
    if cx <= x < cx + 38:
        return 1
    if cy <= y < cy + 38:
        return 2
    return 0


def trace():
    g = field()
    x, y, d = X, Y, 0
    l, r, b, u = L + 19, R - 19, B + 19, U - 19
    fresh = t = ts = ns = 0
    while t < steps:
        strip = segment(x, y)
        start = (t, fresh, x, y, d, l, r, b, u, ts, ns)
        while t < steps and segment(x, y) == strip:
            z = at(x, y)
            c = g[z] & 7
            fresh += g[z] == 0
            d = (d + turn[c]) % 4
            g[z] = 8 + ((c + 1) & 7)
            x += dx[d]
            y += dy[d]
            t += 1
            if x < l:
                l = x
            if x > r:
                r = x
            if y < b:
                b = y
            if y > u:
                u = y
        length = t - start[0]
        gain = fresh - start[1]
        if strip:
            require(
                length == 76 and gain == 38, "strip length or area", start, length, gain
            )
            ts += length
            ns += gain
        yield start, strip, length, gain
    require(
        (t, fresh + int(g[at(x, y)] == 0), ts, ns) == (steps, 3107716, 5776, 2888),
        "trace totals",
    )


def query(times):
    todo = {t: block(t) for t in times}
    for start, strip, length, gain in trace():
        offset, added, x, y, d, l, r, b, u, ts, ns = start
        for t, n in list(todo.items()):
            if isinstance(n, tuple):
                continue
            local = t - clock(n) - offset - ts * n
            if not 0 <= local < length * (n + 1 if strip else 1):
                continue
            replica, j = divmod(local, length)
            todo[t] = (start, strip, replica, j, n, gain)
    wanted = {}
    for t, (start, strip, replica, j, n, gain) in todo.items():
        wanted.setdefault(start[0] + j, []).append((t, n, strip, replica, start, gain))
    # Revisit the reference block in physical order. Record the original
    # state on entry to each requested cell, before turning.
    g = field()
    x, y, d = X, Y, 0
    l, r, b, u = L + 19, R - 19, B + 19, U - 19
    fresh = 0
    ans = {}
    for i in range(steps):
        z = at(x, y)
        c = g[z] & 7
        if i in wanted:
            for t, n, strip, k, start, gain in wanted[i]:
                shift = 19 * n
                sx = shift if x >= cx + 38 else -shift
                sy = shift if y >= cy + 38 else -shift
                if strip:
                    # Each strip is traversed in the incoming direction.
                    if strip == 1:
                        sx = (38 * k - shift) * dx[start[4]]
                    else:
                        sy = (38 * k - shift) * dy[start[4]]
                seen = area(n) + fresh + n * start[-1] + k * gain + int(g[z] == 0)
                ans[t] = (
                    t,
                    seen,
                    r - l + 1 + 2 * shift,
                    u - b + 1 + 2 * shift,
                    x + sx,
                    y + sy,
                    d,
                    c,
                    n,
                )
        fresh += g[z] == 0
        d = (d + turn[c]) % 4
        g[z] = 8 + ((c + 1) & 7)
        x += dx[d]
        y += dy[d]
        if x < l:
            l = x
        if x > r:
            r = x
        if y < b:
            b = y
        if y > u:
            u = y
    return [ans[t] for t in times]


if __name__ == "__main__":
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow("moves,visited,width,height,x,y,heading,read,block".split(","))
    writer.writerows(query([int(t) for t in sys.argv[1:]]))
