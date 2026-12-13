"""Collect the completed independent logs into portable small tables."""

import csv
from pathlib import Path
import shutil, sys

d = Path(__file__).resolve().parent.parent / "data"
live = Path(sys.argv[1])
audits = Path(sys.argv[2])
period = d / "period"
period.mkdir(exist_ok=True)


def read(name):
    with (d / name).open() as f:
        return list(csv.DictReader(f))


def write(name, rows):
    with (d / name).open("w") as f:
        z = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator="\n")
        z.writeheader()
        z.writerows(rows)


def fields(names, values):
    return dict(zip(names.split(), values, strict=True))


state = "t area width height x y heading xmin xmax ymin ymax"
metrics = state + " tiles cold_bytes reloaded"
points = []
stops = []
checks = []
for q in read("before.csv"):
    w = q["word"]
    rows = (live / (w + ".samples")).read_text().splitlines()
    done = (live / (w + ".done")).read_text().splitlines()
    independent = (audits / (w + ".check")).read_text().splitlines()
    assert rows[-1] == done[0].split(" ", 1)[1], w
    for line in rows:
        points.append(dict(word=w, **fields(metrics, line.split())))
    checks.append(dict(word=w, **fields(state, independent[0].split())))
    flag = done[0].split()[0]
    tail = done[1].split() + independent[1].split() if flag == "highway" else [""] * 9
    stops.append(
        dict(
            word=w,
            status=flag,
            t=rows[-1].split()[0],
            **fields(
                "period east north ray_checks path pose full additive_checks seed_sites",
                tail,
            ),
        )
    )
    if flag == "highway":
        shutil.copyfile(live / (w + ".period.csv"), period / (w + ".csv"))
        shutil.copyfile(audits / (w + ".seed.csv"), period / (w + ".seed.csv"))
write("samples.csv", points)
write("stops.csv", stops)
write("checks.csv", checks)
