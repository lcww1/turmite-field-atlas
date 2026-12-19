"""Repeat small-cost gap enumeration and check external-contact bounds."""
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
HEADER = ("contact_cap,gaps,stock_cap,first_queries,trials,later_queries,"
          "last_first_clock,last_later_clock")
BUDGETS = [(8, 2, 56), (11, 2, 16), (11, 3, 56), (12, 4, 56)]
CONTROLS = [
    (4, 2, 56, 7656, 0, 0, 208, 0),
    (5, 2, 16, 64964, 25, 354265, 241, 519),
    (6, 3, 56, 536012, 106, 192568, 477, 519),
    (7, 4, 56, 4119974, 399, 111640, 571, 285),
    (7, 5, 56, 4119974, 42, 2681, 571, 117),
]


def receipts():
    with (HERE / "counts.csv").open() as stream:
        if stream.readline().strip() != HEADER:
            raise ValueError("Unexpected header")
        rows = [tuple(map(int, r)) for r in csv.reader(stream)]
    if [r[:3] for r in rows] != BUDGETS:
        raise ValueError("Incorrect set or order of thresholds")
    for row in rows:
        _, _, _, initial, tests, later, high, stop = row
        if min(row) < 0 or not (0 < tests <= initial and tests <= later):
            raise ValueError(f"Inconsistent counters {row}")
        if high + stop >= 2400:
            raise ValueError(f"Unexpected clocks {row}")
    pairs = subprocess.check_output([sys.executable, "-B", str(HERE / "pairs.py")])
    if pairs != (HERE / "pairs.csv").read_bytes():
        raise ValueError("Small-cost gap catalogue changed")
    with (HERE / "pairs.csv").open() as stream:
        small = list(csv.DictReader(stream))
    if [int(row["consumed"]) for row in small] != [1] * 3 + [2] * 8:
        raise ValueError("Unexpected small-consumption cases")
    long = [row for row in small if row["column2"]]
    if len(long) != 1 or (long[0]["gap_reads"], long[0]["column2"]) != (
            "21000210002100", "0=1 1=1"):
        raise ValueError("Unexpected two-entrance supply")
    immediate = [row for row in small[:3] if row["column1"]]
    if len(immediate) != 1 or (immediate[0]["gap_reads"], immediate[0]["next_pairs"]) != (
            "010002", "12"):
        raise ValueError("Unexpected response to a one-contact gap")
    print(f"Checked the small-cost cases and {len(rows)} threshold receipts.", flush=True)
    return rows


def repeat(pair):
    exe, expected = pair
    output = subprocess.check_output([str(exe), *map(str, expected[:3])], text=True)
    actual = tuple(map(int, output.strip().split(",")))
    if actual != expected:
        raise ValueError(f"{exe.name} returned {actual} instead of {expected}")
    print(exe.name, *expected[:3], "OK", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true", help="Recompute every receipt twice")
    parser.add_argument("--jobs", type=int, default=1, help="Maximum simultaneous cases")
    args = parser.parse_args()
    if args.jobs < 1:
        parser.error("Need at least one worker")
    rows = receipts()
    cases = CONTROLS + (rows if args.full else [])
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
