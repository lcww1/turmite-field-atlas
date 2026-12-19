"""Validate the complete partition, replay controls, and check the time bound."""
import argparse
import csv
from hashlib import sha256
import os
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
FIELDS = "radius,split,job,queries,forks,exits,alarms,conflicts,depth,clock"
SPLIT = 15


def require(ok, msg):
    if not ok:
        raise ValueError(msg)


def load(lines, r, cut, start, end):
    jobs = {}
    for line in csv.reader(lines):
        radius, bits, k, reads, forks, exits, alarms, conflicts, depth, clock = map(int, line)
        require((radius, bits) == (r, cut) and start <= k < end and k not in jobs,
                f"bad partition or duplicate {k}")
        require(reads > 0 and min(forks, exits, alarms, conflicts, depth, clock) >= 0
                and depth <= clock < 4096, f"bad counts for {k}")
        jobs[k] = (reads, forks, exits, alarms, conflicts, depth, clock)
    require(len(jobs) == end-start, "missing jobs")
    return jobs


def totals(rows):
    columns = list(zip(*rows.values()))
    result = [sum(values) if i < 5 else max(values) for i, values in enumerate(columns)]
    require(result[1]+1 == sum(result[2:5]), "binary tree not closed")
    return result


def run(*args):
    return subprocess.check_output(args, cwd=HERE, text=True)


def receipts():
    for folder in (HERE, HERE/"regions", HERE/"zigzag"):
        for item in (folder/"SHA256SUMS").read_text().splitlines():
            digest, name = item.split()
            require(sha256((folder/name).read_bytes()).hexdigest() == digest, name)
    with (HERE/"r6.csv").open() as stream:
        require(next(stream).strip() == FIELDS, "schema")
        rows = load(stream, 6, SPLIT, 0, 1 << SPLIT)
    with (HERE/"bound.csv").open() as stream:
        bound, = csv.DictReader(stream)
    nums = list(map(int, bound.values()))
    result = totals(rows)
    require(nums[:2] == [6, 1 << SPLIT] and result == nums[2:9], "summary")
    width = 1 + result[5]
    diameter = 6 + width
    table = run(sys.executable, "-B", "zigzag/sweep.py", str(diameter), "6", "3605")
    require(table == (HERE/"zigzag/bounds.csv").read_text(), "shift calculation")
    shifts = max(int(z["shifts"]) for z in csv.DictReader(table.splitlines()))
    time = run(sys.executable, "-B", "moving/check.py", "--diameter", str(diameter),
               "--shifts", str(shifts))
    window = int(time.split()[-1])
    require(nums[9:] == [7, width, diameter, shifts, window], "thresholds")
    print(f"Verified {len(rows):,} jobs, {result[1]:,} forks, depth {width-1}, "
          f"last query {result[-1]}, {shifts:,} shifts and window {window:,}")
    return rows


def check(args):
    jobs = receipts()
    print(run(sys.executable, "-B", "trace.py").strip())
    require(run(sys.executable, "-B", "witness/replay.py") == (HERE/"witness/results.csv").read_text(),
            "painted examples")
    extra = ["--full"] if args.full else []
    print(run(sys.executable, "-B", "regions/verify.py", "--against", "r6.csv",
              "--jobs", str(args.jobs), *extra).strip())
    small = [list(map(int, s.split())) for s in (HERE/"regions/small.txt").read_text().splitlines()]
    with tempfile.TemporaryDirectory() as tmp:
        for src in ("potential", "epochs"):
            exe = Path(tmp)/src
            run(os.environ.get("CXX", "c++"), "-std=c++17", "-O3", "-pthread",
                src+".cpp", "-o", exe)

            def replay(r, cut, start, end):
                raw = run(exe, str(r), str(args.jobs), str(cut), str(start), str(end))
                return load(raw.splitlines(), r, cut, start, end)

            for r, *expected in small[:5 if args.full else 4]:
                require(totals(replay(r, 0, 0, 1)) == expected, f"{src} r={r}")
            # Splitting repeats the common prefix reads but owns each decision and leaf once.
            require(totals(replay(4, 8, 0, 256))[1:] == small[3][2:], f"{src} split")
            if args.full:
                start, end = 0, 1 << SPLIT
            elif args.range:
                start, end = args.range
            else:
                start, end = 1344, 1408
            actual = replay(6, SPLIT, start, end)
            for k, row in actual.items():
                require(row == jobs[k], f"{src} mismatch on job {k}")
            print(f"{src} agrees on controls and {end-start:,} radius-six jobs")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jobs", type=int, default=1)
    part = parser.add_mutually_exclusive_group()
    part.add_argument("--full", action="store_true", help="replay both complete trees")
    part.add_argument("--range", type=int, nargs=2, metavar=("FIRST", "END"))
    args = parser.parse_args()
    if not 1 <= args.jobs <= 32 or (args.range and not 0 <= args.range[0] < args.range[1] <= 1 << SPLIT):
        parser.error("use 1-32 jobs and a nonempty range within [0,32768)")
    check(args)
