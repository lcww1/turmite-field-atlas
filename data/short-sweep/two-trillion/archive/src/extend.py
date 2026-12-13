from pathlib import Path
import csv, sys, subprocess
from concurrent.futures import ThreadPoolExecutor

base = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(Path(sys.argv[1]) / "tools"))
from shape_geometry import shape_word, edge_pattern


def rows(p):
    with p.open() as f:
        return list(csv.DictReader(f))


assign = {
    q["entry"]: q
    for q in rows(base / "data/descriptors.csv")
    if q["source"] == "highways.csv.gz"
}


def run(q):
    n = q["number"]
    a = q["literal"]
    w = q["target"]
    t = "".join(w[int(r["read"])] for r in rows(base / "periods" / (w + ".csv")))
    b = assign[q["assignment"]]
    call = subprocess.run(
        [
            "work/shape_replay",
            n,
            b["period"],
            b["major"],
            b["minor"],
            b["winding"],
            "510000000",
        ],
        capture_output=True,
        text=True,
    )
    if call.returncode:
        print(n, call.stderr.strip(), flush=True)
        return q
    clk, x, y, turn = call.stdout.strip().split()
    same = shape_word(turn) == shape_word(t)
    q.update(
        same_order=same,
        same_drawing=edge_pattern(turn) == edge_pattern(t),
        probe=clk,
        turns=turn,
    )
    if same:
        rep = subprocess.run(
            ["work/replay", a, str(len(t)), x, y, clk],
            text=True,
            capture_output=True,
            check=True,
        )
        _, path, pose, full = rep.stderr.split()
        q.update(path=path, pose=pose, full=full)
    return q


p = base / "data/comparisons.csv"
if not p.exists():
    import gzip

    data = list(csv.DictReader(gzip.open(p.with_suffix(".csv.gz"), "rt")))
else:
    data = rows(p)
todo = [r for r in data if not r["probe"]]
with ThreadPoolExecutor(6) as pool:
    out = list(pool.map(run, todo))
print(
    "additional results",
    len(out),
    sum(bool(x["probe"]) for x in out),
    sum(x["same_order"] == True for x in out),
)
if out:
    with (base / "data/extension.csv").open("w") as f:
        z = csv.DictWriter(f, fieldnames=out[0], lineterminator="\n")
        z.writeheader()
        z.writerows(out)
