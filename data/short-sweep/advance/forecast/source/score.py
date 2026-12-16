"""The scoring code reads predictions and certified physical outcomes separately."""

from collections import Counter, defaultdict
from pathlib import Path
import numpy as np
import math, json, sys
from observations import T, write, read
from features import assign, outcomes, streams, weights

if not __debug__:
    raise RuntimeError("Enable assertions")
models = json.loads(Path("plans/models.json").read_text())
rng = np.random.default_rng(20261216)
clusters = []


def summary(name, d):
    # d consists of (cycle, actual, prediction, reference); -1 is unknown.
    groups = defaultdict(list)
    for g, y, a, b in d:
        groups[g].append((y, a, b))
    scores = []
    ranges = []
    for g, records in sorted(groups.items()):
        zz = [((a - y) ** 2, (b - y) ** 2) for y, a, b in records if y >= 0]
        # A missing row may be dropped, a success, or a failure in the
        # buffered problem. Bound all choices per cycle by sorted extremes
        # at each possible number retained.
        uncertain = [
            [((a - x) ** 2 - (b - x) ** 2) for x in (0, 1)]
            for y, a, b in records
            if y < 0
        ]
        raw = sum(u - v for u, v in zz)
        n = len(zz)
        left = sorted(min(x) for x in uncertain)
        right = sorted((max(x) for x in uncertain), reverse=True)
        if not n:
            # Bound the possible inclusion of entire otherwise empty cycles below.
            ranges.append((min(left), max(right), 1))
            continue
        lo = min((raw + sum(left[:k])) / (n + k) for k in range(len(left) + 1))
        hi = max((raw + sum(right[:k])) / (n + k) for k in range(len(right) + 1))
        ranges.append((lo, hi, 0))
        u, v = np.mean(zz, axis=0)
        scores.append((u, v))
        clusters.append(
            dict(
                task=name,
                cycle=g,
                known=n,
                unknown=len(uncertain),
                model=u,
                reference=v,
                difference=u - v,
            )
        )

    def edge(k):
        fixed = [r[k] for r in ranges if r[2] == 0]
        optional = sorted((r[k] for r in ranges if r[2]), reverse=bool(k))
        opts = [
            (sum(fixed) + sum(optional[:i])) / (len(fixed) + i)
            for i in range(len(optional) + 1)
        ]
        return (max if k else min)(opts)

    arr = np.array(scores)
    u, v = arr.mean(axis=0)
    diff = arr[:, 0] - arr[:, 1]
    n = len(scores)
    leave = (diff.sum() - diff) / (n - 1)
    boot = np.concatenate(
        [diff[rng.integers(n, size=(500, n))].mean(axis=1) for _ in range(20)]
    )
    pl, ph = np.quantile(boot, [0.025, 0.975])
    row = dict(
        task=name,
        cycles=n,
        known=sum(y >= 0 for _, y, _, _ in d),
        unknown=sum(y < 0 for _, y, _, _ in d),
        positive=sum(y == 1 for _, y, _, _ in d),
        model=u,
        reference=v,
        difference=u - v,
        lower=pl,
        upper=ph,
        omit_low=min(leave),
        omit_high=max(leave),
        censor_low=edge(0),
        censor_high=edge(1),
    )
    print(
        name,
        *(
            f"{k}={round(vv, 9)}"
            for k, vv in row.items()
            if k in ("positive", "known", "difference", "lower", "upper", "unknown")
        ),
    )
    return row


def score(stage):
    truth = outcomes(stage)
    write("output/" + stage + "-events.csv", list(truth.values()))
    rows = read("output/" + stage + "-predict.csv.gz")
    for r in rows:
        r["j"] = int(r["j"])
        r["kind"] = assign(truth[r["rule"]], r["j"])
        for key in ("alarm", "flag"):
            r[key] = int(r[key])
    print(
        stage,
        "windows",
        Counter(r["kind"] for r in rows),
        "phases",
        len(truth),
        Counter(r["status"] for r in truth.values()),
    )
    write(
        "output/" + stage + "-windows.csv.gz",
        [
            {
                k: r[k]
                for k in (
                    "rule",
                    "cycle",
                    "j",
                    "kind",
                    "alarm",
                    "flag",
                    "time",
                    "augmented",
                )
            }
            for r in rows
        ],
    )
    shorter = [z for z in truth.values() if z["onset"] and z["onset"] <= T]
    wh = [r for r in rows if r["kind"] in ("event", "short")]
    assert (
        len(wh)
        == len(set(r["rule"] for r in wh))
        == sum(z["onset"] > T for z in truth.values())
    )
    print("certified by cap with onset at or before baseline", len(shorter))
    keep = {"control": 0, "event": 1, "unknown": -1}
    results = []
    for key in ("time", "constant", "unbuffered"):
        labels = dict(keep)
        if key == "unbuffered":
            labels["short"] = 1
        d = [
            (
                r["cycle"],
                labels[r["kind"]],
                float(r["augmented"]),
                models["augmented"]["rate"] if key == "constant" else float(r["time"]),
            )
            for r in rows
            if r["kind"] in labels
        ]
        results.append(summary("window-" + key, d))
    for target in ("first", "pair"):
        d = [
            (
                r["cycle"],
                truth[r["rule"]][target],
                float(r[target]),
                models[target]["rate"],
            )
            for r in rows
            if r["j"] == 1
        ]
        assert len(d) == len(truth)
        results.append(summary(target, d))
    tab = []
    for j in range(16):
        scope = [r for r in rows if not j or r["j"] == j]
        for tag in ("event", "control", "short", "unknown", "already"):
            a = [r for r in scope if r["kind"] == tag]
            w = weights([r["cycle"] for r in a])
            tab.append(
                dict(
                    j=j,
                    kind=tag,
                    count=len(a),
                    cycles=len(set(r["cycle"] for r in a)),
                    alarm=sum(r["alarm"] for r in a),
                    flag=sum(r["flag"] for r in a),
                    alarm_rate=sum(z * r["alarm"] for z, r in zip(w, a)) if a else "",
                    flag_rate=sum(z * r["flag"] for z, r in zip(w, a)) if a else "",
                )
            )
    for r in tab[:5]:
        print(r)
    write("output/" + stage + "-alarms.csv", tab)
    print(
        "grade counts",
        Counter((z["first"], z["pair"], z["returned"]) for z in truth.values()),
    )
    baseline = {r["rule"]: r for r in read("output/baseline.csv")}
    errs = []
    for w, states in streams(stage):
        if truth[w]["grades"][:2] != "CC":
            continue
        b = baseline[w]
        y = int(states[4 * T]["area"])
        z = dict(rule=w, cycle=b["cycle"], actual=y)
        for key, exponent in (
            ("fixed", 2 / 3),
            ("pooled", models["pooled"]),
            ("own", float(b["beta"])),
        ):
            pred = int(b["area"]) * 4**exponent
            z[key] = 100 * abs(pred - y) / y
        errs.append(z)
    wt = weights([r["cycle"] for r in errs])
    tbl = dict(survivors=len(errs), cycles=len(set(r["cycle"] for r in errs)))
    for k in ("fixed", "pooled", "own"):
        tbl[k] = math.fsum(z * r[k] for z, r in zip(wt, errs))
    print("Area", tbl)
    write("output/" + stage + "-area.csv", errs)
    write("output/" + stage + "-area-summary.csv", [tbl])
    write("output/" + stage + "-brier.csv", results)
    write("output/" + stage + "-cycle.csv", clusters)


if __name__ == "__main__":
    score(sys.argv[1])
