"""Generate an exact translated path and finite eight-colour seed for any k."""

import argparse
import collections
import csv
import hashlib
import itertools
import json
from pathlib import Path

here = Path(__file__).resolve().parent
source = "LLRLRRLRLRLLRLRLLRRLLRLLLLLLRLLLLLR"
word = "LLRLRRLR"
directions = [(0, 1), (1, 0), (0, -1), (-1, 0)]


def reference():
    path = here / "trial.csv"
    assert (
        hashlib.sha256(path.read_bytes()).hexdigest()
        == "b9d811c709065d1da6227a0f0044f35f7fd74fd76bf8c5c94a1d157c95661238"
    )
    with path.open() as f:
        records = [list(map(int, x.values())) for x in csv.DictReader(f)]
    q = records[0]
    assert q == [0, -586, 270, 0, 6]
    _, x, y, d, _ = q
    t = ""
    for i, (j, u, v, h, c) in enumerate(records):
        assert (i, x, y, d) == (j, u, v, h)
        t += source[c]
        d = (d + (1 if source[c] == "R" else -1)) % 4
        x += directions[d][0]
        y += directions[d][1]
    assert (x, y, d) == (-588, 272, 0)
    return t


def walk(seq):
    x = y = h = 0
    states = [(x, y, h)]
    for a in seq:
        h = (h + (1 if a == "R" else -1)) % 4
        x += directions[h][0]
        y += directions[h][1]
        states.append((x, y, h))
    assert (x, y, h) == (-2, 2, 0)
    return states


def cut(t, a):
    states = walk(t)
    points = []
    idx = [0]
    for i, ((x, y, h), (u, v, g)) in enumerate(itertools.pairwise(states)):
        if min(x + y, u + v) == a:
            points.append((x, y - a, g))
            idx.append(i + 1)
    idx.append(len(t))
    return points, [t[i:j] for i, j in itertools.pairwise(idx)]


def join(bottom, top):
    assert len(bottom) == len(top) == 17
    return "".join(v if i % 2 else u for i, (u, v) in enumerate(zip(bottom, top)))


def template():
    trial = reference()
    lo, first = cut(trial, 5)
    hi, second = cut(trial, 9)
    assert lo == hi and len(lo) == 16
    small = join(first, second)
    assert len(small) == 272
    t = (here / "target.txt").read_text().strip()
    assert len(t) == 272 and small in t + t
    return small, trial, (t + t).index(small)


def construct(k):
    assert k >= 0
    s, t, _rotation = template()
    a, b = cut(t, 9)
    for _ in range(k):
        c, d = cut(s, 5)
        assert c == a
        s = join(b, d)
    if k == 1:
        assert s == t
    assert len(s) == 272 + 64 * k and (s + s).index(s, 1) == len(s)
    return s


def seed(k):
    t = construct(k)
    points = walk(t)
    bands = collections.defaultdict(list)
    for x, y, h in points[:-1]:
        bands[x + y, x % 2].append(x)
    cells = []
    for (h, r), xs in bands.items():
        assert len(xs) <= 9
        for x in range(min(xs), max(xs) + 1, 2):
            c = sum(a < x for a in xs) % 8
            if c:
                cells.append([x, h - x, c])
    cells.sort()
    return {
        "format": "turmite-golly-state-v1",
        "rule": word,
        "step": 0,
        "head": [0, 0, 0, 1],
        "cells": cells,
    }


def states(k, targets):
    start = seed(k)
    t = construct(k)
    points = walk(t)
    field = collections.Counter({(x, y): c for x, y, c in start["cells"]})
    x = y = d = 0
    code = []
    counts = {(0, 0)}
    for i in range(max(targets) + 1):
        c = field[x, y] % len(word)
        if i in targets:
            state = {
                "format": start["format"],
                "rule": word,
                "step": i,
                "head": [x, y, d, 1],
                "cells": sorted([a, b, h % 8] for (a, b), h in field.items() if h % 8),
            }
            yield state, len(counts)
        q, r = divmod(i, len(t))
        a, b, h = points[r]
        assert (x, y, d) == (a - 2 * q, b + 2 * q, h)
        if q == 0:
            code.append(c)
        else:
            assert c == code[r]
        assert word[c] == t[r]
        field[x, y] += 1
        d = (d + (1 if word[c] == "R" else -1)) % 4
        x += directions[d][0]
        y += directions[d][1]
        counts.add((x, y))


def verify():
    print("Target phase offset", template()[2])
    for k in [0, 1, 2, 3, 4, 8, 16, 64]:
        t = construct(k)
        start = seed(k)
        pts = walk(t)
        heights = [x + y for x, y, d in pts]
        assert min(heights) == -6 and max(heights) == 16 + 4 * k
        assert len({(x + y, x % 2) for x, y, d in pts[:-1]}) == 44 + 8 * k
        st, area = next(states(k, [len(t) * 5]))
        print(k, len(t), len(start["cells"]), st["head"], area)
        assert st["head"] == [-10, 10, 0, 1]
        saved = here / "examples" / f"k{k}.json"
        if saved.is_file():
            assert json.loads(saved.read_text()) == start


if __name__ == "__main__":
    if not __debug__:
        raise ValueError("Run with assertions enabled")
    p = argparse.ArgumentParser()
    p.add_argument("--k", type=int)
    a = p.parse_args()
    if a.k is None:
        verify()
    else:
        print(json.dumps(seed(a.k), separators=(",", ":")))
