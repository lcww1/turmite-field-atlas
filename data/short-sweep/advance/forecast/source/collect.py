"""Collect the landmarks and exact joins without using any newly fitted model."""

import sys
import gzip
import csv
from pathlib import Path
from collections import defaultdict, Counter
import math
import io
import numpy as np
import subprocess
from observations import read, write, T
from outline import epsilon
from proofs import certify

if not __debug__:
    raise RuntimeError("Enable assertions")

fields = "state moment p dx dy t area width height x y d l r b u".split()
parts = ["rule", *fields, "eps4"]


def past(t):
    return [round(t * 2.0 ** (-k / 8)) for k in (0, 1, 2, 3, 4, 8, 16)]


ticks = sorted(
    {10**6, 10**7, 16 * T}
    | {round(T * 2.0 ** (k / 8)) for k in range(-16, 1)}
    | {t for j in range(1, 16) for t in past(j * T)}
)


def load(stage, word, prior):
    prev = t0 = 0
    states = {}
    lines = Path("work", stage, word + ".log").read_text().splitlines()
    for i, line in enumerate(lines):
        s, m, *numbers = line.split()
        r = dict(zip(parts, [word, s, float(m), *map(int, numbers), ""], strict=True))
        t = r["t"]
        a = r["area"]
        assert t == ticks[i] or (
            s in ("censor", "highway") and i == len(lines) - 1 and t < ticks[i]
        )
        assert t0 < t and prev <= a <= prev + t - t0 + int(not prev)
        assert r["l"] <= r["x"] <= r["r"] and r["b"] <= r["y"] <= r["u"]
        assert t % 2 == (r["x"] + r["y"]) % 2 == r["d"] % 2
        assert r["r"] - r["l"] + 1 == r["width"] and r["u"] - r["b"] + 1 == r["height"]
        if t in prior:
            assert all(int(prior[t][k]) == r[k] for k in fields[5:])
        assert (s == "highway") == (r["p"] > 0)
        if s == "boundary":
            tape = subprocess.check_output(
                ["work/frontier64", word, f"work/{stage}/{word}.{t}.snap"]
            )
            header, body = tape.split(b"\n", 1)
            z, b, c = header.split()
            assert t == int(z) and a == int(b) and abs(r["moment"] - float(c)) < 1e-8
            r["eps4"] = epsilon(np.loadtxt(io.BytesIO(body)))
            r["state"] = "square" if r["eps4"] >= 0.1 else "compact"
        if s not in ("highway", "censor"):
            if t in (2 * T, 4 * T, 8 * T, 16 * T):
                beta = math.log2(a / states[t // 2]["area"])
                fill = a / (r["width"] * r["height"])
                assert (
                    0.58 <= beta <= 0.76 and fill >= 0.45 and r["state"] != "square"
                ) == (r["state"] == "compact")
            else:
                assert s == "sample"
        else:
            assert i == len(lines) - 1
        states[t] = r
        t0 = t
        prev = a
    assert set(prior) <= states.keys() and len(prior) == 19
    assert t == 16 * T or s in ("highway", "censor")
    return list(states.values())


def run(stage):
    pop = [
        r
        for r in read("output/baseline.csv")
        if r["state"] == "compact" and r["panel"] == stage
    ]
    targets = {r["rule"] for r in pop}
    earlier = defaultdict(dict)
    with gzip.open("output/baseline-samples.csv.gz", "rt") as fp:
        for row in csv.DictReader(fp):
            if row["rule"] in targets:
                earlier[row["rule"]][int(row["t"])] = row
    assert set(earlier) == targets
    assert {p.stem for p in Path("work", stage).glob("*.log")} == targets
    stops = []
    proofs = []
    with gzip.open(f"output/{stage}-samples.csv.gz", "wt", newline="") as fp:
        writer = csv.DictWriter(fp, fieldnames=parts, lineterminator="\n")
        writer.writeheader()
        for rec in pop:
            w = rec["rule"]
            states = load(stage, w, earlier[w])
            writer.writerows(states)
            r = states[-1]
            if r["state"] == "highway":
                proofs.append(certify(r, stage)[0])
            stops.append(dict(cycle=rec["cycle"], phase=rec["phase"], **r))
    write(f"output/{stage}.csv", stops)
    if proofs:
        write(f"output/{stage}-proofs.csv", proofs)
    print(
        stage,
        len(pop),
        len(targets) * 19,
        "matched early samples",
        len(proofs),
        "full certificates",
        Counter(r["state"] for r in stops),
        flush=True,
    )


if __name__ == "__main__":
    run(sys.argv[1])
