"""Exact transfer from ordered turns to finite seed. No external dependencies."""

import collections
import csv
import gzip
import hashlib
import json
import sys
from pathlib import Path

here = Path(__file__).resolve().parent
corners = [(0, 1), (1, 0), (0, -1), (-1, 0)]


def rotate_min(s):
    # Two-candidate algorithm as in the Highway Atlas shape_geometry.py.
    n = len(s)
    x = s + s
    i, j, h = 0, 1, 0
    while max(i, j) < n and h < n:
        if x[i + h] == x[j + h]:
            h += 1
            continue
        if x[i + h] > x[j + h]:
            i = max(i + h + 1, j + 1)
        else:
            j = max(j + h + 1, i + 1)
        h = 0
    return x[min(i, j) : min(i, j) + n]


def identity(s):
    assert s and set(s) <= {"L", "R"} and (s + s).index(s, 1) == len(s)
    order = min(rotate_min(s), rotate_min(s.translate(str.maketrans("LR", "RL"))))
    return hashlib.sha256(order.encode("ascii")).hexdigest()


def analyse(turns):
    p = len(turns)
    x = y = h = 0
    path = []
    for a in turns:
        path.append((x, y, h))
        h = (h + (1 if a == "R" else -1)) % 4
        x += corners[h][0]
        y += corners[h][1]
    assert h == 0 and (x or y)
    dx, dy = x, y
    # Phase i occurs at z+qD. At z it therefore occurs at time i-qp.
    by = collections.defaultdict(list)
    for i, (x, y, h) in enumerate(path):
        q = y // dy if dy else x // dx
        by[x - q * dx, y - q * dy].append((i - p * q, i, q))
    full = ""
    for a in by.values():
        a.sort()
        s = "".join(turns[i] for t, i, q in a)
        assert full.startswith(s) or s.startswith(full)
        if len(s) > len(full):
            full = s
    assert full.startswith("L")
    return path, (dx, dy), by, full


def fits(w, s):
    return (w * ((len(s) + len(w) - 1) // len(w))).startswith(s)


def choices(w, s):
    table = []
    for j in range(len(s) + 1):
        table.append(
            next(
                a
                for a in range(len(w))
                if all(w[(a + i) % len(w)] == c for i, c in enumerate(s[j:]))
            )
        )
    return table


def minimum(w, turns, info):
    path, (dx, dy), by, s = info
    assert fits(w, s)
    table = {r: choices(w, s[:r]) for r in {len(a) for a in by.values()}}
    cost = 0
    changes = [0] * len(turns)
    for a in by.values():
        m = len(a)
        charges = [int(c != 0) for c in table[m]]
        # At phase zero, a coordinate with index q has exactly j earlier
        # visits when it lies between the jth and (j+1)st levels.
        cost += sum((a[j - 1][2] - a[j][2]) * charges[j] for j in range(1, m))
        for j, (t, i, q) in enumerate(a):
            changes[i] = charges[j + 1] - charges[j]
    assert sum(changes) == 0
    best = cost
    phase = 0
    for i, dc in enumerate(changes, 1):
        cost += dc
        if cost < best:
            best = cost
            phase = i
    assert best >= 0
    seed = {}
    x0, y0, h = path[phase]
    for (x, y), a in by.items():
        levels = [q + int(i < phase) for t, i, q in a]
        assert levels == sorted(levels, reverse=True)
        for j, c in enumerate(table[len(a)][1:-1], 1):
            if c:
                for z in range(levels[j], levels[j - 1]):
                    seed[(x + z * dx - x0, y + z * dy - y0)] = c
    assert len(seed) == best
    return phase, h, seed


def verify(w, turns, phase, h, seed):
    # Independent ray check. Construct turns for one period from the
    # proposed pose, then evaluate per-site future turn requirements for
    # all its translates. The first layer beyond the occupied band has
    # the complete word of each class and all higher layers are identical.
    h0 = h
    x = y = 0
    vis = collections.defaultdict(list)
    for i, c in enumerate(turns[phase:] + turns[:phase]):
        vis[x, y].append(c)
        h = (h + (1 if c == "R" else -1)) % 4
        x += corners[h][0]
        y += corners[h][1]
    assert h == h0 and (x or y)
    base = dict(seed)
    used = set()

    def along(x0, y0):
        return x0 // x if x else y0 // y

    layers = collections.defaultdict(dict)
    for (u, v), a in vis.items():
        q = along(u, v)
        layers[u - q * x, v - q * y][q] = "".join(a)
    for (u, v), g in layers.items():
        req = ""
        for j in range(min(g), max(g) + 1):
            req = g.get(j, "") + req
            site = (u + j * x, v + j * y)
            start = seed.get(site, 0)
            if start:
                used.add(site)
                assert not fits(w, req)
            assert fits(w[start:] + w[:start], req)
        assert fits(w, req)
    assert used == set(base)
    return x, y


def run():
    sys.setrecursionlimit(10000)
    csv.field_size_limit(2000000)
    with gzip.open(here / "orders.csv.gz", "rt") as f:
        rows = list(csv.DictReader(f))
    ids = set()
    seeds = {}
    summary = []
    targets = [
        "LLRLRRLR",
        "LLRLRRLRL",
        "LLRLRRLRLL",
        "LLRLRRLRLLL",
        "LLRLRRLRLLLL",
        "LLRLRRLRLLLLRRRR",
        "LLRLRRLRLLLLRRRRRRLLLLRLRRLLRRRRLRR",
    ]
    for idx, r in enumerate(rows, 1):
        t = r["turns"]
        key = identity(t)
        assert key not in ids
        ids.add(key)
        info = analyse(t)
        _path, (dx, dy), by, pref = info
        assert fits(r["word"], pref)
        rec = {
            "route": idx,
            "source": r["source"],
            "trial": r["id"],
            "period": len(t),
            "dx": dx,
            "dy": dy,
            "sites": len(by),
            "prefix": pref,
            "order": key,
        }
        for w in targets:
            if not fits(w, pref):
                continue
            phase, h, seed = minimum(w, t, info)
            assert verify(w, t, phase, h, seed) == (dx, dy)
            rec["seed_" + str(len(w))] = len(seed)
            seeds.setdefault(w, {})[str(idx)] = [
                phase,
                h,
                [[x, y, c] for (x, y), c in sorted(seed.items())],
            ]
        summary.append(rec)
    print(len(summary), "orders")
    for w in targets:
        sel = [r for r in summary if fits(w, r["prefix"])]
        print(
            w,
            len(sel),
            len({r["period"] for r in sel}),
            sum(r["period"] == 272 for r in sel),
        )
    return summary, seeds, targets


def check():
    import io

    summary, seeds, targets = run()
    text = io.StringIO()
    out = csv.DictWriter(
        text,
        fieldnames=list(summary[0])[:9] + ["seed_" + str(len(w)) for w in targets],
        lineterminator="\n",
    )
    out.writeheader()
    out.writerows(summary)
    data = json.dumps(seeds, separators=(",", ":"), sort_keys=True).encode()
    print("long", [r for r in summary if r["period"] == 197076])
    if "--write" in sys.argv:
        (here / "transfer.csv").write_text(text.getvalue())
        (here / "seeds.json.gz").write_bytes(gzip.compress(data, mtime=0))
    assert (here / "transfer.csv").read_text() == text.getvalue()
    assert gzip.decompress((here / "seeds.json.gz").read_bytes()) == data


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    check()
