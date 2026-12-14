"""Reproduce from the public two-trillion study or the retained input extracts."""

from pathlib import Path
from hashlib import sha256
import csv, sys, math, statistics
from decimal import Decimal, getcontext

getcontext().prec = 52
D = Path(sys.argv[1])
out = Path(sys.argv[2])


def read(p):
    with p.open() as f:
        return list(csv.DictReader(f))


allrows = read(D / "forecast/analysis/tables/endpoint.csv")
base = {r["rule"]: r for r in allrows if r["regime"] == "compact"}
stops = {r["rule"]: r for r in read(D / "forecast/analysis/tables/stops.csv")}


def key(w):
    return sha256(w.encode("ascii")).hexdigest()


cycles = sorted({v["orbit"] for v in base.values()}, key=lambda w: (len(w), w))
assert len(cycles) == 22 and len(base) == 91
words = []
rows = []
for c in cycles:
    pool = sorted([w for w in base if base[w]["orbit"] == c], key=lambda w: (key(w), w))
    w = pool[0]
    for i, v in enumerate(pool):
        rows.append(dict(rule=v, orbit=c, digest=key(v), selected=int(i == 0)))
    r = base[w]
    a, b = int(r["old_area"]), int(r["area"])
    hist = (D / "forecast/depth/records" / (w + ".samples")).read_text()
    assert len(hist.strip().splitlines()) == 83
    assert [
        int(z.split()[1])
        for z in hist.splitlines()
        if int(z.split()[0]) in (10**12, 2 * 10**12)
    ] == [a, b]
    z = stops[w]
    assert int(z["terminal_area"]) == b and z["status"] == "complete"
    others = [t for t in base.values() if t["orbit"] != c]
    exps = dict(
        pooled=statistics.mean(
            math.log2(int(v["area"]) / int(v["old_area"])) for v in others
        ),
        fixed=2 / 3,
        own=math.log2(b / a),
        decade=statistics.mean(float(v["prior_decade"]) for v in others),
    )
    assert abs(exps["own"] - float(r["doubling_beta"])) < 1e-13
    preds = {
        f"{k}_{t}T": b * ((t / 2) ** val) for t in (4, 8) for k, val in exps.items()
    }
    words.append(
        dict(
            rule=w,
            orbit=c,
            area1=a,
            area2=b,
            sha256=z["terminal_sha256"],
            others=len(others),
            **exps,
            **preds,
        )
    )
    clocks = [round(2 * 10**12 * Decimal(2) ** (Decimal(j) / 8)) for j in range(1, 17)]
    (out / "anchors" / w).write_text(hist + "".join(str(t) + "\n" for t in clocks))
for s, t in [("predictions", words), ("selection", rows)]:
    with (out / (s + ".csv")).open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(t[0].keys()), lineterminator="\n")
        writer.writeheader()
        writer.writerows(t)
print(len(words), "selected from", len(base), "compact starts")
