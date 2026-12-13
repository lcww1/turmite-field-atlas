"""Recompute all classifications and comparisons from the tabulated observations."""

from pathlib import Path
import math, csv, sys, io
from statistics import fmean, median
from collections import Counter, defaultdict
from select_panel import gen, phases

root = Path(__file__).resolve().parent.parent
data = root / "data"
derived = root / "derived"
checking = "--check" in sys.argv
if not checking:
    derived.mkdir(exist_ok=True)


def load(name):
    with (data / (name + ".csv")).open() as f:
        return list(csv.DictReader(f))


def table(name, rows):
    f = io.StringIO()
    z = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator="\n")
    z.writeheader()
    z.writerows(rows)
    p = derived / (name + ".csv")
    if checking:
        assert p.read_text() == f.getvalue(), name
    else:
        p.write_text(f.getvalue())


def byword(name):
    rows = load(name)
    d = {r["word"]: r for r in rows}
    assert len(rows) == len(d)
    return d


def family(w):
    return min(phases(w))


def group(words):
    g = defaultdict(list)
    for w in words:
        g[family(w)].append(w)
    return g


def dec(x):
    return format(x, ".10f")


frozen = gen()
assert load("panel") == [{k: str(v) for k, v in q.items()} for q in frozen]
panel, gaps, old, prior, last, check = map(
    byword, ("panel", "gaps", "sides", "before", "stops", "checks")
)
assert (
    len(panel) == 138
    and len(gaps) == 38
    and len(old) == 702
    and not set(old) & set(gaps)
)
assert (
    len(prior) == 176
    and panel.keys() | gaps.keys() == prior.keys() == last.keys() == check.keys()
)
for w, r in gaps.items():
    assert family(w) == r["cycle"]
samples = defaultdict(dict)
for row in load("samples"):
    w = row.pop("word")
    a = {k: int(v) for k, v in row.items()}
    t = a["t"]
    assert t > max(samples[w], default=0)
    assert a["xmin"] <= a["x"] <= a["xmax"] and a["ymin"] <= a["y"] <= a["ymax"]
    assert (
        0 <= a["heading"] < 4
        and (a["heading"] - t) % 2 == 0
        and (a["x"] + a["y"] - t) % 2 == 0
    )
    assert (
        a["width"] == a["xmax"] - a["xmin"] + 1
        and a["height"] == a["ymax"] - a["ymin"] + 1
    )
    assert 1 <= a["area"] <= min(t + 1, a["width"] * a["height"])
    if samples[w]:
        q = samples[w][max(samples[w])]
        assert 0 <= a["area"] - q["area"] <= t - q["t"]
        for k in ("width", "height", "xmax", "ymax", "tiles", "cold_bytes", "reloaded"):
            assert q[k] <= a[k]
        for k in ("xmin", "ymin"):
            assert q[k] >= a[k]
    samples[w][t] = a
for w, r in last.items():
    t = int(r["t"])
    assert max(samples[w]) == t
    assert all(10**k in samples[w] for k in range(6, 12) if 10**k <= t)
    q = check[w]
    u = int(q["t"])
    assert u == (t if r["status"] == "highway" else 10**6)
    assert all(int(v) == samples[w][u][k] for k, v in q.items() if k != "word"), w
    if r["status"] == "complete":
        assert t == 10**11 and not r["period"]
    else:
        assert (
            r["status"] == "highway"
            and int(r["path"]) <= int(r["pose"]) <= int(r["full"]) <= t
        )
        assert 1 <= int(r["period"]) <= 65536 and (int(r["east"]) or int(r["north"]))
    if prior[w]["period"]:
        assert (r["period"], r["east"], r["north"]) == tuple(
            prior[w][k] for k in ("period", "dx", "dy")
        ), w


# Reflection sends McNamara x (east), y (south) to -x, -y. On escape the source
# reports only occupied in-grid locations. A budget stop includes the arrival.
def boundary(a):
    for size in (8192, 16384, 32768, 65536):
        half = size // 2
        for k, high, low, heading in [
            ("x", "xmax", "xmin", 1),
            ("y", "ymax", "ymin", 0),
        ]:
            if a[k] == a[high] == half + 1 and a["heading"] == heading:
                return k, size
            if a[k] == a[low] == -half and a["heading"] == (heading + 2) % 4:
                return k, size
    raise AssertionError(a)


audit = []
for q in load("anchors"):
    w = q["word"]
    t = int(q["steps"])
    a = samples[w].get(t)
    if not a:
        assert last[w]["status"] == "highway" and int(last[w]["t"]) < t
        audit.append(
            dict(
                word=w,
                t=t,
                source_stop=q["stop"],
                width="",
                height="",
                axis="",
                board="",
                status="later_than_witness",
            )
        )
        continue
    tag = "direct"
    axis = size = ""
    if q["stop"] == "escaped":
        axis, size = boundary(a)
        tag = "omit_escape_arrival"
    assert int(q["width"]) == a["width"] - int(axis == "x") and int(q["height"]) == a[
        "height"
    ] - int(axis == "y"), (w, q, a)
    audit.append(
        dict(
            word=w,
            t=t,
            source_stop=q["stop"],
            width=a["width"],
            height=a["height"],
            axis=axis,
            board=size,
            status=tag,
        )
    )
table("anchor_check", audit)
print("Source comparisons", len(audit), Counter(q["status"] for q in audit))
allboxes = {
    w: {k: int(q["side" + str(k)]) for k in range(8, 12)} for w, q in old.items()
}
for w, a in samples.items():
    allboxes[w] = {
        k: max(a[10**k]["width"], a[10**k]["height"])
        for k in range(6, 12)
        if 10**k in a
    }


def slope(w, k=11):
    return math.log10(allboxes[w][k] / allboxes[w][k - 1])


def label(w, k=11, cut=0.2):
    return "slow" if slope(w, k) < cut else "growing"


assert all(family(w) == q["cycle"] and label(w) == q["status"] for w, q in old.items())


def completed(names):
    return [w for w in names if last[w]["status"] == "complete"]


new = completed(panel)
recovered = completed(gaps)
classes = []
for w, q in last.items():
    r = samples[w][int(q["t"])]
    area = r["area"]
    fill = area / (r["width"] * r["height"])
    complete = q["status"] == "complete"
    classes.append(
        dict(
            word=w,
            family=family(w),
            study="panel" if w in panel else "repair",
            prior=prior[w]["status"],
            basis=prior[w]["exclusion"],
            clock=q["t"],
            area=area,
            width=r["width"],
            height=r["height"],
            fill=dec(fill),
            side_exponent=dec(slope(w)) if complete else "",
            area_exponent=dec(math.log10(area / samples[w][10**10]["area"]))
            if complete
            else "",
            status=label(w) if complete else q["status"],
            period=q["period"],
            path=q["path"],
        )
    )
table("classes", classes)
print("Outcomes", Counter((q["study"], q["status"]) for q in classes))
for w in recovered:
    v = next(u for u in old if family(u) == family(w))
    assert label(v) == "growing"


def consistency(tag, words, k=11, cut=0.2):
    g = group(words)
    mixed = []
    multiple = pairs = discord = 0
    for family_name, members in sorted(g.items()):
        labs = [label(w, k, cut) for w in members]
        if len(members) > 1:
            multiple += 1
        if len(set(labs)) > 1:
            mixed.append(family_name)
        pairs += len(labs) * (len(labs) - 1) // 2
        discord += labs.count("slow") * labs.count("growing")
    return dict(
        cohort=tag,
        k=k,
        cut=cut,
        words=len(words),
        slow=sum(label(w, k, cut) == "slow" for w in words),
        families=len(g),
        eligible=multiple,
        mixed=len(mixed),
        pairs=pairs,
        discordant=discord,
        mixed_names=" ".join(mixed),
    )


cohorts = [
    ("panel", new),
    ("prior", list(old)),
    ("prior_plus_repair", list(old) + recovered),
]
consist = [
    consistency(tag, words, k, cut)
    for tag, words in cohorts
    for k in (9, 10, 11)
    for cut in (0.15, 0.2, 0.225)
]
for k in (9, 10):
    words = [w for w in panel if 10**k < int(last[w]["t"])]
    consist.append(consistency("panel_at_clock", words, k))
table("consistency", consist)
for q in consist:
    if q["cut"] == 0.2:
        print("Concordance", q)
allg = group(panel)
newg = group(new)
mate = defaultdict(list)
for f, members in allg.items():
    q = panel[members[0]]
    mate[q["length"], q["minority"]].append(f)
assert len(mate) == 6 and all(len(fs) == 2 for fs in mate.values())


def lead(f):
    return min(newg[f], key=lambda w: int(panel[w]["rank"])) if newg[f] else ""


family_rows = []
predictions = []
for f, members in allg.items():
    q = panel[members[0]]
    r = lead(f)
    other = next(x for x in mate[q["length"], q["minority"]] if x != f)
    c = lead(other)
    a = newg[f]
    scores = []
    for w in a:
        if w == r:
            continue
        s = dict(
            word=w,
            family=f,
            label=label(w),
            reference=r,
            reference_label=label(r),
            control=c,
            control_label=label(c) if c else "",
            same_family=int(label(w) == label(r)),
            majority=int(label(w) == "growing"),
            matched=int(label(w) == label(c)) if c else "",
        )
        scores.append(s)
        predictions.append(s)
    d = {
        key: dec(fmean(z[key] for z in scores))
        if scores and scores[0][key] != ""
        else ""
        for key in ("same_family", "majority", "matched")
    }
    family_rows.append(
        dict(
            family=f,
            length=q["length"],
            minority=q["minority"],
            runs=q["runs"],
            starts=len(members),
            complete=len(a),
            slow=sum(label(w) == "slow" for w in a),
            growing=sum(label(w) == "growing" for w in a),
            highways=" ".join(w for w in members if last[w]["status"] == "highway"),
            reference=r,
            control=c,
            **d,
        )
    )
table("families", family_rows)
table("predictions", predictions)
valid = [r for r in family_rows if r["matched"] != ""]
for key in ("same_family", "majority", "matched"):
    print("Family-weighted", len(valid), key, dec(fmean(float(r[key]) for r in valid)))
    for c in ("slow", "growing"):
        y = [s for s in predictions if s["label"] == c and s["matched"] != ""]
        if y:
            print("By label", key, c, sum(z[key] for z in y), len(y))


# Fit just the designated three curvature values. No numerical optimisation.
def regress(w, start, alpha):
    data = allboxes[w]

    def x(k):
        u = k - 8
        return (
            math.expm1(u * alpha * math.log(10)) / (alpha * math.log(10))
            if alpha
            else u
        )

    xs = [x(k) for k in range(start, 11)]
    ys = [data[k] for k in range(start, 11)]
    center = fmean(xs)
    mu = fmean(ys)
    b = max(
        0,
        sum((a - center) * (v - mu) for a, v in zip(xs, ys))
        / sum((a - center) ** 2 for a in xs),
    )
    return mu + b * (x(11) - center)


fits = []
for tag, words, k in (("panel", new, 6), ("prior", list(old), 8)):
    for w in words:
        if label(w) != "slow":
            continue
        vals = allboxes[w]
        q = dict(
            study=tag,
            word=w,
            family=family(w),
            observed=vals[11],
            **{
                "d" + str(j): vals[j] - vals[j - 1] if j > k else ""
                for j in range(7, 12)
            },
        )
        for name, a in [("log", 0), ("offset", 0.05), ("saturating", -0.05)]:
            pred = regress(w, k, a)
            q["prediction_" + name] = dec(pred)
            q["error_" + name] = dec(abs(vals[11] - pred))
        fits.append(q)
table("slow_forecasts", fits)
metric = []
for tag in ("panel", "prior"):
    selected = [q for q in fits if q["study"] == tag]
    groups = sorted({q["family"] for q in selected})
    if not groups:
        continue
    print(
        tag,
        "median per-decade increments",
        [
            median(q["d" + str(j)] for q in selected)
            for j in range(7 if tag == "panel" else 9, 12)
        ],
    )
    for model in ("log", "offset", "saturating"):
        errors = [float(q["error_" + model]) for q in selected]
        cluster = fmean(
            fmean(float(q["error_" + model]) for q in selected if q["family"] == f)
            for f in groups
        )
        metric.append(
            dict(
                study=tag,
                model=model,
                words=len(selected),
                families=len(groups),
                mean_absolute=dec(fmean(errors)),
                median_absolute=dec(median(errors)),
                family_mean_absolute=dec(cluster),
            )
        )
        print(metric[-1])
table("forecast_scores", metric)
