"""Run either the 1B measurement stage or a fresh 10B verification + extension."""

import csv
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime, timezone
import fcntl
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import sys
import time
from design import read, digest, data


def now():
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def hashed(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def launch():
    root = Path(sys.argv[1]).resolve()
    binary = Path(sys.argv[2]).resolve()
    stage = sys.argv[3]
    assert stage in ("landmark", "follow")
    cases = list(read(data / "panel.csv"))
    target = (data / "turns.txt").read_text().strip()
    for name in ["FROZEN.sha256", "ENGINE.sha256"] + (
        ["LANDMARK.sha256"] if stage == "follow" else []
    ):
        for item in Path(name).read_text().splitlines():
            sha, file = item.split("  ", 1)
            assert digest(file) == sha, file
    if stage == "follow":
        eligible = {
            r["id"] for r in read(Path("landmark.csv")) if r["stop"] == "budget"
        }
        cases = [r for r in cases if r["id"] in eligible]
    folder = root / stage
    folder.mkdir(parents=True, exist_ok=True)
    lock = (folder / "lock").open("a")
    fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    signature = hashed(binary)
    print(now(), stage, len(cases), signature, flush=True)

    def run(r):
        i = r["id"]
        base = folder / i
        marker = base.with_suffix(".done")
        out = base.with_suffix(".csv")
        log = Path(str(base) + ".log.gz")
        if marker.exists():
            assert marker.read_text().split()[:3] == [
                signature,
                hashed(out),
                hashed(log),
            ]
            return
        while True:
            pressure = (
                subprocess.run(
                    ["/usr/sbin/sysctl", "-n", "kern.memorystatus_vm_pressure_level"],
                    capture_output=True,
                    text=True,
                ).stdout.strip()
                if sys.platform == "darwin"
                else "1"
            )
            if pressure not in ("2", "4") and shutil.disk_usage(root).free > 64 * 2**30:
                break
            time.sleep(20)
        cap = 3800
        print(now(), i, "start", flush=True)
        subprocess.run(
            [
                binary,
                r["word"],
                target,
                str(10 ** (9 if stage == "landmark" else 10)),
                base,
                str(cap),
            ],
            check=True,
        )
        rows = list(read(out))
        if stage == "follow":
            prefix = list(read(root / "landmark" / f"{i}.csv"))
            assert all(
                {**a, "stop": "same"} == {**b, "stop": "same"}
                for a, b in zip(rows, prefix, strict=False)
            )
            assert len(rows) > len(prefix)
        last = rows[-1]
        assert last["stop"] in ("budget", "highway", "resource")
        temporary = base.with_suffix(".pending")
        temporary.write_text(
            " ".join((signature, hashed(out), hashed(log), now())) + "\n"
        )
        os.replace(temporary, marker)
        print(
            now(),
            i,
            last["stop"],
            last["clock"],
            last["events"],
            last["tiles"],
            last["period"],
            flush=True,
        )

    # Spread potential sibling memory peaks.
    ordered = sorted(cases, key=lambda r: (r["suffix"], r["id"]))
    with ThreadPoolExecutor(max_workers=3) as p:
        jobs = [p.submit(run, r) for r in ordered]
        for j in as_completed(jobs):
            if j.exception():
                for k in jobs:
                    k.cancel()
                raise j.exception()
    print(now(), "complete", flush=True)


if __name__ == "__main__":
    launch()
