"""Select comparison cases and run the walker with inline departure counters."""

import concurrent.futures
import csv
import subprocess
import sys
from pathlib import Path


def read(p):
    with open(p) as f:
        return list(csv.DictReader(f))


cases = [
    r
    for r in read("data/rules.csv")
    if r["role"] == "comparison"
    and (int(r["family_longest_streak"]) >= 18 or int(r["strict_turns"]))
]
assert len(cases) == 7
plans = []
for c in cases:
    prev = [r for r in read("data/routes.csv") if r["atlas"] == c["atlas"]][-1]
    d = int(prev["side"]) // 2 - int(prev["across"])
    plans.append(
        {
            "tim": c["tim"],
            "atlas": c["atlas"],
            "fit": int(c["family_longest_streak"]) >= 18,
            "inset": d,
        }
    )
dest = Path(sys.argv[1])
with (dest / "selection.csv").open("w", newline="") as f:
    out = csv.DictWriter(f, plans[0], lineterminator="\n")
    out.writeheader()
    out.writerows(plans)
if "--select" in sys.argv:
    sys.exit()


def run(c):
    subprocess.run(["nice", "-n", "15", sys.argv[2], c["atlas"], dest], check=True)
    print(c["tim"], (dest / (c["atlas"] + ".checks")).read_text().splitlines()[-1], flush=True)


with concurrent.futures.ThreadPoolExecutor(max_workers=7) as pool:
    list(pool.map(run, cases))
