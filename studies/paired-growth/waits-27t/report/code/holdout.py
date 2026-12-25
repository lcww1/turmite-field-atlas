"""Locked comparison. Each score reads only the previous trillion's counts
and the board at the end of the first switching trip."""

from predict import *
from math import log10, sqrt
from statistics import linear_regression


def load(name):
    return [integer(r) for r in read(P / (name + "-predictors.csv"))]


def fit(old):
    a = [q for q in old if q["complete"]]
    need(len(a) == 58)
    scale = median(q["gap"] * (-q["first"]) / 60 for q in a)
    slopes = {}
    for field in ["radius", "near", "cost"]:
        slopes[field] = tuple(
            linear_regression([q[field] for q in a], [log10(q["gap"]) for q in a])
        )
    return scale, slopes


def forecast(q, model):
    scale, slopes = model
    # No finite rate when all diagnostic cells had zero traffic.
    first = round(scale * 60 / (-q["first"]), 4) if q["first"] < 0 else None
    return dict(
        first=first,
        **{k: round(10 ** (s * q[k] + i), 4) for k, (s, i) in slopes.items()},
    )


def assess(name, subset, model):
    complete = [r for r in subset if r["complete"]]
    print(name, len(subset), len(complete))
    rows = []
    for k in KEYS:
        v, w, t = concord(subset, k)
        points = [
            q
            for q in complete
            if not q["start_together"] and k != "radius" and q["a_" + k] != q["b_" + k]
        ]
        wins = sum((q["side"] == 1) == (q["a_" + k] < q["b_" + k]) for q in points)
        row = dict(
            group=name,
            predictor=k,
            eligible=len(subset),
            complete=len(complete),
            pairs=v + w + t,
            ordered=v,
            reversed=w,
            tied=t,
            fraction=(v + t / 2) / (v + w + t),
            side_wins=wins,
            side_cases=len(points),
            side_abstain=len(complete) - len(points),
            median_factor="",
            within_2="",
            within_10="",
            finite="",
        )
        if k in ("first", "near", "radius", "cost"):
            preds = [(q["gap"], forecast(q, model)[k]) for q in complete]
            factor = [max(u / v, v / u) for u, v in preds if v is not None]
            row.update(
                median_factor=median(factor),
                within_2=sum(e <= 2 for e in factor),
                within_10=sum(e <= 10 for e in factor),
                finite=len(factor),
            )
        print(
            k,
            round(row["fraction"], 4),
            wins,
            len(points),
            row["median_factor"],
            row["within_10"],
        )
        rows.append(row)
    return rows


def run(new):
    old = load("old")
    model = fit(old)
    print("fit", model)
    if not new:
        assess("development", old, model)
        return
    rows = load("new")
    starts = read(P / "translated.csv")

    def key(r):
        return tuple(int(r[k]) for k in ("x", "y", "rotation"))

    initial = {key(r) for r in read(ROOT / "reference/translated.csv")}
    strict = []
    estimates = []
    for q in rows:
        r = starts[q["trial"]]
        need(key(r) == key(q))
        keep = int(r["checkpoint"]) >= 26200000000000 and key(r) not in initial
        if keep:
            strict.append(q)
        side = (q["a_first"] < q["b_first"]) - (q["a_first"] > q["b_first"])
        estimates.append(
            dict(
                trial=q["trial"],
                after=q["clock"],
                strict=int(keep),
                complete=q["complete"],
                trips=q["gap"],
                actual=q["side"],
                predicted=0 if q["start_together"] else side,
                **forecast(q, model),
            )
        )
    save("estimates.csv", estimates)
    save(
        "comparison.csv",
        assess("development", old, model)
        + assess("new", rows, model)
        + assess("strict", strict, model),
    )


if __name__ == "__main__":
    run("--new" in sys.argv)
