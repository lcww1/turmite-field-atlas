"""Compute rolling features from observation prefixes, before attaching outcomes."""

from collections import defaultdict, Counter
from pathlib import Path
from itertools import groupby, product
import statistics, math, csv, gzip
from observations import read, write, event, T
from collect import past

base_names = ["distance", "change", "variation", "fill", "scale", "aspect", "alarm"]
window_names = ["logtime", *base_names]


def features(earlier, t):
    assert max(earlier) == t
    times = past(t)
    assert max(times) == t
    a = [int(earlier[u]["area"]) for u in times]
    s = [
        math.log(a[j] / a[j + 1]) / math.log(times[j] / times[j + 1]) for j in range(4)
    ]
    beta = math.log2(a[0] / a[-2])
    previous = math.log2(a[-2] / a[-1])
    w, h = [int(earlier[t][k]) for k in ("width", "height")]
    fill = a[0] / (w * h)
    return dict(
        distance=abs(beta - 2 / 3),
        change=abs(beta - previous),
        variation=statistics.pstdev(s),
        fill=fill,
        scale=math.log(a[0]) - 2 / 3 * math.log(t),
        aspect=abs(math.log(w / h)),
        alarm=event(s[0], fill),
    )


def streams(stage):
    with gzip.open("output/" + stage + "-samples.csv.gz", "rt") as fp:
        for w, g in groupby(csv.DictReader(fp), key=lambda r: r["rule"]):
            yield w, {int(r["t"]): r for r in g}


def predictors(stage):
    panel = {
        r["rule"]: r["cycle"]
        for r in read("output/baseline.csv")
        if r["panel"] == stage and r["state"] == "compact"
    }
    obs = []
    # These are prequential scores. A phase observed at a grade with a
    # new certificate or a guard stop is no longer at risk at that clock.
    for w, states in streams(stage):
        prior = {}
        cycle = panel.pop(w)
        for t, row in states.items():
            prior[t] = row
            if t % T or t >= 16 * T or row["state"] in ("censor", "highway"):
                continue
            assert t >= T
            obs.append(
                dict(
                    rule=w,
                    cycle=cycle,
                    j=t // T,
                    logtime=math.log(t // T),
                    **features(prior, t),
                )
            )
    assert not panel
    return obs


def labels(grades):
    # -1 means unknown. Count a pair only when two sampled grades fail.
    possible = [
        (any(z), any(x and y for x, y in zip(z, z[1:])))
        for z in product(*[(0, 1) if v < 0 else (v,) for v in grades])
    ]
    return [int(min(col)) if max(col) == min(col) else -1 for col in zip(*possible)]


def outcomes(stage):
    stops = {r["rule"]: r for r in read(f"output/{stage}.csv")}
    onset = {
        r["rule"]: int(r["path_onset"]) for r in read(f"output/{stage}-proofs.csv")
    }
    targets = {}
    for w, states in streams(stage):
        z = stops[w]
        st = z["state"]
        stop = int(z["t"])
        assert st == states[stop]["state"] and (w in onset) == (st == "highway")
        grades = []
        for t in (2 * T, 4 * T, 8 * T, 16 * T):
            if t >= stop and st == "highway":
                grades.append(1)
            elif t >= stop and st == "censor":
                grades.append(-1)
            else:
                assert states[t]["state"] in ("compact", "other", "square")
                grades.append(int(states[t]["state"] != "compact"))
        first, pair = labels(grades)
        returned = int(any(g == 0 and 1 in grades[:i] for i, g in enumerate(grades)))
        tpath = onset.get(w, 0)
        targets[w] = dict(
            rule=w,
            cycle=z["cycle"],
            first=first,
            pair=pair,
            returned=returned,
            grades="".join("?" if g < 0 else "F" if g else "C" for g in grades),
            status=st,
            onset=tpath,
            stop=stop,
        )
    return targets


def assign(out, j):
    a = out["onset"]
    if a and a <= j * T:
        return "already"
    if a and a <= (j + 1) * T:
        return "short" if a <= j * T + 10**7 else "event"
    if out["status"] == "censor" and out["stop"] < (j + 1) * T:
        return "unknown"
    return "control"


def known_alarm_rows(predict, targets):
    for r in predict:
        tag = assign(targets[r["rule"]], r["j"])
        yield dict(**r, kind=tag)


def weights(names):
    n = Counter(names)
    return [1 / (len(n) * n[x]) for x in names]
