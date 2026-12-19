"""Rebuild two fresh-cut searches and verify the period and site bounds."""
import argparse
import csv
from pathlib import Path
import os
import subprocess
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent


def parse(lines, k):
    rows = [list(map(int, line)) for line in csv.reader(lines)]
    if len(rows) != k:
        raise ValueError("missing level")
    for i, row in enumerate(rows, 1):
        if len(row) != 9 or row[0] != i or min(row) < 0 or row[6] >= 4096:
            raise ValueError(f"bad row {i}")
        if i <= k-2 and not (0 < row[4] <= row[5]):
            raise ValueError(f"missing library {i}")
        if i > k-2 and (row[4] or row[5]):
            raise ValueError(f"extra library {i}")
    return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true", help="include the expensive top levels")
    parser.add_argument("--jobs", type=int, default=2, choices=range(1, 9))
    args = parser.parse_args()
    levels = 20
    with (HERE/"counts.csv").open() as stream:
        next(stream)
        saved = parse(stream, levels)
    with TemporaryDirectory() as tmp:
        checks = []
        n = levels if args.full else 11
        for name in ("blocks", "recompute"):
            exe = Path(tmp)/name
            subprocess.run([os.getenv("CXX", "c++"), "-std=c++17", "-O3", "-pthread", HERE/(name+".cpp"),
                            "-o", exe], check=True)
            actual = parse(subprocess.check_output([exe, str(n), str(args.jobs)], text=True).splitlines(), n)
            checks.append(actual)
            if actual != checks[0]:
                raise ValueError("searches disagree")
            if args.full:
                if actual != saved:
                    raise ValueError("published count mismatch")
            elif any(a[:5] + a[6:] != b[:5] + b[6:] for a, b in zip(actual[:-2], saved)) \
                    or actual[-2][:4] != saved[n-2][:4]:
                raise ValueError("lower-level mismatch")
            print(name, "agrees through", n, flush=True)
    depth = 0
    costs = []
    for row in saved:
        depth = max(depth, row[7])
        costs.append(depth+1)
    values = (levels, depth, max(r[6] for r in saved), 4*levels+2,
              1+4*sum(costs), 4*sum(costs[16:]))
    with (HERE/"bounds.csv").open() as stream:
        next(stream)
        row, = csv.reader(stream)
    if tuple(map(int, row)) != values:
        raise ValueError("derived bound mismatch")
    print("entries, depth, clock, period factor, offset, density divisor", *values)


if __name__ == "__main__":
    main()
