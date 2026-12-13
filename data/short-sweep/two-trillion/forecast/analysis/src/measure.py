"""Use the terminal snapshots to remeasure morphology. Requires numpy and compiled frontier."""
import math

import csv, subprocess, io, hashlib, sys
from pathlib import Path
import numpy as np


def frontier(w, filename, terminal):
    raw = subprocess.check_output(["build/frontier", w, filename])
    head, points = raw.split(b"\n", 1)
    t, n, c = head.split()
    assert [int(t), int(n)] == terminal[:2]
    if not points:
        return float(c), None, None
    xy = np.loadtxt(io.BytesIO(points))
    x, y = (xy - xy.mean(axis=0)).T
    radius = np.hypot(x, y)
    theta = np.arctan2(y, x)
    filt = radius > 0
    f = np.column_stack(
        [np.ones(len(x))]
        + [v(k * theta) for k in range(1, 9) for v in (np.cos, np.sin)]
    )[filt]
    gram = f.T @ f + np.diag([0] + [len(x) * 5e-7] * 16)
    score = np.linalg.solve(gram, f.T @ radius[filt])
    return float(c), len(x), math.hypot(score[7], score[8]) / radius.mean()


folder = Path(sys.argv[1])
out = Path(sys.argv[2])
out.mkdir(exist_ok=True, parents=True)
for item in csv.DictReader(open("depth/predictions.csv")):
    w = item["rule"]
    if (out / (w + ".csv")).exists() or not (folder / (w + ".done")).exists():
        continue
    snap = folder / (w + ".zstblocks")
    l = (folder / (w + ".done")).read_text().splitlines()
    status, *a = l[0].split()
    with snap.open("rb") as f:
        digest = hashlib.file_digest(f, "sha256").hexdigest()
    rec = dict(rule=w, sha256=digest, stop=status, circ4="", outer="", eps4="")
    if status == "complete":
        c, n, e = frontier(w, snap, list(map(int, a)))
        assert c == float(l[1])
        rec.update(circ4=c, outer=n, eps4=e)
    with (out / (w + ".tmp")).open("w") as f:
        wr = csv.DictWriter(f, fieldnames=rec, lineterminator="\n")
        wr.writeheader()
        wr.writerow(rec)
    (out / (w + ".tmp")).replace(out / (w + ".csv"))
    print(w, rec["stop"], rec["circ4"], rec["eps4"], flush=True)
