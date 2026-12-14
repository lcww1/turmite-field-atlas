"""Independently replay every physical word at the specified stage."""

from pathlib import Path
import fcntl
import sys
import subprocess
import os
from concurrent.futures import ThreadPoolExecutor, as_completed
from design import data, read
from run import hashed, now


def execute():
    root = Path(sys.argv[1]).resolve()
    binary = Path(sys.argv[2]).resolve()
    stage = sys.argv[3]
    assert stage in ("landmark", "follow")
    target = (data / "turns.txt").read_text().strip()
    raw = root / stage
    records = list(read(data / "panel.csv"))
    if stage == "follow":
        eligible = {
            q["id"] for q in read(Path("landmark.csv")) if q["stop"] == "budget"
        }
        records = [r for r in records if r["id"] in eligible]
    audit = root / ("proof-" + stage)
    audit.mkdir(exist_ok=True)
    marker = (audit / "lock").open("a")
    fcntl.flock(marker, fcntl.LOCK_EX | fcntl.LOCK_NB)
    signature = hashed(binary)
    print(now(), stage, len(records), signature, flush=True)
    from retry import screen

    screen(root, stage, records, target)
    standard = []
    large = []
    giant = []
    for r in records:
        i = r["id"]
        e = list(read(raw / (i + ".csv")))[-1]
        q = (int(e["right"]) + 65 - int(e["left"])) * (
            int(e["top"]) + 3 - int(e["bottom"])
        )
        r["rank"] = (e["stop"] != "highway", r["full_check"] != "1", i)
        (
            standard if q <= 700 * 2**20 else large if q <= 2800 * 2**20 else giant
        ).append(r)

    def run(r):
        i = r["id"]
        verified = audit / (i + ".pass")
        if verified.exists():
            assert verified.read_text().splitlines()[0] == signature
            return
        hashes = (raw / (i + ".done")).read_text().split()
        assert [hashed(raw / (i + ext)) for ext in (".csv", ".log.gz")] == hashes[1:3]
        cmd = [binary, r["word"], target, raw / i, audit / i]
        print(now(), i, "start", flush=True)
        check = subprocess.run(cmd, capture_output=True, text=True)
        if check.returncode or not check.stdout.endswith(",pass\n"):
            raise RuntimeError((i, check.returncode, check.stderr))
        tmp = audit / (i + ".pending")
        tmp.write_text(signature + "\n" + check.stdout + now() + "\n")
        os.replace(tmp, verified)
        print(now(), i, check.stdout.strip(), flush=True)

    def broad():
        for r in sorted(large, key=lambda r: r["rank"]):
            run(r)

    with ThreadPoolExecutor(3) as pool:
        jobs = [pool.submit(broad)] if large else []
        jobs += [pool.submit(run, r) for r in sorted(standard, key=lambda r: r["rank"])]
        for j in as_completed(jobs):
            if j.exception():
                for k in jobs:
                    k.cancel()
                raise j.exception()
    for r in giant:
        run(r)
    print(now(), "complete", flush=True)


if __name__ == "__main__":
    execute()
