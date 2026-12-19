"""Verify the finite band cover and reproduce the two strip searches."""
import argparse
import csv
import itertools
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
FIELDS = "rows,phase,bottom_steps,boards,returns,row_exits,max_offset,max_duration,departures"
SINGLE = {(7, 1, "1111111"), (8, 1, "2222")}


def check_cover(records):
    keys = set()
    for row in records:
        if len(row) != 9:
            raise ValueError("wrong receipt width")
        h, phase = map(int, row[:2])
        word = row[2]
        key = (h, phase, word)
        if not 1 <= len(word) <= 13 or key in keys:
            raise ValueError(f"invalid or duplicate pattern {key}")
        keys.add(key)
        n, west, wall, depth, duration, cost = map(int, row[3:])
        if min(n, west, wall, depth, duration, cost) < 0 or n < 1 or depth > len(word):
            raise ValueError(f"invalid counters for {key}")
        if west + wall != n * len(range(phase, h, 2)) or west < n-1:
            raise ValueError(f"incomplete queue for {key}")
    used = set(SINGLE)
    for start, phase, steps in (("0",0,"01"), ("0",1,"01"), ("2",0,"12"), ("12",0,"12")):
        for suffix in itertools.product(steps, repeat=13-len(start)):
            word = start + "".join(suffix)
            hits = {(8, phase, word[:i]) for i in range(len(start), 14)} & keys
            if len(hits) != 1:
                raise ValueError(f"coverage error for {word}, phase {phase}")
            used.update(hits)
    if used != keys or len(keys) != 375:
        raise ValueError("missing controls or unneeded profiles")
    print(f"Covered all four families with {len(keys)-2} prefixes and checked two single profiles.")


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--full", action="store_true", help="reproduce all rows with both programs")
    args = ap.parse_args()
    with (ROOT/"bands.csv").open() as f:
        if f.readline().rstrip() != FIELDS:
            raise ValueError("unexpected header")
        rows = list(csv.reader(f))
    check_cover(rows)
    sample = rows if args.full else rows[::43] + rows[-2:]
    cases = "".join(" ".join(row[:3])+"\n" for row in sample)
    with tempfile.TemporaryDirectory() as tmp:
        for name in ("packed", "bytes"):
            exe = Path(tmp)/name
            subprocess.run(["c++", "-std=c++17", "-O3", ROOT/(name+".cpp"), "-o", exe], check=True)
            result = subprocess.check_output([exe], text=True, input=cases)
            if list(csv.reader(result.splitlines())) != sample:
                raise ValueError(f"receipt mismatch in {name}")
            print(f"{name} agreed on {len(sample)} profiles.")


if __name__ == "__main__":
    main()
