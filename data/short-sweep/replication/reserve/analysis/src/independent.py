"""Independent implementation of the fixed-versus-pooled paired comparison.
Recompute both forecasts from the 91 starting areas. Do not use the in-study scores."""

from collections import defaultdict
import csv, math, sys, statistics
from pathlib import Path


def read(p):
    return list(csv.DictReader(open(p)))


a = {
    r["rule"]: r
    for r in read("analysis/input/forecast/analysis/tables/endpoint.csv")
    if r["regime"] == "compact"
}
b = {r["rule"] for r in read("freeze/selection.csv") if r["selected"] == "1"}
reserve = set(a) - b
assert len(reserve) == 69 and len(b) == 22
out = Path(sys.argv[1])
for result in read(out / "decision.csv"):
    h = int(result["horizon"])
    final = defaultdict(list)
    for w in sorted(reserve):
        anchor = Path("freeze/anchors", w)
        old = int(a[w]["area"])
        c = a[w]["orbit"]
        pool = [
            math.log(int(r["area"]) / int(r["old_area"]), 2)
            for r in a.values()
            if r["orbit"] != c
        ]
        include = True
        for i in [j for j in [4, 8] if j <= h]:
            path = Path("runs/blocks") / f"{w}-{i * 5:02}.txt"
            if not path.exists():
                include = False
                break
            receipt = path.read_text().splitlines()
            tag, t, area, x, y, *_ = receipt[0].split()
            if tag not in ("complete", "halfway"):
                include = False
                break
            hs = (
                Path("analysis/checks", str(i) + "T", w, "endpoint.txt")
                .read_text()
                .split()
            )
            assert hs == receipt[0].split()[1:] and int(t) == 10**12 * i
            area = int(area)
            slope = math.log(area / old, 2)
            fill = area / (int(x) * int(y))
            if slope < 0.58 or slope > 0.76 or fill < 0.45:
                include = False
            ratio = float(receipt[1])
            if fill >= 0.9 and ratio < 2:
                ep = next(
                    z
                    for z in read(out / "endpoint.csv")
                    if z["rule"] == w and int(z["horizon"]) == i
                )
                if float(ep["eps4"]) >= 0.1:
                    include = False
            old = area
        if include:
            coeff = int(a[w]["area"]) / old
            factor = h / 2
            err = lambda s: 100 * abs(coeff * math.exp(math.log(factor) * s) - 1)
            final[c].append(err(sum(pool) / len(pool)) - err(2 / 3))
    means = {c: statistics.fmean(v) for c, v in final.items()}
    leave = {c: statistics.fmean(y for k, y in means.items() if k != c) for c in means}
    assert len(means) == int(result["cycles"])
    assert sum(map(len, final.values())) == int(result["matched"])
    for k, z in (
        ("gap", statistics.fmean(means.values())),
        ("drop_min", min(leave.values())),
        ("drop_max", max(leave.values())),
    ):
        assert abs(z - float(result[k])) < 1e-9, (z, k, result)
    for q in read(out / "omissions.csv"):
        if int(q["horizon"]) == h:
            assert abs(leave[q["omit"]] - float(q["pooled_minus_fixed"])) < 1e-9
    print(
        "Confirmed paired comparison and all deletions at",
        h,
        "T",
        len(means),
        statistics.fmean(means.values()),
    )
