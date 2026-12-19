"""Recompute LRL supply ceilings at successive final crossings."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import csv
import os
from pathlib import Path
import shlex
import subprocess
import sys
import tempfile


HERE = Path(__file__).resolve().parent
HEADER = "consumed,forbidden_supply,stock_cap,first_queries,tests,later_queries,last_first_clock,last_later_clock"
BASE = (2, 4, 9, 9, 15, 18, 21, 24, 27, 30)
LAST = 11
LARGER = 6
FOUR = 8
CONTROLS = [
    (4, 12, 15, 7656, 21, 52222, 208, 227),
    (5, 21, 56, 64964, 28, 2937338, 241, 541),
    (6, 24, 15, 536012, 115, 684867, 477, 312),
    (7, 30, 56, 4119974, 267, 45892, 571, 269),
]


def data():
    with (HERE / "counts.csv").open() as stream:
        if stream.readline().strip() != HEADER:
            raise ValueError("Unexpected table header")
        rows = [tuple(map(int, r)) for r in csv.reader(stream)]
    keys = [(i, b + 1, 56) for i, b in enumerate(BASE, 1)]
    keys.extend((i, FOUR if i == 4 else 8, 16) for i in range(3, LARGER + 1))
    keys.extend((i, max(8, i), 15) for i in range(3, LAST + 1))
    if [r[:3] for r in rows] != keys:
        raise ValueError("Missing, unsorted or incorrect budgets")
    for row in rows:
        _, _, _, initial, tests, later, high, stop = row
        if min(row) < 0 or not initial or initial < tests or later < tests:
            raise ValueError(f"Inconsistent counters {row}")
        if (not tests and (later or stop)) or max(high, stop) >= 2400:
            raise ValueError(f"Inconsistent clocks {row}")
    print(f"Checked {len(rows)} thresholds through consumption {LARGER} at stock 16 and {LAST} at stock 15.", flush=True)
    return rows


def repeat(pair):
    exe, expected = pair
    output = subprocess.check_output([str(exe), *map(str, expected[:3])], text=True)
    found = tuple(map(int, output.strip().split(",")))
    if found != expected:
        raise ValueError(f"{exe.name} returned {found} instead of {expected}")
    print(exe.name, *expected[:3], "OK", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true", help="Repeat both complete searches")
    parser.add_argument("--jobs", type=int, default=1, help="Maximum simultaneous cases")
    args = parser.parse_args()
    if args.jobs < 1:
        parser.error("Need at least one worker")
    rows = data()
    panel = HERE / "witness"
    if subprocess.check_output([sys.executable, "-B", str(panel / "replay.py")]) != (panel / "sites.csv").read_bytes():
        raise ValueError("Prepared witness differs from its saved table")
    cases = CONTROLS + (rows if args.full else rows[:3])
    with tempfile.TemporaryDirectory() as tmp:
        bins = []
        for name in ("lines", "epochs"):
            exe = Path(tmp) / name
            subprocess.run([*shlex.split(os.environ.get("CXX", "c++")), "-O3", "-std=c++17",
                            str(HERE / (name + ".cpp")), "-o", str(exe)], check=True)
            bins.append(exe)
        runs = [(exe, r) for r in sorted(cases, key=lambda r: -r[3]-r[5]) for exe in bins]
        with ThreadPoolExecutor(max_workers=args.jobs) as pool:
            list(pool.map(repeat, runs))


if __name__ == "__main__":
    main()
