"""Check the receipts and rerun both independent LRL gap tests."""
import argparse
import csv
import os
import pathlib
import subprocess
import tempfile

HERE = pathlib.Path(__file__).resolve().parent
MODES = (-1, -2, -3, 4, 8, 9, 10, 11, 12, 23)


def numbers(row):
    if len(row) != 11:
        raise ValueError(f"wrong number of columns in {row}")
    return tuple(map(int, row))


def receipts():
    with (HERE / "counts.csv").open(encoding="utf-8", newline="") as fp:
        rows = csv.reader(fp)
        next(rows)
        data = [numbers(row) for row in rows]
    if tuple(row[0] for row in data) != MODES:
        raise ValueError("missing or unexpected test")
    for row in data:
        mode, first, tests, second, extra, exits, stale, clash, x, t, u = row
        if min(row[1:]) < 0 or not 0 < first or second < tests:
            raise ValueError(f"inconsistent counters in mode {mode}")
        if extra % 2 or exits + stale + clash != extra + tests + 1:
            raise ValueError(f"tree balance failure in mode {mode}")
        if max(x, t, u) >= 2400 or x > 54:
            raise ValueError(f"invalid bounds in mode {mode}")
    return data


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true", help="rerun all tests")
    args = parser.parse_args()
    expected = receipts()
    if not args.full:
        expected = [row for row in expected if row[0] in (-1, -2, 4, 8, 9)]
    with tempfile.TemporaryDirectory() as tmp:
        for name in ("lines", "steps"):
            exe = pathlib.Path(tmp) / name
            subprocess.run(
                [os.environ.get("CXX", "c++"), "-O3", "-std=c++17",
                 HERE / (name + ".cpp"), "-o", exe],
                check=True,
            )
            output = subprocess.check_output(
                [exe, *(str(row[0]) for row in expected)], text=True
            )
            actual = [numbers(row) for row in csv.reader(output.splitlines())]
            if actual != expected:
                raise ValueError(f"{name} replay differs from counts.csv")
            print(f"{name} reproduced {len(actual)} of {len(MODES)} tests")


if __name__ == "__main__":
    main()
