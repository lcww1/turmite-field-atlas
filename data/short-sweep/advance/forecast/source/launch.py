"""Training may overlap the baseline survey. No test walk continues before lock."""

import concurrent.futures as cf
import csv, subprocess, sys, time
from pathlib import Path
from run import now, pressure

if not __debug__:
    raise RuntimeError("Enable assertions")
stage = sys.argv[1]
assert stage in ("train", "test")
subprocess.run(
    [
        "shasum",
        "-a",
        "256",
        "-c",
        "plans/design.sha256" if stage == "train" else "plans/lock.sha256",
    ],
    check=True,
)
panel = [
    r["rule"] for r in csv.DictReader(open("plans/panels.csv")) if r["panel"] == stage
]
assert len(set(panel)) == len(panel)
root = Path("work") / stage


def launch(words):
    pressure()
    subprocess.run(["work/follow", stage, *words], check=True)
    assert all((root / (w + ".log")).is_file() for w in words)


def eligible():
    for w in panel:
        if (root / (w + ".log")).is_file():
            continue
        first = Path("work/baseline") / (w + ".log")
        while not first.exists():
            if stage != "train":
                raise FileNotFoundError(first)
            time.sleep(1)
        kind = first.read_text().splitlines()[-1].split()[2]
        if kind == "boundary":
            while not Path("output/baseline.csv").is_file():
                time.sleep(2)
            kind = next(
                row["state"]
                for row in csv.DictReader(open("output/baseline.csv"))
                if row["rule"] == w
            )
        if kind == "compact":
            yield w


print(now(), "starting", stage, flush=True)
workers = int(sys.argv[2])
jobs = set()
count = 0
with cf.ThreadPoolExecutor(max_workers=workers) as pool:
    batch = []
    for w in eligible():
        if stage == "train" and not Path("output/baseline.csv").is_file():
            cap = min(workers, 2)
        else:
            cap = workers
        batch.append(w)
        if len(batch) == 4:
            while len(jobs) >= cap:
                done, jobs = cf.wait(jobs, return_when=cf.FIRST_COMPLETED)
                for p in done:
                    p.result()
                count += len(done) * 4
                if count % 80 == 0:
                    print(now(), stage, count, flush=True)
            jobs.add(pool.submit(launch, batch))
            batch = []
    if batch:
        jobs.add(pool.submit(launch, batch))
    for p in jobs:
        p.result()
print(now(), "completed", stage, len(list(root.glob("*.log"))), flush=True)
