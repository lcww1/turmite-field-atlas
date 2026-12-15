"""Independent sensitivity test after a cell-guard stop. Never edits the primary table."""

from pathlib import Path
from statistics import mean
from collections import defaultdict
import csv, math, sys
import review

if not __debug__:
    raise RuntimeError("Enable assertions")
d = Path("analysis/guard")
w = "LRLRLRRL"
receipt = Path(f"runs/blocks/{w}-40.txt").read_text().splitlines()
assert receipt[0].split()[0] == "cell_guard"
_, t, area, *_ = receipt[0].split()
t = int(t)
area = int(area)
g = (d / "guard.audit").read_text().splitlines()
a = (d / "extra.audit").read_text().splitlines()
assert g[5:] == a[5:-1] == Path("runs/records", w + ".samples").read_text().splitlines()
assert g[4].split()[:3] == [w, str(t), str(area)] and int(g[4].split()[4]) > 1048576
assert len(a[5:]) == 99 and len(g[5:]) == 98
end = list(map(int, a[-1].split()))
assert end[0] == 8000000000000 and 2000000000 <= end[1] < 2050000000
assert end == list(map(int, (d / "extension.log").read_text().splitlines()[-1].split()))
review.validate(end)
shape = review.recount(w, 8, end, (d / "endpoint.sha256").read_text().strip(), p=d)
A = end[1]
h = next(
    r
    for r in review.read(Path("analysis/tables/endpoint.csv"))
    if r["rule"] == w and r["horizon"] == "4"
)
assert h["regime"] == "compact"
f = A / (end[2] * end[3])
s = math.log2(A / int(h["area"]))
assert (
    not (f >= 0.9 and shape["circ4"] < 2 and shape["eps4"] >= 0.10)
    and 0.58 <= s <= 0.76
    and f >= 0.45
)
p = next(r for r in review.read(Path("freeze/predictions.csv")) if r["rule"] == w)
grp = defaultdict(list)
org = review.read(Path("analysis/tables/endpoint.csv"))
old = {r["rule"] for r in org if r["horizon"] == "4" and r["regime"] == "compact"}
for r in org:
    if r["horizon"] == "8" and r["rule"] in old and r["regime"] == "compact":
        assert r["rule"] != w
        grp[r["orbit"]].append([abs(float(r["error_" + m])) for m in review.models])
grp[p["cycle"]].append([100 * abs(float(p[m + "_8T"]) / A - 1) for m in review.models])
ds = {c: mean(z[0] - z[1] for z in v) for c, v in grp.items()}
drop = [mean(x for c, x in ds.items() if c != j) for j in ds]
out = dict(
    rule=w,
    primary_stop=t,
    primary_area=area,
    secondary_clock=end[0],
    secondary_area=A,
    fill=f,
    beta=s,
    **shape,
)
out.update(
    {
        m: mean(mean(z[i] for z in v) for v in grp.values())
        for i, m in enumerate(review.models)
    }
)
out.update(
    words=sum(map(len, grp.values())),
    cycles=len(grp),
    gap=mean(ds.values()),
    drop_min=min(drop),
    drop_max=max(drop),
)
print(out)
if "--write" in sys.argv:
    with open(d / "sensitivity.csv", "w") as fh:
        cw = csv.DictWriter(fh, fieldnames=list(out), lineterminator="\n")
        cw.writeheader()
        cw.writerow(out)
else:
    rec = review.read(d / "sensitivity.csv")[0]
    for k, v in out.items():
        assert str(v) == rec[k] or math.isclose(float(v), float(rec[k]), abs_tol=1e-10)
