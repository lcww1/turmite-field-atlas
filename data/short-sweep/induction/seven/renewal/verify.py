#!/usr/bin/env python3
"""Check the LRL turnover receipts and replay both independent implementations."""
import argparse
import csv
from hashlib import sha256
import os
from pathlib import Path
import shlex
import subprocess
import tempfile


HERE = Path(__file__).resolve().parent
PREFIX = ("numerator", "denominator", "split")
FIELDS = (
    "queries", "extra_branches", "west_exits", "radius_stops", "parity_conflicts",
    "budget_stops", "max_x", "last_query", "max_initial_nonzeros",
)
SPLIT = 12
SIZE = 1 << SPLIT


def require(ok, msg):
    if not ok:
        raise ValueError(msg)


def manifest():
    needed = {"turnover.cpp", "chrono.cpp", "verify.py", "jobs.csv", "summary.csv"}
    seen = set()
    for line in (HERE / "SHA256SUMS").read_text().splitlines():
        digest, name = line.split(maxsplit=1)
        path = (HERE / name.lstrip("*")).resolve()
        rel = path.relative_to(HERE).as_posix()
        require(rel not in seen, f"Duplicate manifest entry {rel}")
        require(sha256(path.read_bytes()).hexdigest() == digest, f"Hash mismatch for {rel}")
        seen.add(rel)
    require(needed <= seen, f"Missing manifest entries {sorted(needed - seen)}")


def numbers(records):
    for row in records:
        require(len(row) == 4 + len(FIELDS), f"Wrong row length {row}")
        require(all(v.isascii() and v.isdecimal() for v in row), f"Invalid counter {row}")
        yield tuple(map(int, row))


def saved(name, column):
    with (HERE / name).open(encoding="ascii", newline="") as source:
        rows = csv.reader(source)
        require(tuple(next(rows)) == PREFIX + (column,) + FIELDS, f"Wrong header in {name}")
        return list(numbers(rows))


def aggregate(rows):
    # The split assigns a single owner to each counted event. Sharing
    # prefixes has no effect on a maximum.
    return tuple((sum if j < 6 else max)(items)
                 for j, items in enumerate(zip(*(row[4:] for row in rows))))


def receipts():
    controls = saved("summary.csv", "jobs")
    jobs = saved("jobs.csv", "job")
    require([row[:4] for row in controls] ==
            [(a, 1, 0, 1) for a in range(2, 7)] + [(7, 1, SPLIT, SIZE)],
            "Incomplete or unsorted summary")
    require([row[:4] for row in jobs] ==
            [(7, 1, SPLIT, j) for j in range(SIZE)], "Incomplete or unsorted job list")
    for row in controls + jobs:
        q, extra = row[4:6]
        x, t, initial = row[-3:]
        require(q > 0 and extra % 2 == 0 and extra <= 2*q, f"Invalid branch counts {row}")
        require(x <= min(t, 49) and t <= 2400 and initial <= min(56, t),
                f"Out-of-range maximum {row}")
    for row in controls:
        require(row[5] + 1 == sum(row[6:10]), f"Tree identity failed {row}")
    require(aggregate(jobs) == controls[-1][4:], "Jobs disagree with summary")
    print(f"Checked {len(jobs)} jobs, all control rows and the SHA-256 manifest.", flush=True)
    return controls, jobs


def run(exe, workers, a, split=0, first=0, end=1):
    batch = (split, first, end)
    options = (workers,) + batch if exe.name == "turnover" else batch + (workers,)
    command = [str(exe), str(a), "1", *map(str, options)]
    output = subprocess.check_output(command, text=True)
    rows = sorted(numbers(csv.reader(output.splitlines())))
    require([row[:4] for row in rows] ==
            [(a, 1, split, j) for j in range(first, end)], f"Incomplete run {command}")
    return rows


def same(actual, expected, name):
    require(len(actual) == len(expected), f"Length mismatch for {name}")
    for left, right in zip(actual, expected):
        require(left == right, f"{name} produced {left}, expected {right}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true", help="Recompute every archived row twice")
    parser.add_argument("--jobs", type=int, default=1, help="Worker threads per search (1 to 32)")
    args = parser.parse_args()
    if not 1 <= args.jobs <= 32:
        parser.error("--jobs must be between 1 and 32")
    manifest()
    controls, jobs = receipts()
    deep = [r for r in jobs if r[-3] >= 18]
    require(len(deep) == 134 and controls[-1][-3:] == (19, 874, 33),
            "Recheck the height and prefix implications")
    compiler = shlex.split(os.environ.get("CXX", "c++"))
    with tempfile.TemporaryDirectory() as folder:
        reference = None
        for name in ("turnover", "chrono"):
            exe = Path(folder) / name
            subprocess.run([*compiler, "-O3", "-std=c++17", "-pthread",
                            str(HERE / (name + ".cpp")), "-o", str(exe)], check=True)
            for row in controls[:-1] if args.full else controls[:3]:
                actual = run(exe, 1, row[0])
                same(actual, [row[:3] + (0,) + row[4:]], name)
            trial = run(exe, min(args.jobs, 16), 3, 4, 0, 16)
            require(aggregate(trial) == controls[1][4:], f"Split control failed for {name}")
            if reference is not None:
                same(trial, reference, name)
            reference = trial
            # The preceding pair must already have visited x=18 before
            # a viable candidate for level 13 can be examined.
            subprocess.run([*compiler, "-O3", "-std=c++17", "-pthread", "-DAUDIT_LIMIT=13",
                            str(HERE / (name + ".cpp")), "-o", str(exe)], check=True)
            if args.full:
                same(run(exe, args.jobs, 7, SPLIT, 0, SIZE), jobs, name)
                print(f"{name} matched every archived row.", flush=True)
            else:
                for j in (546, 2338, 1381):
                    same(run(exe, 1, 7, SPLIT, j, j + 1), jobs[j:j + 1], name)
                print(f"{name} matched controls 2–4, a split control and three guarded jobs at 7.", flush=True)


if __name__ == "__main__":
    main()
