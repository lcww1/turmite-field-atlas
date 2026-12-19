"""Check how far the next cuts have already been crossed before the last entry."""
import argparse
import csv
import os
from pathlib import Path
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent


def parse(lines, budget):
    records = [(phase, *map(int, rest)) for phase, *rest in csv.reader(lines)]
    if [(row[0], row[1]) for row in records] != [
        (phase, level) for phase in ("s", "t") for level in range(1, budget + 1)
    ]:
        raise ValueError("wrong level coverage")
    for phase, k, calls, exits, stops, over, sets, anchors, t, x, y in records:
        if min(calls, exits, stops, sets, anchors, t, x, y) < 0 or over or sets > anchors:
            raise ValueError(f"invalid counters at {phase} {k}")
        if calls < exits + stops or t >= 4096 or x >= 64 or y >= 64:
            raise ValueError(f"invalid tree or guard at {phase} {k}")
        if phase == "t" and (calls != exits + stops or calls < anchors or x >= 18 or t > 993):
            raise ValueError(f"unclosed terminal search or missed deadline at {k}")
    return records


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true")
    args = parser.parse_args()
    cases = []
    for width, name, n, small in ((1, "one", 15, 8), (2, "two", 8, 4)):
        with (HERE / (name + ".csv")).open() as stream:
            ref = parse(stream, n)
        with (HERE / f"small{width}.csv").open() as stream:
            control = parse(stream, small)
        if control[:small] != ref[:small]:
            raise ValueError("inconsistent library")
        for k in range(small):
            if control[small+k][6:8] != ref[n+k][6:8]:
                raise ValueError("inconsistent alignment counts")
        print("offset", width, "minimum prior exits", n+1,
              "terminal calls", sum(r[2] for r in ref[n:]), flush=True)
        cases.append((width, n, ref) if args.full else (width, small, control))
    with tempfile.TemporaryDirectory() as td:
        for stem in ("early", "rebuilt"):
            exe = Path(td) / stem
            subprocess.run([os.environ.get("CXX", "c++"), "-std=c++17", "-O3",
                            HERE / (stem + ".cpp"), "-o", exe], check=True)
            for width, n, ref in cases:
                output = subprocess.check_output([exe, str(n), str(width)], text=True)
                if parse(output.splitlines(), n) != ref:
                    raise ValueError(f"{stem} mismatch at offset {width}")
                print(stem, "matched", width, n, flush=True)


if __name__ == "__main__":
    main()
