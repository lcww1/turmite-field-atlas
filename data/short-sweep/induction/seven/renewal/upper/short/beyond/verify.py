"""Recheck the offset-five receipts for high LRL gaps."""
import argparse
import csv
from pathlib import Path
import os
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
N = 1 << 14


def require(test, reason):
    if not test:
        raise ValueError(reason)


def totals(rows):
    cols = list(zip(*rows))
    return tuple(sum(c) if i < 5 else max(c) for i, c in enumerate(cols))


def archive():
    with (ROOT / "jobs.csv").open() as stream:
        records = [tuple(map(int, r.values())) for r in csv.DictReader(stream)]
    require([r[0] for r in records] == list(range(N)), "missing or duplicated job")
    rows = [r[1:] for r in records]
    for q, branches, exits, stale, conflicts, depth, clock in rows:
        require(min(q, branches, exits, stale, conflicts, depth, clock) >= 0 and
                depth < 60 and clock < 2048, "invalid counts or search guard")
    values = totals(rows)
    require(values == (5142834413627, 436281957598, 58923488002, 44526813144, 332831656453, 19, 1062), "unexpected search total")
    require(values[1]+1 == sum(values[2:5]), "unaccounted leaves")
    with (ROOT / "subjobs.csv").open() as stream:
        split = list(csv.reader(stream))
    require(len(split) == 49, "expected three sets of sixteen subjobs")
    for i, (name, job) in enumerate((("lines", 15357), ("epochs", 16381), ("epochs", 16374))):
        group = split[1+16*i:17+16*i]
        require(all(r[0] == name for r in group), "wrong program for subjob")
        part = [tuple(map(int, r[1:])) for r in group]
        require([r[0] for r in part] == [job+k*N for k in range(16)], "wrong subjob IDs")
        require(totals(r[1:] for r in part) == rows[job], "subjob aggregation")
    return rows


def search(binary, jobs, r, split, start, stop, columns, peak):
    args = [r, jobs, split, start, stop, columns, peak]
    raw = subprocess.check_output([binary, *map(str, args)], text=True)
    data = sorted(tuple(map(int, line)) for line in csv.reader(raw.splitlines()))
    require([v[:3] for v in data] == [(r, split, i) for i in range(start, stop)],
            "unexpected job identifiers")
    return [v[3:] for v in data]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jobs", type=int, choices=range(1, 33), default=1)
    choice = parser.add_mutually_exclusive_group()
    choice.add_argument("--full", action="store_true", help="repeat both large searches")
    choice.add_argument("--range", nargs=2, type=int, metavar=("START", "STOP"))
    parser.add_argument("--program", choices=("lines", "epochs"))
    args = parser.parse_args()
    start, stop = args.range or ((0, N) if args.full else (358, 359))
    if not 0 <= start < stop <= N:
        parser.error("range must be a nonempty subinterval of [0,16384)")
    rows = archive()
    with tempfile.TemporaryDirectory() as work:
        for name in ([args.program] if args.program else ["lines", "epochs"]):
            binary = Path(work) / name
            subprocess.run([os.environ.get("CXX", "c++"), "-std=c++17", "-O3", "-pthread",
                            ROOT / (name + ".cpp"), "-o", binary], check=True)
            # Splitting by the first six binary decisions must not
            # change the aggregate. Ternary branches do not use a bit.
            for split in (0, 6):
                control = search(binary, args.jobs, 5, split, 0, 1 << split, 3, 4)
                require(totals(control) == (1193974, 129642, 33779, 10169, 85695, 10, 292),
                        f"failed control in {name}")
            got = search(binary, args.jobs, 7, 14, start, stop, 5, 6)
            require(got == rows[start:stop], f"job mismatch in {name}")
            print(name, "matched controls and", stop-start, "jobs")


if __name__ == "__main__":
    main()
