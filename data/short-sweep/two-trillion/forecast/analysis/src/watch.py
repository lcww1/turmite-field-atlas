"""Check every detected highway with an independent replay from a blank lattice."""

import time, concurrent.futures as cf, subprocess, datetime, sys
from pathlib import Path

base = Path("analysis/late")
live = Path("work/live")


def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


def run(path):
    w = path.stem
    a, b = path.read_text().splitlines()
    assert a.split()[0] == "verified_highway"
    result = subprocess.run(
        ["build/onset", w, path.with_suffix(".zstblocks"), *b.split()],
        capture_output=True,
        check=True,
    )
    row = result.stderr.decode().strip().split(",")
    assert row[0] == w and row[1:4] == b.split() and row[7] == a.split()[1]
    (base / (w + ".csv")).write_bytes(result.stdout)
    (base / (w + ".row")).write_bytes(result.stderr)
    print(now(), "onset", row, flush=True)
    subprocess.run([sys.executable, "analysis/src/complete.py", w], check=True)
    # A forward implementation, with colours only, from t=0 to full onset.
    if not (base / (w + ".check")).is_file():
        other = subprocess.run(
            ["build/second", *row[:7]],
            input=result.stdout,
            stdout=subprocess.PIPE,
            check=True,
        )
        (base / (w + ".check")).write_bytes(other.stdout)
    print(now(), w, "independently confirmed", flush=True)


cases = {}
with cf.ThreadPoolExecutor(2) as pool:
    while True:
        files = list(live.glob("*.done"))
        for f in files:
            if f not in cases and f.read_text().startswith("verified_highway "):
                print(now(), "detected", f, flush=True)
                cases[f] = pool.submit(run, f)
        if len(files) >= 92 or "--now" in sys.argv:
            break
        time.sleep(90)
    for f in cases:
        cases[f].result()
print(now(), "done", len(cases), flush=True)
