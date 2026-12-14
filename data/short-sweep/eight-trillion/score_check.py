"""Independent decimal forecast audit. Uses the raw .samples, not the fitted exponents."""

from decimal import Decimal as D, getcontext
from hashlib import sha256
import csv
from pathlib import Path
from collections import defaultdict

getcontext().prec = 45
base = Path(__file__).resolve().parent / "depth"


def read(p):
    with (base / p).open() as f:
        return list(csv.DictReader(f))


def average(a):
    a = list(a)
    return sum(a) / len(a)


def agree(x, y):
    assert abs(x - D(y)) < D("5e-11") * max(1, abs(x)), (x, y)


if not __debug__:
    raise RuntimeError("Enable assertions")
cycles = defaultdict(dict)
for r in read("analysis/input/forecast/analysis/tables/endpoint.csv"):
    if r["regime"] == "compact":
        cycles[r["orbit"]][r["rule"]] = D(r["area"]) / D(r["old_area"])
assert len(cycles) == 22 and sum(map(len, cycles.values())) == 91


def pick(c):
    return min(cycles[c], key=lambda w: sha256(w.encode("ascii")).digest())


names = {c: pick(c) for c in cycles}
pred = {r["rule"]: r for r in read("freeze/predictions.csv")}
assert set(names.values()) == pred.keys()
observed = {}
for w in pred:
    path = base / f"runs/records/{w}.samples"
    series = {int(s.split()[0]): D(s.split()[1]) for s in path.read_text().splitlines()}
    observed[w] = {h: series[h * 10**12] for h in [1, 2, 4, 8]}
E = defaultdict(dict)
for c, w in names.items():
    y = observed[w]
    others = [v for z in cycles if z != c for v in cycles[z].values()]
    assert len(others) == int(pred[w]["others"])
    factor = {
        "pooled": average(g.ln() for g in others).exp(),
        "own": y[2] / y[1],
        "fixed": D(2) ** (D(2) / 3),
    }
    for k, v in factor.items():
        for h in [4, 8]:
            forecast = y[2] * v ** (h // 4)
            agree(forecast, pred[w][f"{k}_{h}T"])
            E[h, k][w] = abs(forecast - y[h]) / y[h] * 100
for s in read("analysis/tables/scores.csv"):
    if s["cohort"] != "all" or s["model"] == "decade":
        continue
    agree(average(E[int(s["horizon"]), s["model"]].values()), s["mape"])
assert len(E[8, "fixed"]) == 22
differences = [E[8, "pooled"][w] - E[8, "fixed"][w] for w in pred]
omissions = [average(differences[:i] + differences[i + 1 :]) for i in range(22)]
up = down = 0
for y in observed.values():
    # Exact inequalities for the scaled area. Cube both sides.
    a, b, c = (y[h] ** 3 for h in (2, 4, 8))
    up += int(c > 4 * b and b > 4 * a)
    down += int(c < 4 * b and b < 4 * a)
(a,) = read("analysis/tables/decision.csv")
agree(average(differences), a["gap"])
assert (up, down) == (int(a["both_up"]), int(a["both_down"]))
trigger = abs(average(differences)) > D("0.03") and (
    min(omissions) > 0 or max(omissions) < 0
)
assert trigger == bool(int(a["stable_score_trigger"]))
assert (trigger or max(up, down) >= 17) == bool(int(a["eligible"]))
print(
    "Decimal audit passed. Pooled minus fixed at 8T in percentage points",
    average(differences),
)
print("Omit-one range", min(omissions), max(omissions))
print("Same sign in both windows, positive and negative", up, down)
