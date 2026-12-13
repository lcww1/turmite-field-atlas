"""Independent checks after the main run. At most four processes."""

from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import subprocess, sys, datetime, csv

src = Path(__file__).resolve().parent
live = Path(sys.argv[1]).resolve()
exe = Path(sys.argv[2]).resolve()
checks = Path(sys.argv[3]).resolve()
checks.mkdir(exist_ok=True, parents=True)
targets = {"LLLLRLLRLLLL": 4, "LLRLLLLLLLLR": 9, "LRLLLLLLLLRL": 10}


def log(*s):
    print(datetime.datetime.now(datetime.timezone.utc).isoformat(), *s, flush=True)


def run(w):
    if w == "witnesses":
        log("start sparse audit")
        subprocess.run(
            [sys.executable, "-B", src / "audit.py", live, exe / "audit", checks],
            check=True,
        )
        log("done sparse audit")
        return
    path = checks / (w + ".pair")
    if not path.exists():
        log("start", w)
        subprocess.run([exe / "pair", w, "100000000000", path], check=True)
    points = [a.split() for a in path.read_text().splitlines()]
    expected = {
        int(a[0]): a[:11]
        for a in [z.split() for z in (live / (w + ".samples")).read_text().splitlines()]
    }
    assert len(points) == 6
    for k, q in enumerate(points, 6):
        assert int(q[0]) == 10**k and q[:11] == expected[10**k], (
            w,
            k,
            q,
            expected[10**k],
        )
    log("done", w, points[-1])


with ThreadPoolExecutor(4) as pool:
    list(pool.map(run, ["witnesses", *targets]))
with (checks / "pair.csv").open("w") as f:
    z = csv.writer(f, lineterminator="\n")
    z.writerow(
        "word k t area width height x y heading xmin xmax ymin ymax resident retired".split()
    )
    for w, k in targets.items():
        for row in (checks / (w + ".pair")).read_text().splitlines():
            z.writerow([w, k, *row.split()])
log("all audits complete")
