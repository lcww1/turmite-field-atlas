"""Run a predeclared stage on disjoint words. Check pressure between batches."""

import csv, hashlib, sys, time, pathlib as pl, subprocess as sp, concurrent.futures as cf
from datetime import datetime, timezone


def now():
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def pressure():
    while (
        int(
            sp.check_output(
                ["/usr/sbin/sysctl", "-n", "kern.memorystatus_vm_pressure_level"]
            )
        )
        != 1
    ):
        time.sleep(10)


def launch(args):
    pressure()
    sp.run(["work/trial", stage, *args], check=True)
    assert all((target / (w + ".log")).exists() for w in args)


if __name__ == "__main__":
    assert __debug__
    stage = sys.argv[1]
    threads = int(sys.argv[2])
    target = pl.Path("work") / stage

    def read(path):
        return list(csv.DictReader(open(path)))

    cohort = read("plans/panels.csv")
    if stage != "baseline":
        if stage == "test":
            sp.run(["shasum", "-a", "256", "-c", "plans/lock.sha256"], check=True)
        cohort = [
            r
            for r in read("output/baseline.csv")
            if r["state"] == "compact" and r["panel"] == stage
        ]
    todo = [r["rule"] for r in cohort if not (target / (r["rule"] + ".log")).exists()]
    print(now(), stage, "todo", len(todo), flush=True)
    tasks = [todo[i : i + 4] for i in range(0, len(todo), 4)]
    with cf.ThreadPoolExecutor(threads) as pool:
        for i, _ in enumerate(pool.map(launch, tasks)):
            if i % 20 == 0:
                print(now(), i * 4, flush=True)
    print(now(), "finished", len(cohort), flush=True)
