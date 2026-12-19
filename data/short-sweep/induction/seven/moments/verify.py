"""Reproduce restricted-entry bounds from symbolic and line-crossing implementations."""
import argparse
import csv
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
CASES = [
    ("moment", 40, [1, 2, 3, 4, 5, 6, 7], 73, (17, 848)),
    ("two", 7, [0, 0, 1, 1, 1, 1, 1], 85, (17, 911)),
    ("three", 3, [0, 0, 0, 1, 1, 1, 1], 277, (16, 852)),
]


def decode(lines, start, end):
    saved = {}
    for line in lines:
        r, split, job, *values = map(int, line)
        if r != 7 or split != 10 or job in saved or len(values) != 7 or min(values) < 0:
            raise ValueError("invalid partition row")
        saved[job] = values
    if sorted(saved) != list(range(start, end)):
        raise ValueError("incomplete partition")
    return saved


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true")
    parser.add_argument("--jobs", type=int, default=1)
    args = parser.parse_args()
    if not 1 <= args.jobs <= 32:
        parser.error("jobs must be in [1,32]")
    with TemporaryDirectory() as tmp:
        exes = []
        for name in ("walk", "weighted"):
            exe = Path(tmp)/name
            subprocess.run([os.getenv("CXX", "c++"), "-std=c++17", "-O3", "-pthread",
                            HERE/(name+".cpp"), "-o", exe], check=True)
            exes.append(exe)
        for name, budget, weights, example, maxima in CASES:
            with (HERE/(name+".csv")).open() as stream:
                reader = csv.reader(stream)
                next(reader)
                data = decode(reader, 0, 1024)
            cols = list(zip(*data.values()))
            stats = [sum(col) for col in cols[:5]]
            if stats[1]+1 != sum(stats[2:]) or tuple(map(max, cols[5:])) != maxima:
                raise ValueError("inconsistent global counts")
            print(name, *stats, *maxima, flush=True)
            lo, hi = (0, 1024) if args.full else (example, example+2)
            for exe in exes:
                output = subprocess.check_output([exe, *map(str, [7, args.jobs, 10, lo, hi,
                                                  budget, *weights])], text=True)
                rows = decode(csv.reader(output.splitlines()), lo, hi)
                for i, answers in rows.items():
                    if data[i] != answers:
                        raise ValueError(f"{exe.name} disagrees at {name} job {i}")
    print("Both implementations agree with the selected receipts")


if __name__ == "__main__":
    main()
