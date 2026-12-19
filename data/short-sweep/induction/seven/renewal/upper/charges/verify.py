"""Check pre-entry costs and upper bounds on useful replacement."""
import argparse
import csv
import os
from pathlib import Path
import shlex
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
TARGET = {0: 28, 1: 29, 4: 34}
SMALL = {k: 18 for k in TARGET}
HEADER = "penalty,phase,cost,calls,exits,stops,over,sets,placements,clock,depth,offset"


def require(value, message):
    if not value:
        raise ValueError(message)


def saved(filename, budgets):
    with (HERE / filename).open() as stream:
        require(stream.readline().strip() == HEADER, f"{filename} header")
        rows = list(csv.reader(stream))
    expected = [(str(k), phase, str(c)) for k, n in budgets.items()
                for phase in ("s", "t") for c in range(1, n+1)]
    require([tuple(r[:3]) for r in rows] == expected, f"{filename} levels")
    tables = {k: [] for k in budgets}
    for row in rows:
        k, phase = int(row[0]), row[1]
        c, calls, exits, stops, over, sets, places, clock, depth, offset = map(int, row[2:])
        require(min(int(x) for x in row[2:]) >= 0, "negative counter")
        require(clock < 4096 and depth < 64 and offset < 64, "guard")
        require(exits + stops + over <= calls and sets <= places, "counter identity")
        if phase == "t":
            require(calls == exits + stops and calls >= places, "unfinished terminal")
        else:
            require(calls > 0 and sets <= exits and places <= 105*sets, "store")
        tables[k].append(row[1:])
    return tables


def check():
    small = saved("controls.csv", SMALL)
    full = saved("counts.csv", TARGET)
    totals = []
    for k, n in TARGET.items():
        require(small[k][:18] == full[k][:18], "prefix mismatch")
        for a, b in zip(small[k][18:], full[k][n:]):
            require(a[6:8] == b[6:8], "pre-placement mismatch")
        rows = full[k][n:]
        counts = [sum(int(r[i]) for r in rows) for i in [2, 3, 4]]
        maxima = [max(int(r[i]) for r in rows) for i in [8, 9]]
        require(maxima[0] <= 993 and maxima[1] < 18, "high-site deadline")
        totals.append([str(i) for i in [k, n, n+1, *counts, *maxima]])
    with (HERE / "bounds.csv").open() as stream:
        require(stream.readline().strip() == "penalty,budget,minimum,calls,exits,stops,clock,depth",
                "bounds header")
        require(list(csv.reader(stream)) == totals, "summary mismatch")
    # The rounded column inequality below is linear for e >= 2.
    for e in (0, 1, 2):
        require(2*((83+2*e+2)//3) >= 56+e, "rounding")
    return small, full


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true")
    args = parser.parse_args()
    small, full = check()
    compiler = shlex.split(os.getenv("CXX", "c++"))
    with tempfile.TemporaryDirectory() as temp:
        for name in ["derive", "review"]:
            exe = Path(temp)/name
            subprocess.run([*compiler, "-O3", "-std=c++17", HERE/(name+".cpp"), "-o", exe],
                           check=True)
            for k, n in (TARGET if args.full else SMALL).items():
                lines = subprocess.check_output([exe, str(n), str(k)], text=True)
                require(list(csv.reader(lines.splitlines())) == (full if args.full else small)[k],
                        f"{name} mismatch at penalty {k}")
                print(name, "penalty", k, "agrees through", n, flush=True)


if __name__ == "__main__":
    main()
