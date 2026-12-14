"""Run to 10 billion from blank after validating the first-stage digest.

A dedicated supervisor keeps larger cases in a single queue. No input
to the worker is drawn from a later clock.
"""

from pathlib import Path
from concurrent.futures import ThreadPoolExecutor, as_completed
from design import digest, data
from run import hashed, now
from compare import rows
import sys
import os
import gzip
import subprocess
import fcntl
import shutil


def same_start(a, b):
    with gzip.open(a, "rb") as left, gzip.open(b, "rb") as right:
        while chunk := left.read(1048576):
            assert right.read(len(chunk)) == chunk, "event stream prefix"


def launch():
    root = Path(sys.argv[1]).resolve()
    exe = Path(sys.argv[2]).resolve()
    for name in ["FROZEN.sha256", "ENGINE.sha256", "LANDMARK.sha256"]:
        for item in Path(name).read_text().splitlines():
            sha, file = item.split("  ", 1)
            assert digest(file) == sha, file
    first = root / "landmark"
    folder = root / "follow"
    folder.mkdir(exist_ok=True)
    lock = (folder / "lock").open("a")
    fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    sig = hashed(exe)
    target = (data / "turns.txt").read_text().strip()
    standard = []
    big = []
    for r in rows("landmark.csv"):
        if r["stop"] != "budget":
            continue
        (big if int(r["area"]) >= 25000000 else standard).append(r)
    print(now(), sig, len(standard), len(big), flush=True)

    def run(r, cap):
        i = r["id"]
        base = folder / i
        out = folder / (i + ".csv")
        log = folder / (i + ".log.gz")
        marker = folder / (i + ".done")
        if marker.exists():
            assert marker.read_text().split()[:3] == [sig, hashed(out), hashed(log)]
            return
        assert shutil.disk_usage(folder).free > 48 * 2**30
        print(now(), i, "start", cap, flush=True)
        subprocess.run(
            [exe, r["word"], target, "10000000000", base, str(cap)], check=True
        )
        earlier = rows(first / (i + ".csv"))
        current = rows(out)
        assert len(current) > len(earlier)
        assert all(
            {**a, "stop": "same"} == {**b, "stop": "same"}
            for a, b in zip(earlier, current)
        )
        same_start(first / (i + ".log.gz"), log)
        q = current[-1]
        assert q["stop"] in ("budget", "highway", "resource")
        pending = folder / (i + ".pending")
        pending.write_text(" ".join((sig, hashed(out), hashed(log), now())) + "\n")
        os.replace(pending, marker)
        print(
            now(),
            i,
            q["stop"],
            q["clock"],
            q["events"],
            q["tiles"],
            q["period"],
            flush=True,
        )

    def larger():
        for r in big:
            run(r, 8000)

    with ThreadPoolExecutor(3) as p:
        jobs = [p.submit(larger)]
        jobs += [
            p.submit(run, r, 3800)
            for r in sorted(standard, key=lambda x: (x["full_check"] != "1", x["id"]))
        ]
        for j in as_completed(jobs):
            if j.exception():
                for k in jobs:
                    k.cancel()
                raise j.exception()
    print(now(), "complete", flush=True)


if __name__ == "__main__":
    launch()
