"""Independent from-record verification. Run from depth/ with Python 3.11+."""

import csv
import sys
from decimal import Decimal as D
from decimal import getcontext
from pathlib import Path

getcontext().prec = 42
root = Path(__file__).resolve().parent


def need(test, context):
    if not test:
        raise ValueError(context)


def read(path):
    with (root / path).open() as f:
        return list(csv.DictReader(f))


def matrix(path):
    return [list(map(int, s.split())) for s in (root / path).read_text().splitlines()]


def avg(rows):
    return sum(rows, D(0)) / len(rows)


def fit(records):
    need(len(records) == 9 and records[0][0] * 10 == records[-1][0], "decade")
    x = [D(r[0]).ln() for r in records]
    y = [D(r[1]).ln() for r in records]
    xm = avg(x)
    ym = avg(y)
    return sum((i - xm) * (j - ym) for i, j in zip(x, y)) / sum(
        (i - xm) ** 2 for i in x
    )


def equal(field, number):
    if number is None:
        return field == ""
    return abs(D(field) - number) < D("2e-12")


def orbit(w):
    mirror = w.translate(str.maketrans("LR", "RL"))
    return min(t[i:] + t[:i] for t in (w, mirror) for i in range(len(t)))


def confirm():
    base = "--baseline" in sys.argv
    cohort = {t["rule"]: t["orbit"] for t in read("fixed95.csv")}
    need(len(cohort) == 95 and len(set(cohort.values())) == 22, "cohort")
    if not base:
        fits = {r["rule"]: r for r in read("fits.csv")}
        outcomes = {r["rule"]: r for r in read("endpoints.csv")}
        need(outcomes.keys() == cohort.keys(), "all outcomes")
        need(
            set(fits) == {w for w, r in outcomes.items() if r["status"] == "complete"},
            "paired rows",
        )
    metrics = {}
    for w, group in cohort.items():
        need(orbit(w) == group, w)
        hist = matrix("anchors/" + w)
        need(
            len(hist) == 73
            and all(r[0] == round(D(10) ** (3 + D(i) / 8)) for i, r in enumerate(hist)),
            w + " clocks",
        )
        v = fit(hist[56:65])
        if base:
            metrics[w] = {"prior_excess": v - D(2) / 3}
            continue
        p = matrix("records/" + w + ".samples")
        need(all(y[:6] == x for x, y in zip(hist[:65], p)), w + " historical values")
        need(
            [a[0] for a in p] == [a[0] for a in hist[: len(p)]], w + " observed clocks"
        )
        for t, n, width, height, x, y, d, l, r, b, u in p:
            need(
                (x + y - t) % 2 == 0
                and (d - t) % 2 == 0
                and l <= x <= r
                and b <= y <= u
                and width == r - l + 1
                and height == u - b + 1
                and n <= width * height,
                w + " geometry",
            )
        need(
            all(0 <= q[1] - r[1] <= q[0] - r[0] for r, q in zip(p, p[1:])),
            w + " visits",
        )
        e = outcomes[w]
        end = (root / "records" / (w + ".done")).read_text().splitlines()[0].split()
        need(
            end[0] == e["status"]
            and list(map(int, end[1:5]))
            == [int(e[k]) for k in ("moves", "visited", "width", "height")],
            w + " terminal",
        )
        if w not in fits:
            continue
        need(len(p) == 73 and p[-1] == list(map(int, end[1:])), w + " complete")
        u = fit(p[-9:])
        metrics[w] = {
            "prior_excess": v - D(2) / 3,
            "excess": u - D(2) / 3,
            "delta": u - v,
        }
        for k, z in metrics[w].items():
            need(equal(fits[w][k], z), w + " " + k)
        fill = D(p[-1][1]) / (p[-1][2] * p[-1][3])
        need(
            (D(".58") <= u <= D(".76") and fill >= D(".45"))
            == (fits[w]["passes_screen"] == "True"),
            w + " screen",
        )
    if not metrics:
        need(not read("estimates.csv"), "no finishers")
        return
    groups = sorted({cohort[w] for w in metrics})
    if not base:
        rows = {(r["unit"], r["quantity"]): r for r in read("estimates.csv")}
        need(len(rows) == 6, "summary rows")

    def values(unit, k, omit=""):
        if unit == "word":
            return [v[k] for w, v in metrics.items() if cohort[w] != omit]
        return [
            avg([v[k] for w, v in metrics.items() if cohort[w] == g])
            for g in groups
            if g != omit
        ]

    for unit in ("word", "cycle"):
        for k in next(iter(metrics.values())):
            a = values(unit, k)
            m = avg(a)
            n = len(a)
            se = (
                (sum((i - m) ** 2 for i in a) / (n * (n - 1))).sqrt() if n > 1 else None
            )
            pos = sum(i > 0 for i in a)
            loo = [avg(values(unit, k, g)) for g in groups] if len(groups) > 1 else []
            print(
                unit, k, n, round(m, 9), round(se, 9) if se is not None else None, pos
            )
            if base:
                continue
            r = rows[unit, k]
            need(n == int(r["n"]) and pos == int(r["positive"]), (unit, k, "counts"))
            for key, num in [
                ("mean", m),
                ("se", se),
                ("lo_omit_cycle", min(loo, default=None)),
                ("hi_omit_cycle", max(loo, default=None)),
            ]:
                need(equal(r[key], num), (unit, k, key))
            if se is not None:
                need(
                    (r["above_plus_2se"] == "True") == (m > 2 * se)
                    and (r["below_minus_2se"] == "True") == (m < -2 * se),
                    "flags",
                )
    print("Baseline checked" if base else "Final estimates verified")


if __name__ == "__main__":
    confirm()
