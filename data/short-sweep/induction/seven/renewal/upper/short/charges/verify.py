"""Check lifetime packing, cut costs and paired programs for the short-link bound."""
import argparse
import csv
from itertools import product
from pathlib import Path
import os
import shlex
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
PRIOR = HERE.parents[1] / "charges"


def require(value, message):
    if not value:
        raise ValueError(message)


def saved():
    with (HERE/"counts.csv").open() as f:
        require(f.readline().strip() ==
                "phase,cost,calls,exits,stops,over,sets,placements,clock,depth,offset", "header")
        rows = list(csv.reader(f))
    require([(r[0], int(r[1])) for r in rows] ==
            [(p, i) for p in "st" for i in range(1, 32)], "coverage")
    for r in rows:
        level, calls, exits, stops, over, sets, places, clock, depth, offset = map(int, r[1:])
        require(min(map(int, r[1:])) >= 0 and places >= sets, "counter")
        require(clock < 4096 and depth < 64 and offset < 64, "guard")
        if r[0] == "t":
            require(over == 0 and calls == exits+stops and calls >= places, "open terminal")
            require(clock <= 993 and depth < 18, "high-site deadline")
        else:
            require(calls >= exits+stops+over and sets <= exits, "store")
    t = rows[31:]
    sums = [sum(int(r[i]) for r in t) for i in (2, 3, 4)]
    maxima = [max(int(r[i]) for r in t) for i in (8, 9)]
    with (HERE/"bounds.csv").open() as f:
        next(f)
        result, = csv.reader(f)
        require(list(map(int, result)) == [1, 31, 32, *sums, *maxima], "summary")
    for filename, n in (("controls.csv", 18), ("counts.csv", 29)):
        with (PRIOR/filename).open() as f:
            prior = [r[1:] for r in csv.reader(f) if r[0] == "1"]
        require(len(prior) == 2*n and prior[:n] == rows[:n], "shared library")
        for a, b in zip(prior[n:], t):
            require(a[6:8] == b[6:8], "alignment count")
        if n == 18:
            controls = prior
    print("Budget 31, terminal calls", sums[0], "max clock and depth", *maxima, flush=True)
    return controls, rows


def pack():
    # For each stride, enumerate every possible placement of an interval
    # of each lifetime, including each parity at the two-slot stride.
    for stride in range(1, 8):
        selected = {d for d in range(7) if (d+1) % stride == 0}
        require(len(selected) == 7//stride, "slot count")
        for life in range(1, 8):
            for f in range(8-life):
                hits = len(selected.intersection(range(f, f+life)))
                require(hits >= life//stride, "interval cover")
                if stride == 2:
                    require(hits == life//2 + (life%2)*(f%2), "odd slot identity")
    for a,b,c in product(range(8), repeat=3):
        if not ((a == 7 or b >= 6) and (b == 7 or c >= 6)):
            continue
        require(min(a,b+1) == 7-(7-a)-max(0,6-b), "height disjunction")
        columns = range(2, min(a,c+2)+1)
        weighted = sum(6 if b >= d-1 else 8 for d in columns)
        k = max(0, min(a,c+2)-1)
        require(weighted == 8*k-2*min(k,b), "middle gap")
    require(11*82-398 == 12*42 and 4*92-13*(17+3) == 2*54, "arithmetic")
    print("All lifetime intervals and peak triples checked.", flush=True)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--full", action="store_true")
    args = cli.parse_args()
    pack()
    controls, rows = saved()
    expected = rows if args.full else controls
    with tempfile.TemporaryDirectory() as tmp:
        for name in ("derive", "review"):
            out = Path(tmp)/name
            subprocess.run([*shlex.split(os.getenv("CXX", "c++")), "-std=c++17", "-O3",
                            str(PRIOR/(name+".cpp")), "-o", str(out)], check=True)
            data = subprocess.check_output([out, str(len(expected)//2), "1"], text=True)
            require(list(csv.reader(data.splitlines())) == expected, name+" mismatch")
            print(name, "matched all levels through", len(expected)//2, flush=True)


if __name__ == "__main__":
    main()
