"""Historical extracts for a retrospective boundary comparison only."""

import csv, subprocess, io, os
from crossing import ROOT, save, mirror
from collections import defaultdict

out = ROOT / "comparison"


def rows(repo, rev, path):
    data = subprocess.check_output(
        ["git", "-C", os.environ["PUB"] + "/" + repo, "show", rev + ":" + path]
    )
    return list(csv.DictReader(io.StringIO(data.decode())))


def field(path):
    return rows(
        "turmite-field-atlas",
        "1506f68a20a89278f59c2d172ec7a8661a548bd4",
        "data/short-sweep/" + path,
    )


def past(path):
    return field("two-trillion/families/data/" + path)


def eligible(w):
    return (
        5 <= len(w) <= 10
        and min(w.count("R"), w.count("L")) == 2
        and w not in (w + w)[1:-1]
    )


ledger = rows(
    "turmite-highway-atlas",
    "7bd5d410a97c5b744ceac8c4ace1e883a9a2044d",
    "data/coverage/rules.csv",
)
status = [
    {k: q[k] for k in ("rule", "length", "status", "period", "exclusion", "mc_long")}
    for q in ledger
    if eligible(q["rule"])
]
save(out / "short-ledger.csv", status)
save(out / "short-sides.csv", [q for q in past("sides.csv") if eligible(q["word"])])
repairs = {r["word"] for r in past("gaps.csv") if eligible(r["word"])}
save(
    out / "repairs.csv",
    [
        q
        for q in past("samples.csv")
        if q["word"] in repairs and int(q["t"]) in (10**8, 10**9, 10**10, 10**11)
    ],
)
tim = rows(
    "turmite-autoresearch",
    "9f933d66bcbdf405a81095a7c95a655773cf95b4",
    "experiments/active/2026-11-survivor-slow-growers/results/classes.csv",
)
save(out / "tim-classes.csv", [q for q in tim if eligible(q["rule"])])
save(
    out / "short-checks.csv",
    [
        q
        for q in field("samples.csv")
        if eligible(q["rule"]) and int(q["moves"]) in (10**10, 10**11, 20647503732)
    ],
)
save(
    out / "after-100B.csv",
    [
        {k: q[k] for k in ("rule", "moves", "highway_period_east_north")}
        for q in field("trillion/depth/endpoints.csv")
        if q["rule"] in ("LRLRL", "LRRLR")
    ],
)
