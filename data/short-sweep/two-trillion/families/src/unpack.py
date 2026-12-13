"""Build the input logs expected by audit.py from the published CSV records."""

from pathlib import Path
import csv, shutil, sys
from collections import defaultdict

d = Path(__file__).resolve().parent.parent / "data"
target = Path(sys.argv[1])
target.mkdir(exist_ok=True, parents=True)
samples = defaultdict(list)
for row in csv.DictReader(open(d / "samples.csv")):
    w = row.pop("word")
    samples[w].append(" ".join(row.values()))
for row in csv.DictReader(open(d / "stops.csv")):
    w = row["word"]
    obs = samples[w]
    line = row["status"] + " " + obs[-1] + "\n"
    if row["status"] == "highway":
        line += " ".join(row[k] for k in ("period", "east", "north", "ray_checks"))
        shutil.copyfile(d / "period" / (w + ".csv"), target / (w + ".period.csv"))
    (target / (w + ".samples")).write_text("\n".join(obs) + "\n")
    (target / (w + ".done")).write_text(line + "\n")
