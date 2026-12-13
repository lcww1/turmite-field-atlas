"""Offline arithmetic and certificate checks for the family study. No long simulations."""

from pathlib import Path
import sys, hashlib, csv, subprocess

if not __debug__:
    raise RuntimeError("Run Python without -O.")
root = Path(__file__).resolve().parent
for name in ["freeze.sha256", "run.sha256", "interleave.sha256", "SHA256SUMS"]:
    f = root / name
    if name == "SHA256SUMS" and not f.exists():
        continue
    for line in f.read_text().splitlines():
        digest, fn = line.split("  ", 1)
        assert hashlib.sha256((root / fn).read_bytes()).hexdigest() == digest, fn


def load(path):
    with (root / "data" / path).open() as f:
        return list(csv.DictReader(f))


def shift(u, a, b, k=1):
    return u[0] + k * a, u[1] + k * b


def along(s, t, a, b):
    x, y = t[0] - s[0], t[1] - s[1]
    if x * b != y * a:
        return False
    num, den = (x, a) if a else (y, b)
    return num % den == 0 and num // den >= 0


def limits(p, dx, dy, box):
    bounds = []
    for z, d, lo, hi in ((p[0], dx, box[0], box[1]), (p[1], dy, box[2], box[3])):
        assert lo <= z <= hi
        if d:
            bounds.append(((hi if d > 0 else lo) - z) // d)
    return min(bounds) + 1


samples = {(q["word"], q["t"]): q for q in load("samples.csv")}
hits = 0
for r in load("stops.csv"):
    if r["status"] != "highway":
        continue
    w = r["word"]
    m = len(w)
    hits += 1
    q = samples[w, r["t"]]
    steps = load("period/" + w + ".csv")
    seed = load("period/" + w + ".seed.csv")
    assert int(r["seed_sites"]) == len(seed)
    before = {(int(s["x"]), int(s["y"])): int(s["colour"]) for s in seed}
    assert len(before) == len(seed) and all(0 < c < m for c in before.values())
    length = int(r["period"])
    dx = int(r["east"])
    dy = int(r["north"])
    p0 = (int(q["x"]), int(q["y"]))
    d0 = int(q["heading"])
    p = p0
    d = d0
    after = before.copy()
    support = set()
    dirs = []
    assert len(steps) == length
    for i, s in enumerate(steps):
        assert (
            i == int(s["phase"])
            and p == (int(s["x"]), int(s["y"]))
            and d == int(s["incoming_heading"])
        )
        c = after.get(p, 0)
        assert c == int(s["read"])
        support.add(p)
        dirs.append(d)
        after[p] = (c + 1) % m
        d = (d + (1 if w[c] == "R" else -1)) % 4
        p = shift(p, [0, 1, 0, -1][d], [1, 0, -1, 0][d])
    assert p == shift(p0, dx, dy) and d == d0
    assert bytes(dirs) not in bytes(dirs + dirs)[1:-1]
    # The maps can differ only at an old nonzero site or at the preimage of a
    # post-block nonzero site. Restrict equality to the infinite future read set.
    for z in before.keys() | {shift(a, dx, dy, -1) for a in after}:
        if any(along(s, z, dx, dy) for s in support):
            assert before.get(z, 0) == after.get(shift(z, dx, dy), 0)
        else:
            assert z not in before
    box = [
        min(int(q["xmin"]), min(s[0] for s in support)),
        max(int(q["xmax"]), max(s[0] for s in support)),
        min(int(q["ymin"]), min(s[1] for s in support)),
        max(int(q["ymax"]), max(s[1] for s in support)),
    ]
    assert sum(limits(z, dx, dy, box) for z in support) == int(r["ray_checks"])
    box = [min(box[0], p[0]), max(box[1], p[0]), min(box[2], p[1]), max(box[3], p[1])]
    assert sum(
        limits((int(s["x"]), int(s["y"])), dx, dy, box) + 1 for s in steps
    ) == int(r["additive_checks"])
print("Validated repeating-period entrances and all future rays for", hits, "highways.")
subprocess.run(
    [sys.executable, "-B", str(root / "src/analyse.py"), "--check"], check=True
)
print("Verified selection, archived comparisons, growth and forecast tables.")
for script in ("sensitivity.py", "phase_figure.py"):
    subprocess.run(
        [sys.executable, "-B", str(root / "src" / script), "--check"], check=True
    )
print("Verified supplementary board, ledger and phase comparisons.")
pair = load("pair.csv")
assert len(pair) == 18
assert {(int(q["k"]), int(q["t"])) for q in pair} == {
    (k, 10**j) for k in [4, 9, 10] for j in range(6, 12)
}
for q in pair:
    w = "LLLLLLLLRLLR"
    k = int(q["k"])
    assert q["word"] == w[k:] + w[:k]
    cross = samples[q["word"], q["t"]]
    for j in "area width height x y heading xmin xmax ymin ymax".split():
        assert cross[j] == q[j]
print("Verified 18 independent states of the mixed family.")
