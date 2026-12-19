#!/usr/bin/env python3
"""Audit all masks and replay a sample or the complete cap-seven tests."""
import argparse
import csv
import hashlib
from itertools import combinations
import os
from pathlib import Path
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
FIELDS = "axis,mask,split,queries,branches,exits,alarms,conflicts,depth,clock,sha256"


def require(condition, message):
    if not condition:
        raise ValueError(message)


def masks(axis, size):
    if axis == "col":
        for xs in combinations(range(7), size):
            if 0 in xs:
                yield sum(1 << x for x in xs)
    else:
        for ys in combinations(range(-7, 8), size):
            if ((0 in ys or 1 in ys)
                    and max(ys + (0,)) - min(ys + (0,)) <= 7):
                yield sum(1 << (y + 7) for y in ys)


def read_jobs(lines, cut, first=0, end=None):
    if end is None:
        end = 1 << cut
    jobs = {}
    for row in csv.reader(lines):
        radius, depth, k, *data = map(int, row)
        require(radius == 7 and depth == cut, "bad test specification")
        require(first <= k < end and k not in jobs, "duplicate or out-of-range job")
        require(len(data) == 7 and min(data) >= 0 and data[-1] < 4096, "bad counters")
        jobs[k] = data
    require(len(jobs) == end-first, "missing jobs")
    return jobs


def summary(jobs, cut):
    total = [sum(x) if i < 5 else max(x) for i, x in enumerate(zip(*jobs.values()))]
    require(total[1]+1 == sum(total[2:5]), "unclosed tree")
    digest = hashlib.sha256()
    for k in range(1 << cut):
        line = ",".join(map(str, [7, cut, k, *jobs[k]])) + "\n"
        digest.update(line.encode())
    return total + [digest.hexdigest()]


def check_cover(data, axis):
    expected = set(masks(axis, 5))
    require({m for a, m in data if a == axis} == expected, "wrong mask set")
    for count in range(1, 5):
        for m in masks(axis, count):
            require(any(m & n == m for n in expected), f"uncovered subset {m}")
    rows = [data[axis, m] for m in expected]
    merged = [sum(x) if i < 5 else max(x) for i, x in enumerate(zip(*(r[1:-1] for r in rows)))]
    print(axis, len(rows), "masks", merged, flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true", help="replay every included job")
    parser.add_argument("--jobs", type=int, default=1, help="number of C++ worker threads")
    args = parser.parse_args()
    require(1 <= args.jobs <= 32, "worker count outside [1,32]")
    data = {}
    with (HERE/"masks.csv").open() as stream:
        require(next(stream).strip() == FIELDS, "unexpected header")
        for axis, raw, *vals, digest in csv.reader(stream):
            key = axis, int(raw)
            require(key not in data and axis in ("row", "col"), "bad mask")
            cut, *counts = map(int, vals)
            require(len(counts) == 7 and min(counts) >= 0, "bad counts")
            require(cut == (14 if axis == "col" else 12), "wrong split")
            require(counts[1]+1 == sum(counts[2:5]), "unclosed mask tree")
            require(len(bytes.fromhex(digest)) == 32, "wrong digest length")
            data[key] = [cut, *counts, digest]
    check_cover(data, "col")
    require(data["col", 31][-3:-1] == [17, 993], "wrong width-five bound")
    if any(axis == "row" for axis, _ in data):
        check_cover(data, "row")
    samples = {}
    with (HERE/"samples.csv").open() as stream:
        reader = csv.reader(stream)
        next(reader)
        for axis, mask, k, *vals in reader:
            key = axis, int(mask)
            require(key in data and key not in samples, "bad control mask")
            samples[key] = int(k), list(map(int, vals))
    require(set(samples) == set(data), "missing controls")
    with tempfile.TemporaryDirectory() as tmp:
        for src in ("columns", "epochs"):
            exe = Path(tmp)/src
            subprocess.run([os.environ.get("CXX", "c++"), "-O3", "-std=c++17", "-pthread",
                            HERE.parent/(src + ".cpp"), "-o", exe], check=True)
            for (axis, m), expected in data.items():
                cut = expected[0]
                a, b = (m, 32767) if axis == "col" else (127, m)
                k, control = samples[axis, m]
                first, end = (0, 1 << cut) if args.full else (k, k+1)
                output = subprocess.check_output([exe, "7", str(args.jobs), str(cut), str(first),
                                                  str(end), str(a), str(b)], text=True)
                rows = read_jobs(output.splitlines(), cut, first, end)
                require(rows[k] == control, f"{src} control mismatch for {axis} {m}")
                if args.full:
                    require(summary(rows, cut) == expected[1:], f"{src} mismatch for {axis} {m}")
            print(src, "checked", len(data), "masks")


if __name__ == "__main__":
    main()
