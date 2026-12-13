"""Check the public roster against both files from the pinned census checkout."""

import csv
import hashlib
import sys
from pathlib import Path

folder = Path(sys.argv[1]) / "experiments/active/2026-11-survivor-slow-growers/results"


def source(name, digest):
    file = folder / name
    if hashlib.sha256(file.read_bytes()).hexdigest() != digest:
        raise ValueError(f"{file} differs from the pinned source")
    with file.open() as f:
        return list(csv.DictReader(f))


classes = source("classes.csv", "9d867159426bae92ad873f63eb786be63b1a4ec9a12509e2d7ce510b827da8a6")
growth = source(
    "growth_fit.csv", "096595257ceb7f7a76203a0457f268898d2793a5321f3ae1227f1a9b75db0f1b"
)
slow = {r["rule"]: r for r in classes if r["cls"] == "slow"}
with open("data/roster.csv") as f:
    roster = list(csv.DictReader(f))
if (
    len(classes) != 702
    or len(growth) != 143
    or len(roster) != 143
    or set(slow) != {v["rule"] for v in growth}
):
    raise ValueError("cohort")
fits = {r["rule"]: r for r in growth}
if set(slow) != {v["tim"] for v in roster} or len(slow) != 143:
    raise ValueError("roster")
for row in roster:
    w = row["tim"]
    if row["atlas"] != w.translate(str.maketrans("LR", "RL")):
        raise ValueError(w)
    for k in range(7, 12):
        v = row[f"s1e{k}"]
        if fits[w][f"s1e{k}"] != v or (k >= 10 and slow[w][f"side_1e{k}"] != v):
            raise ValueError((w, k))
print("143 slow rows out of 702, both sources and all five side columns agree.")
