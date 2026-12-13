"""Run from the study root. Pass one or more words with completed highway stops."""

from pathlib import Path
import sys, subprocess, concurrent.futures


def run(w):
    dest = Path("work/late")
    if (dest / (w + ".check")).exists():
        return
    a, b = (Path("work/live") / (w + ".done")).read_text().splitlines()
    assert a.split()[0] == "verified_highway"
    result = subprocess.run(
        ["build/onset", w, "work/live/" + w + ".zstblocks", *b.split()],
        capture_output=True,
    )
    if result.returncode:
        raise RuntimeError(result.stderr)
    row = result.stderr.decode().strip().split(",")
    assert row[0] == w and row[1:4] == b.split() and row[7] == a.split()[1]
    (dest / (w + ".csv")).write_bytes(result.stdout)
    (dest / (w + ".row")).write_bytes(result.stderr)
    print(result.stderr.decode().strip(), flush=True)
    r = subprocess.run(
        ["build/second", *row[:7]],
        input=result.stdout,
        stdout=subprocess.PIPE,
        check=True,
    )
    (dest / (w + ".check")).write_bytes(r.stdout)
    print(r.stdout.decode(), flush=True)


with concurrent.futures.ThreadPoolExecutor(3) as pool:
    list(pool.map(run, sys.argv[1:]))
