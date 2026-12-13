"""Rebuild the compatibility and source rows from the specified checkout roots."""

from pathlib import Path
import os, csv

root = Path(os.environ["D"])
high = Path(os.environ["HIGHWAY"]) / "data/coverage"
tim = (
    Path(os.environ["TIM"]) / "experiments/archive/2026-10-square-ring-fillers/results"
)


def records(path):
    with path.open() as f:
        return list(csv.DictReader(f))


def put(name, rows):
    with open(name, "w") as f:
        table = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator="\n")
        table.writeheader()
        table.writerows(rows)


mirror = str.maketrans("LR", "RL")
old = records(root / "rules.csv")
assert len(old) == 236
roster = {
    r["rule"]: (i, r)
    for i, r in enumerate(records(high / "evidence/non-highway-roster.csv"), 2)
}
census = {r["rule"]: (i, r) for i, r in enumerate(records(high / "rules.csv"), 2)}
p6 = {r["rule"]: (i, r) for i, r in enumerate(records(tim / "p6_classes.csv"), 2)}
fixed = {r["rule"] for r in records(root / "trillion/depth/fits.csv")}
selected = []
cores = []
for i, r in enumerate(old, 2):
    w = r["rule"]
    if not (w * 5).startswith("LRLLL"):
        continue
    j, known = roster.get(w, ("", {}))
    k, q = census[w]
    n, record = p6[w.translate(mirror)]
    selected.append(
        dict(
            word=w,
            field_line=i,
            display=r["display"],
            paired92=w in fixed,
            last_move=r["moves"],
            visited=r["visited"],
            width=r["width"],
            height=r["height"],
            coverage_line=k,
            status=q["status"],
            prior_line=j,
            basis=known.get("family", ""),
            mirror=record["rule"],
            p6_line=n,
            p6_class=record["cls"],
            p6_visited=record["visited"],
        )
    )
    if r["display"] == "square":
        cores.append(w)
assert len(selected) == 15 and len(cores) == 7
put("compatible.csv", selected)
put("samples.csv", [r for r in records(root / "samples.csv") if r["rule"] in cores])
