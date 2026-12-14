"""Check the stable translated reads, measure physical sites and required prefixes."""

import collections
import csv
import gzip
import hashlib
import itertools
import json
import math
import sys
from pathlib import Path


def inspect(p):
    word = "LLRLRRLRLLLLRRRRRRLLLLRLRRLLRRRRLRR"
    assert len(word) == 35

    def rep(z):
        x, y = z
        return x + y, y % 192

    classes = collections.defaultdict(list)
    edges = set()
    winding = 0
    with gzip.open(p, "rt") if p.suffix == ".gz" else p.open() as f:
        pts = [tuple(map(int, r.values())) for r in csv.DictReader(f)]
    assert len(pts) == 197076
    _, a, b, h, c = pts[0]
    assert (a, b, h, c) == (-138, 192, 0, 9)
    pts.append((197076, a - 192, b + 192, h, c))
    for i, ((phase, x, y, d, c), (j, u, v, e, t)) in enumerate(itertools.pairwise(pts)):
        assert i == phase and j == i + 1
        spin = 1 if word[c] == "R" else -1
        assert (
            e == (d + spin) % 4
            and (u - x, v - y) == [(0, 1), (1, 0), (0, -1), (-1, 0)][e]
        )
        winding += spin
        classes[rep((x, y))].append((i - (y // 192) * 197076, c, spin))
        edges.add((*rep(min((x, y), (u, v))), int(x == u)))
    assert winding % 4 == 0
    winding //= 4
    maxread = max(map(len, classes.values()))
    prefix = (word * math.ceil(maxread / len(word)))[:maxread]
    allcounts = collections.Counter()
    for rs in classes.values():
        rs.sort()
        assert len({t for t, c, sp in rs}) == len(rs)
        for count, (t, c, sp) in enumerate(rs):
            assert count % 35 == c and ("R" if sp == 1 else "L") == prefix[count]
        allcounts[len(rs)] += 1
    spatial = next(
        s
        for s in range(1, 193)
        if 192 % s == 0 and all((d, (v + s) % 192, o) in edges for d, v, o in edges)
    )
    possible = {
        l: prefix[:l]
        for l in range(1, len(prefix) + 1)
        if all(c == prefix[i % l] for i, c in enumerate(prefix))
    }
    minimal = [i for i, x in possible.items() if (x + x).index(x, 1) == i]
    return {
        "rule": word,
        "period": 197076,
        "east": -192,
        "north": 192,
        "winding": winding,
        "visits": dict(sorted(allcounts.items())),
        "sites": len(classes),
        "edges": len(edges),
        "spatial": spatial,
        "max_read_count": maxread,
        "required_prefix": prefix,
        "compatible_lengths": list(possible),
        "primitive_lengths": minimal,
        "sha256": hashlib.sha256(
            gzip.decompress(p.read_bytes()) if p.suffix == ".gz" else p.read_bytes()
        ).hexdigest(),
    }


def archives(r, path):
    for name in ("highways.csv.gz", "highways_hist.csv.gz"):
        matches = []
        partial = 0
        with gzip.open(path / name, "rt") as f:
            for n, line in enumerate(f, 1):
                i, p, a, b, w = map(int, line.split()[:5])
                if p > 0 and p % 197076 == 0 and a == b == 192 * (p // 197076):
                    partial += 1
                    if abs(w) == abs(r["winding"]) * (p // 197076):
                        matches.append([i, p, a, b, w])
        print(
            name,
            n,
            partial,
            len(matches),
            matches[:3],
            hashlib.sha256((path / name).read_bytes()).hexdigest(),
            flush=True,
        )


if __name__ == "__main__":
    if not __debug__:
        raise ValueError("Enable assertions")
    data = inspect(Path(sys.argv[1]))
    print(json.dumps(data, indent=2), flush=True)
    if len(sys.argv) > 2:
        archives(data, Path(sys.argv[2]))
