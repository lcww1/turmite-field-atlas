"""Reconstruct the finite witnesses for the four *older* Field Atlas checks."""

import csv, gzip, json, os, hashlib
from pathlib import Path

D = Path(os.environ["D"]) / "trillion"
delta = [(0, 1), (1, 0), (0, -1), (-1, 0)]


def records(p):
    with p.open() as f:
        return list(csv.DictReader(f))


def path8(lo, hi):
    raw = gzip.decompress((D / "square/rim.bin.gz").read_bytes())
    l, r, b, u = -20448, 20467, -20460, 20444
    w = r - l + 1
    cells = bytearray(raw)

    def index(i, j):
        assert l <= i <= r and b <= j <= u
        if j < b + 96:
            return (j - b) * w + i - l
        if j > u - 96:
            return len(raw) - (u - j + 1) * w + i - l
        assert i < l + 96 or i > r - 96
        return w * 96 + (j - b - 96) * 192 + (i - l if i < l + 96 else 191 - (r - i))

    x, y, d = 13857, 20425, 0
    for step in range(14997281622, hi + 1):
        i = index(x, y)
        c = cells[i] % 8
        if step >= lo:
            yield x, y, d, c
        d = (d + (-1 if "LRRRRLLR"[c] == "L" else 1)) % 4
        cells[i] = (c + 1) % 8
        x += delta[d][0]
        y += delta[d][1]


def path_highway(w, lo, hi):
    hs = next(r for r in records(D / "late/highways.csv") if r["rule"] == w)
    assert int(hs["full"]) == lo
    seq = records(D / "late" / f"{w}.csv")
    for i in range(hi - lo + 1):
        k, j = divmod(i, len(seq))
        r = seq[j]
        yield (
            int(r["x"]) + k * int(hs["east"]),
            int(r["y"]) + k * int(hs["north"]),
            int(r["incoming_heading"]),
            int(r["read"]),
        )


for w in ("LRRRRLLR", "LRLRL", "LRRLR", "LRRLRRRL"):
    src = D / "late/golly" / w
    seed = json.loads((src / "seed.json").read_text())
    checks = {int(r["moves"]): r["state_sha256"] for r in records(src / "matched.csv")}
    lo = seed["step"]
    hi = max(checks)
    g = {(x, y): v for x, y, v in seed["cells"]}
    x, y, d, s = seed["head"]
    positions = path8(lo, hi) if w == "LRRRRLLR" else path_highway(w, lo, hi)
    for t in range(lo, hi + 1):
        read = g.get((x, y), 0)
        assert (x, y, d, read) == next(positions)
        if t in checks:
            state = dict(
                format=seed["format"],
                rule=w,
                head=[x, y, d, 1],
                step=t,
                cells=sorted(
                    ([p, q, v] for (p, q), v in g.items() if v),
                    key=lambda a: (a[1], a[0]),
                ),
            )
            raw = json.dumps(state, separators=(",", ":"), sort_keys=True) + "\n"
            assert hashlib.sha256(raw.encode()).hexdigest() == checks[t]
        g[x, y] = (read + 1) % len(w)
        d = (d + (1 if w[read] == "R" else -1)) % 4
        x += delta[d][0]
        y += delta[d][1]
    print(
        w,
        "recorded full state hashes",
        len(checks),
        "head and read samples",
        hi - lo + 1,
        "matched",
    )
