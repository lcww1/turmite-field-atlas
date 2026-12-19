"""Check the LRL peak and lifetime constraints, including two C++17 replays."""
import argparse
import csv
from itertools import product
import os
from pathlib import Path
import shlex
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parent
HEADER = ("offset_limit,peak,split,job,first_queries,candidates,second_queries,"
          "extra_branches,exits,stale,conflicts,max_x,last_first_clock,"
          "last_second_clock").split(",")


def require(test, message):
    if not test:
        raise ValueError(message)


def numbers(reader):
    out = []
    for row in reader:
        values = tuple(map(int, row))
        require(len(values) == len(HEADER) and min(values) >= 0, f"bad row {row}")
        out.append(values)
    return out


def total(rows):
    return tuple(sum(col) if k < 7 else max(col)
                 for k, col in enumerate(list(zip(*rows))[4:]))


def check(rows, limit, peak, split):
    require([r[:4] for r in rows] == [(limit, peak, split, j) for j in range(1 << split)],
            "missing or unsorted jobs")
    for row in rows:
        q, tr, s, extra, _, _, _, x, first, second = row[4:]
        require(tr <= min(q, s) and extra % 2 == 0 and extra <= 2*(q+s),
                "candidate or branch count outside range")
        require(x <= min(54, first) and max(first, second) < 2400, "guard")
    q, tr, s, extra, exits, stale, conflicts, *rest = total(rows)
    require(extra + tr + 1 == exits + stale + conflicts, "tree not closed")
    return total(rows)


def run(exe, limit, peak, split, start, stop, jobs):
    result = subprocess.check_output([exe, *map(str, (limit, peak, split, start, stop, jobs))],
                                     text=True)
    return sorted(numbers(csv.reader(result.splitlines())))


def windows():
    # Every possible useful pair, written in x-q, first read in x-f.
    for q in range(1, 8):
        for f in range(q):
            slots = set(range(f, q))
            size = q-f
            one = [r for r in range(1, 7) if {r-1, r} <= slots]
            two = [r for r in range(1, 6) if {r-1, r, r+1} <= slots]
            require(len(one) == size-1 and len(two) == max(0, size-2), "slot counts")
            if size >= 3:
                require(bool(slots & {2, 4}), "three-entrance link missed")
            if size >= 4:
                require(3 in slots and (f == 3 or 3 in one) and (q == 4 or 4 in one),
                        "four-entrance link misclassified")
            if f >= 4:
                require(size <= 2 or (q, f) == (7, 4), "three-entrance exception")


def heights():
    # Each symbol represents a whole class of heights, 5 or less, 6, 7 or more.
    for word in product((5, 6, 7), repeat=4):
        if any(a < 7 and b < 6 for a, b in zip(word, word[1:])):
            continue
        a, b, c, d = word
        forced = d >= 6 and a < 7
        require((a, b, c).count(5) - 1 <= forced, "low-gap triple")
        # A position d having no age-one or age-two deep read is marked
        # when high enough, or covered by a marked writer at c or a.
        require(d >= 7 or c >= 7 or a >= 7 or forced, "mark coverage")
        if a < 7:
            for q in range(5, 8):
                for f in range(4, q):
                    if word[3-(q-f)] >= q:
                        require(q-f <= 2, "writer too shallow for age three")


def marks():
    # The mark at index 1 is followed by a distance between 1 and 5.
    # Any longer distance would share the prefix with distance 5.
    for before, distance in product((0, 1), range(1, 6)):
        points = [before, 1] + [0]*(distance-1) + [1]
        if all(points[i] or points[i-1] or points[i-3]
               for i in range(3, len(points))):
            require(distance <= 4 and (distance <= 2 or before), "mark spacing")


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--jobs", type=int, choices=range(1, 17), default=1)
    group = cli.add_mutually_exclusive_group()
    group.add_argument("--range", type=int, nargs=2)
    group.add_argument("--full", action="store_true")
    args = cli.parse_args()
    windows()
    heights()
    marks()
    with (ROOT/"jobs.csv").open() as f:
        reader = csv.reader(f)
        require(next(reader) == HEADER, "wrong header")
        data = numbers(reader)
    whole = check(data, 4, 6, 7)
    require(whole == (28323919775, 307497150, 154020655224, 15993538678, 2931676723,
                      1084185893, 12285173213, 16, 888, 857), "wrong target totals")
    print("peak six, offsets zero through three", *whole, flush=True)
    if args.range and not 0 <= args.range[0] < args.range[1] <= len(data):
        cli.error("use a nonempty half-open range in 0 through 128")
    tiny = min(data, key=lambda r: r[4]+r[6])[3]
    lo, hi = (0, len(data)) if args.full else args.range or (tiny, tiny+1)
    with TemporaryDirectory() as td:
        for name in ("direct", "counter"):
            exe = Path(td)/name
            subprocess.run([*shlex.split(os.environ.get("CXX", "c++")), "-std=c++17", "-O3",
                            "-pthread", ROOT/(name + ".cpp"), "-o", exe], check=True)
            for split in (0, 4):
                rows = run(exe, 2, 6, split, 0, 1 << split, args.jobs)
                require(check(rows, 2, 6, split) ==
                        (409157, 2009, 8773630, 871954, 202664, 27919, 643381, 10, 417, 490),
                        "split control differs from earlier paired search")
            actual = run(exe, 4, 6, 7, lo, hi, args.jobs)
            require(actual == data[lo:hi], f"job mismatch in {name}")
            print(name, "agrees on controls and", hi-lo, "jobs", flush=True)


if __name__ == "__main__":
    main()
