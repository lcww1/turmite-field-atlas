"""Check even assignments which cannot realise the ordered path for a possible drawing match."""

import csv, sys, subprocess
from pathlib import Path

folder = Path(sys.argv[1])
sys.path.insert(0, str(Path(sys.argv[2]) / "tools"))
from shape_geometry import shape_word, edge_pattern


def load(p):
    with p.open() as f:
        return list(csv.DictReader(f))


descs = {
    q["entry"]: q
    for q in load(folder / "data/descriptors.csv")
    if q["source"] == "highways.csv.gz"
}
assignments = Path("work/eligible.txt").read_text().splitlines()
assert len(assignments) < 500
data = []
for row in assignments:
    n, i = row.split()
    d = descs[i]
    w = d["rule"]
    t = "".join(w[int(r["read"])] for r in load(folder / "periods" / (w + ".csv")))
    q = subprocess.run(
        [
            "work/shape_replay",
            n,
            d["period"],
            d["major"],
            d["minor"],
            d["winding"],
            "200000000",
        ],
        text=True,
        capture_output=True,
        check=True,
    ).stdout.split()
    assert len(q) == 4
    same = shape_word(q[-1]) == shape_word(t)
    assert not same
    data.append(
        dict(
            target=w,
            number=n,
            descriptor=i,
            same_order=same,
            same_drawing=edge_pattern(q[-1]) == edge_pattern(t),
            clock=q[0],
            dx=q[1],
            dy=q[2],
            turns=q[3],
        )
    )
if data:
    with (folder / "data/related.csv").open("w") as f:
        r = csv.DictWriter(f, fieldnames=data[0], lineterminator="\n")
        r.writeheader()
        r.writerows(data)
print(str(folder), len(data), sum(k["same_drawing"] for k in data))
