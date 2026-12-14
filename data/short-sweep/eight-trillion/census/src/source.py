"""Reproduce panels and gather the historical anchors from pinned local checkouts."""

import csv, subprocess, os, io, shutil, hashlib
from pathlib import Path
from collections import Counter

d = Path(__file__).resolve().parent.parent / "data"


def rows(f):
    with (d / f).open() as file:
        return list(csv.DictReader(file))


def extract(repo, rev, path):
    return subprocess.check_output(
        ["git", "-C", os.environ["PUB"] + "/" + repo, "show", rev + ":" + path]
    )


def write(name, rr):
    with (d / name).open("w") as f:
        w = csv.DictWriter(f, fieldnames=rr[0], lineterminator="\n")
        w.writeheader()
        w.writerows(rr)


atlas = "1506f68a20a89278f59c2d172ec7a8661a548bd4"
tim = "9f933d66bcbdf405a81095a7c95a655773cf95b4"
hwy = "7bd5d410a97c5b744ceac8c4ace1e883a9a2044d"
two = rows("two-minority-turns.csv")
cross = rows("crossing-candidates.csv")
candidates = {q["rule"] for q in cross}
old = {q["rule"] for q in two if q["in_138"] == "1"}
selected = {q["rule"] for q in two}


def source(where, tag, name):
    return list(csv.DictReader(io.StringIO(extract(where, tag, name).decode())))


def field(fn):
    return source(
        "turmite-field-atlas", atlas, "data/short-sweep/two-trillion/families/" + fn
    )


def paired(fn):
    return source("turmite-field-atlas", atlas, "studies/paired-growth/data/" + fn)


before = {
    q["rule"]: q
    for q in source("turmite-highway-atlas", hwy, "data/coverage/rules.csv")
    if q["rule"] in selected
}
a = source(
    "turmite-autoresearch",
    tim,
    "experiments/archive/2026-10-census-sweeps/results/sweep_2_12_100M.csv",
)
mirror = lambda s: s.translate(str.maketrans("LR", "RL"))
anchors = {mirror(q["rule"]): q for q in a if mirror(q["rule"]) in selected}
assert len(anchors) == len(before) == 115
out = []
for q in two:
    w = q["rule"]
    r = before[w]
    s = anchors[w]
    assert (q["ledger_status"], q["period"], q["exclusion"]) == (
        r["status"],
        r["period"],
        r["exclusion"],
    )
    out.append(
        dict(
            rule=w,
            tim=s["rule"],
            clock=s["steps"],
            width=s["width"],
            height=s["height"],
            stop=s["stop"],
            east=r["dx"],
            north=r["dy"],
            volunteer=r["volunteer_number"],
        )
    )
write("anchors.csv", out)
for f in ("samples", "stops"):
    write(
        "previous_" + f + ".csv",
        [
            q
            for q in field("data/" + f + ".csv")
            if q["word"] in (old | candidates if f == "samples" else old)
        ],
    )
prior = {
    q["word"]: q
    for q in field("derived/classes.csv")
    if q["study"] == "panel" and q["status"] == "slow" and q["word"].startswith("LRR")
}
assert set(prior) == candidates
assert len(prior) == 17
for q in cross:
    assert int(q["side_at_100B"]) == max(
        int(prior[q["rule"]][v]) for v in ("width", "height")
    )
positive = "LRRRRLLLLL"
isolated = "LRRLLRR"
for f in ("rules", "later"):
    write(
        "controls_" + f + ".csv",
        [q for q in paired(f + ".csv") if q["atlas"] in (positive, isolated)],
    )
