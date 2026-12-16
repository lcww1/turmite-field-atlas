"""Independent scoring audit. Uses only Python's standard library. Run from the study folder."""

import csv
import gzip
import hashlib
import json
import math
import statistics
import sys
from collections import defaultdict, Counter
from itertools import groupby
from pathlib import Path

if not __debug__:
    raise RuntimeError("Enable assertions")


def rows(file):
    path = Path(file)
    with gzip.open(path, "rt") if path.suffix == ".gz" else path.open() as f:
        yield from csv.DictReader(f)


def compare(x, y):
    assert math.isclose(float(x), float(y), rel_tol=5e-10, abs_tol=1.0e-11), (x, y)


def audit_checksums():
    for key in ("design", "lock"):
        for z in Path(f"plans/{key}.sha256").read_text().splitlines():
            h, path = z.split(None, 1)
            assert hashlib.sha256(Path(path).read_bytes()).hexdigest() == h, path
    a = list(rows("plans/previous.csv"))
    b = list(rows("plans/panels.csv"))
    assert len(a) == 6528 and len(b) == 11968
    cycles = set()
    for cyc, part in groupby(a + b, key=lambda z: z["cycle"]):
        vals = list(part)
        assert cyc not in cycles and len(vals) == 17
        cycles.add(cyc)
        for i, r in enumerate(vals):
            w = cyc[i:] + cyc[:i]
            if w.startswith("R"):
                w = w.translate(str.maketrans("RL", "LR"))
            assert w == r["rule"] and not w.startswith("LLRLRRLLL")
    assert len(cycles) == 1088
    print("Both locks intact. Distinct old and new cycles", len(cycles))


def certs(stage):
    claims = {}
    for r in rows(f"output/{stage}-proofs.csv"):
        w = r["rule"]
        p = Path("output") / stage / (w + ".proof")
        assert hashlib.sha256(p.read_bytes()).hexdigest() == r["sha256"]
        one, two, turn, read, bit = p.read_text().splitlines()
        m = int(r["period"])
        assert one.split()[0] == w and len(turn) == len(read) == len(bit) == m
        assert "".join(w[int(v, 17)] for v in read) == turn
        assert int(two.split()[0]) == int(r["path_onset"]) and int(two.split()[-1]) >= m
        assert bit.count("1") == int(r["gain"]) and set(bit) <= {"1", "0"}
        assert len(turn) > 1
        claims[w] = int(r["path_onset"])
    print(stage, "verified receipt digests", len(claims))
    return claims


def logistic(m, v):
    z = m["coef"][0] + math.fsum(
        k * (v[q] - u) / s
        for k, q, u, s in zip(
            m["coef"][1:], m["features"], m["means"], m["scales"], strict=True
        )
    )
    return 1 / (1 + math.exp(-max(-500, min(500, z))))


def check(stage):
    models = json.loads(Path("plans/models.json").read_text())
    onset = certs(stage)
    base = {
        r["rule"]: r
        for r in rows("output/baseline.csv")
        if r["panel"] == stage and r["state"] == "compact"
    }
    observed = {r["rule"]: r for r in rows(f"output/{stage}-events.csv")}
    assert set(base) == set(observed)
    pred = iter(rows(f"output/{stage}-predict.csv.gz"))
    win = iter(rows(f"output/{stage}-windows.csv.gz"))
    scored = defaultdict(lambda: defaultdict(list))
    areas = defaultdict(list)
    categories = Counter()
    alerts = Counter()
    bytime = defaultdict(lambda: Counter())
    phases = windows = 0
    T = 10**8
    for w, g in groupby(
        rows(f"output/{stage}-samples.csv.gz"), key=lambda z: z["rule"]
    ):
        phases += 1
        table = {int(r["t"]): r for r in g}
        a = {t: int(r["area"]) for t, r in table.items()}
        z = observed[w]
        c = base[w]["cycle"]
        assert c == z["cycle"] and max(a) == int(z["stop"])
        stop = max(a)
        start = onset.get(w, 10**18)
        tags = ""
        for j in (2, 4, 8, 16):
            if j * T >= stop and table[stop]["state"] == "highway":
                tags += "F"
            elif j * T >= stop and table[stop]["state"] == "censor":
                tags += "?"
            else:
                b = table[j * T]
                slope = math.log2(a[j * T] / a[j * T // 2])
                fill = a[j * T] / (int(b["width"]) * int(b["height"]))
                passed = (
                    0.58 <= slope <= 0.76
                    and fill >= 0.45
                    and not (
                        fill >= 0.9
                        and 0 <= float(b["moment"]) < 2
                        and float(b["eps4"] or 0) >= 0.1
                    )
                )
                tags += "C" if passed else "F"
        assert z["grades"] == tags
        if tags.startswith("CC"):
            errors = [
                100 * abs(4**k * a[T] / a[4 * T] - 1)
                for k in (2 / 3, models["pooled"], float(base[w]["beta"]))
            ]
            areas[c].append(errors)
        for label, pattern in (("first", "F"), ("pair", "FF")):
            val = (
                1 if pattern in tags else -1 if pattern in tags.replace("?", "F") else 0
            )
            assert int(z[label]) == val
        for j in range(1, 16):
            t = T * j
            if t > stop or (
                t == stop and table[stop]["state"] in ("highway", "censor")
            ):
                break
            windows += 1
            r = next(pred)
            v = next(win)
            assert v["rule"] == r["rule"] == w and int(v["j"]) == int(r["j"]) == j
            if start <= t:
                tag = "already"
            elif start <= t + T // 10:
                tag = "short"
            elif start <= t + T:
                tag = "event"
            elif stop < t + T and table[stop]["state"] == "censor":
                tag = "unknown"
            else:
                tag = "control"
            assert v["kind"] == tag
            times = [round(t / 2 ** (k / 8)) for k in range(5)]
            slopes = [
                math.log(a[x] / a[y]) / math.log(x / y)
                for x, y in zip(times, times[1:])
            ]
            B = math.log2(a[t] / a[t // 2])
            prior = math.log2(a[t // 2] / a[t // 4])
            width, height = int(table[t]["width"]), int(table[t]["height"])
            fill = a[t] / (width * height)
            alert = int(slopes[0] < 0.5 or slopes[0] > 0.85 or fill < 0.55)
            arguments = dict(
                logtime=math.log(j),
                distance=abs(B - 2 / 3),
                change=abs(B - prior),
                variation=statistics.pstdev(slopes),
                fill=fill,
                scale=math.log(a[t] / (t ** (2 / 3))),
                aspect=abs(math.log(width / height)),
                alarm=alert,
            )
            for key, value in arguments.items():
                compare(r[key], value)
            prob = logistic(models["augmented"], arguments)
            prev = logistic(models["time"], arguments)
            compare(prob, r["augmented"])
            compare(prev, r["time"])
            assert int(v["alarm"]) == alert == int(r["alarm"])
            assert (
                int(v["flag"])
                == int(r["flag"])
                == int(float(r["augmented"]) >= models["cutoff"])
            )
            categories[tag] += 1
            for k in ("alarm", "flag"):
                alerts[tag, k] += int(v[k])
                bytime[j][tag, k] += int(v[k])
            bytime[j][tag] += 1
            if tag in ("event", "control"):
                scored["window-time"][c].append(
                    (
                        (prob - int(tag == "event")) ** 2,
                        (prev - int(tag == "event")) ** 2,
                    )
                )
            if j == 1:
                for label in ("first", "pair"):
                    p = logistic(models[label], arguments)
                    compare(p, r[label])
                    y = int(z[label])
                    if y >= 0:
                        scored[label][c].append(
                            ((p - y) ** 2, (models[label]["rate"] - y) ** 2)
                        )
    assert phases == len(base) and next(pred, None) is None and next(win, None) is None
    for term in rows(f"output/{stage}-brier.csv"):
        if term["task"] not in scored:
            continue
        data = scored[term["task"]]
        scores = [[statistics.mean(item) for item in zip(*v)] for v in data.values()]
        u, v = map(statistics.mean, zip(*scores))
        compare(u, term["model"])
        compare(v, term["reference"])
        compare(u - v, term["difference"])
        assert len(data) == int(term["cycles"])
    for line in rows(f"output/{stage}-alarms.csv"):
        if int(line["j"]) == 0:
            assert categories[line["kind"]] == int(line["count"])
            for k in ("alarm", "flag"):
                assert alerts[line["kind"], k] == int(line[k])
    expected = next(rows(f"output/{stage}-area-summary.csv"))
    for i, k in enumerate(("fixed", "pooled", "own")):
        compare(
            statistics.mean(
                statistics.mean(e[i] for e in data) for data in areas.values()
            ),
            expected[k],
        )
    print(
        stage,
        phases,
        "phases",
        windows,
        "windows. All feature, onset, prediction, grade, Brier and area checks passed.",
    )
    print(
        "Extra diagnostic. Match the landmark mix of control windows to observed events, using counts."
    )
    for name in ("alarm", "flag"):
        F = (
            math.fsum(
                u["event"] * u["control", name] / u["control"] for u in bytime.values()
            )
            / categories["event"]
        )
        print(
            name,
            "sensitivity",
            alerts["event", name] / categories["event"],
            "time-matched control rate",
            F,
        )


if __name__ == "__main__":
    audit_checksums()
    certs("baseline")
    for group in sys.argv[1:] or ("train", "test"):
        check(group)
