"""Recheck the period/displacement/winding screen without an upper cap on the period."""

import csv, sys, gzip, hashlib
from pathlib import Path
from collections import defaultdict

root = Path(__file__).resolve().parents[1]
src = Path(sys.argv[1])
paths = ["highways.csv.gz", "highways_hist.csv.gz", "510M.csv.gz"]
sums = [
    "16ea3c0b32b3d4916eb7a66623e775d57ee093f628b4c497fe4ecbf7d99f9c2b",
    "b7fc836d22094c08129f45110fd493b83b0184dec9269f512016d1bf321d4970",
    "d12c63625037bfb1639b42d3002a302227ddcbfb4b923aaed5eed52bf68d18b1",
]
for name, sha in zip(paths, sums):
    with (src / name).open("rb") as fh:
        assert hashlib.file_digest(fh, "sha256").hexdigest() == sha


def rows(f):
    with f.open() as fp:
        return list(csv.DictReader(fp))


targets = []
found = defaultdict(set)
want = defaultdict(set)
for f in sorted(root.glob("**/data/overview.csv")):
    for d in rows(f):
        w = d["rule"]
        targets.append(
            (
                w,
                int(d["period"]),
                int(d["abs_major"]),
                int(d["abs_minor"]),
                int(d["winding_abs"]),
            )
        )
    if (f.parent / "descriptors.csv").exists():
        for r in rows(f.parent / "descriptors.csv"):
            want[r["rule"], r["source"]].add(int(r["entry"]))
for path in paths[:2]:
    with gzip.open(src / path, "rt") as f:
        for n, row in enumerate(f, 1):
            idx, p, X, Y, H = map(int, row.split()[:5])
            if not X or X != Y:
                continue
            for w, period, x, y, h in targets:
                if (
                    p % period == 0
                    and X == x * (p // period)
                    and Y == y * (p // period)
                    and abs(H) == h * (p // period)
                ):
                    found[w, path].add(idx)
    print(path, n)
for w, *_ in targets:
    for source in paths[:2]:
        print(w, source, len(want[w, source]), len(found[w, source]))
        assert want[w, source] == found[w, source]
