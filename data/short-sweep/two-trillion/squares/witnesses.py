"""Match an independently generated replay against the earlier clock samples."""

import csv, os, re, gzip, hashlib
from pathlib import Path


def rows(path):
    with open(path) as f:
        return list(csv.DictReader(f))


def stream(path):
    return {int(r["t"]): {k: int(v) for k, v in r.items()} for r in rows(path)}


def dimensions(r):
    return (r["area"], r["east"] - r["west"] + 1, r["north"] - r["south"] + 1)


root = Path(os.environ["D"])
historical = Path(os.environ["H"]) / "LRRRLR/hunt.log"
samples = rows(root / "samples.csv")
d = stream("six.csv")
h = stream("eight.csv")
for tag, data in [("LRRRLR", d), ("LRRRRLLR", h)]:
    matched = 0
    for q in samples:
        if q["rule"] == tag:
            t = int(q["moves"])
            expected = tuple(int(q[k]) for k in ("visited", "width", "height"))
            assert dimensions(data[t]) == expected, (
                tag,
                t,
                dimensions(data[t]),
                expected,
            )
            matched += 1
    print(tag, matched, "earlier trajectory measurements matched")
with gzip.open(root / "trillion/square/audit/anchors.txt.gz", "rt") as f:
    visited = set()
    poses = 0
    for row in f:
        t, a, w, z, x, y = map(int, row.split())
        assert (a, w, z) == dimensions(h[t]), (t, a, w, z, dimensions(h[t]))
        if x != 999999:
            assert (x, y) == (h[t]["x"], h[t]["y"])
            poses += 1
        visited.add(t)
print(
    "Eight-letter trajectory clocks",
    len(visited),
    "including",
    poses,
    "positions matched",
)
with open(historical) as f, open("heartbeats.csv", "w") as target:
    out = csv.writer(target, lineterminator="\n")
    out.writerow(
        ["t", "displayed_t", "displayed_area", "area", "width", "height", "x", "y"]
    )
    seen = set()
    total = changed = negatives = 0
    for line in f:
        if "heartbeat step" not in line:
            continue
        m = re.search(
            r"heartbeat step (\S+).*?track (-?\d+)  bbox (\d+)x(\d+).*?head \((-?\d+),(-?\d+)\)",
            line,
        )
        assert m, line
        stamp = float(m[1])
        t = round(stamp / 2**30) * 2**30
        assert abs(t - stamp) <= 500001
        displayed, w, z, x, y = map(int, m.groups()[1:])
        r = d[t]
        assert (w, z, x, y) == (*dimensions(r)[1:], r["x"], r["y"])
        assert (r["area"] + 2**31) % 2**32 - 2**31 == displayed
        total += 1
        if t not in seen:
            out.writerow([t, m[1], displayed, r["area"], w, z, x, y])
            changed += displayed != r["area"]
            negatives += displayed < 0
        seen.add(t)
print(
    "Six-letter heartbeat lines",
    total,
    "distinct",
    len(seen),
    "wrapped signed counters",
    changed,
    "negative",
    negatives,
)
for p in (
    historical,
    root / "samples.csv",
    root / "trillion/square/audit/anchors.txt.gz",
):
    print(p.name, hashlib.sha256(p.read_bytes()).hexdigest())
