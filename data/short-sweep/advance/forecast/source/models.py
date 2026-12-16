"""Fit once on the training cycles. Apply to held-out features before scoring."""

import numpy as np
import sys, math, json
from pathlib import Path
from features import (
    predictors,
    outcomes,
    known_alarm_rows,
    weights,
    base_names,
    window_names,
)
from observations import write, read, T

if not __debug__:
    raise RuntimeError("Enable assertions")


def fit(rows, features, y):
    X = np.array([[r[x] for x in features] for r in rows])
    w = np.array(weights([r["cycle"] for r in rows]))
    y = np.array(y, float)
    assert abs(sum(w) - 1) < 1e-10 and len(y) == len(w) and set(y) == {0.0, 1.0}
    mu = w @ X
    scale = np.sqrt(w @ (X - mu) ** 2)
    scale[scale < 1e-12] = 1
    rate = float(w @ y)
    Z = np.column_stack([np.ones(len(y)), (X - mu) / scale])
    reg = np.diag([0] + [0.01] * len(features))
    b = np.zeros(Z.shape[1])
    b[0] = math.log(rate / (1 - rate))
    for _ in range(100):
        p = 1 / (1 + np.exp(-np.clip(Z @ b, -500, 500)))
        g = Z.T @ (w * (p - y)) + reg @ b
        if np.max(abs(g)) < 2e-12:
            break
        h = Z.T @ ((w * p * (1 - p))[:, None] * Z) + reg
        update = np.linalg.solve(h, g)

        # Damped Newton. A full step can overshoot on rare training events.
        # Use the same weighted ridge loss and require monotone descent.
        def loss(v):
            q = Z @ v
            return float(w @ (np.logaddexp(0.0, q) - y * q) + 0.5 * v @ reg @ v)

        factor = 1.0
        initial = loss(b)
        while (
            loss(b - factor * update)
            > initial - 1.0e-4 * factor * (g @ update) + 1.0e-15
        ):
            factor *= 0.5
            if factor < 1.0e-12:
                raise ArithmeticError("line search")
        b -= factor * update
    else:
        raise ArithmeticError("convergence")
    return dict(
        features=features,
        means=list(mu),
        scales=list(scale),
        coef=list(b),
        rate=rate,
        size=len(rows),
        hits=int(sum(y)),
        residual=float(np.max(abs(g))),
    )


def prob(model, r):
    a = model["coef"][0]
    for name, mu, scale, b in zip(
        model["features"],
        model["means"],
        model["scales"],
        model["coef"][1:],
        strict=True,
    ):
        a += (r[name] - mu) / scale * b
    return 1 / (1 + math.exp(-max(-500, min(a, 500))))


def train():
    feat = predictors("train")
    truths = outcomes("train")
    rows = list(known_alarm_rows(feat, truths))
    eligible = [r for r in rows if r["kind"] in ("control", "event")]
    y = [r["kind"] == "event" for r in eligible]
    models = {}
    for k, names in (("time", ["logtime"]), ("augmented", window_names)):
        models[k] = fit(eligible, names, y)
    p = [prob(models["augmented"], r) for r in eligible]
    w = weights([r["cycle"] for r in eligible])
    upto = 0
    for pred, weight in sorted(zip(p, w)):
        upto += weight
        if upto >= 0.9:
            models["cutoff"] = pred
            break
    for label in ("first", "pair"):
        subset = [r for r in rows if r["j"] == 1 and truths[r["rule"]][label] >= 0]
        models[label] = fit(
            subset, base_names, [truths[r["rule"]][label] for r in subset]
        )
    pop = [
        r
        for r in read("output/baseline.csv")
        if r["panel"] == "train" and r["state"] == "compact"
    ]
    models["pooled"] = math.fsum(
        wt * float(r["beta"]) for wt, r in zip(weights([r["cycle"] for r in pop]), pop)
    )
    Path("plans/models.json").write_text(
        json.dumps(models, sort_keys=True, indent=2) + "\n"
    )
    print(
        "fitted",
        [
            (key, v["size"], v["hits"])
            for key, v in models.items()
            if isinstance(v, dict)
        ],
        "cutoff",
        models["cutoff"],
        "slope",
        models["pooled"],
    )


def predict(stage):
    models = json.loads(Path("plans/models.json").read_text())
    rows = predictors(stage)
    for r in rows:
        for name in ("time", "augmented"):
            r[name] = prob(models[name], r)
        r["flag"] = int(r["augmented"] >= models["cutoff"])
        for name in ("first", "pair"):
            r[name] = prob(models[name], r) if r["j"] == 1 else ""
    write(f"output/{stage}-predict.csv.gz", rows)
    print(stage, len(rows), "forecast records")


if __name__ == "__main__":
    if sys.argv[1] == "train":
        train()
    predict(sys.argv[1])
