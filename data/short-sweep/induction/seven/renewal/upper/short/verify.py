"""Verify the LRL short-lifetime bounds. Full mode reruns the exhaustive searches."""
import argparse
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
import csv
from pathlib import Path
import os
import runpy
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent


def require(condition, message):
    if not condition:
        raise ValueError(message)


def example():
    # Reconstruct final entrances from an actual finite prefix only.
    path = runpy.run_path(str(HERE.parent / "limits/witness/replay.py"))["run"]()
    visits = [(step-1, x, y, colour) for step, x, y, _, colour in path[1:-1]]
    cuts = [1 + max(t for t, x, _, _ in visits if x == j) for j in range(5)]
    require(cuts == [66, 80, 82, 100, 202], "changed crossings")
    made = {(x, y) for t, x, y, _ in visits[:cuts[0]]}
    used = Counter()
    for t, x, y, c in visits[cuts[0]:]:
        if (x, y) in made:
            made.remove((x, y))
            if c:
                used[sum(b <= t for b in cuts)] += 1
    require(used == {1: 2, 3: 2, 4: 4}, "changed finite example")


def thresholds():
    with (HERE / "counts.csv").open() as stream:
        records = [tuple(map(int, row.values())) for row in csv.DictReader(stream)]
    expected = {(c, 1): int(3 <= c <= 10) for c in range(1, 12)}
    expected.update({(c, 2): c-2 if c <= 8 else 5 for c in range(3, 12)})
    require(len(records) == len(expected), "wrong number of receipts")
    for c, b, s, h, a, first, trials, later, t, u in records:
        require((c, b, s, a) == (c, c, 16, expected.pop((c, h))), "wrong parameters")
        require(first > 0 and 0 <= trials <= later and max(t, u) < 2400,
                "invalid receipt")
    with (HERE / "blocks/counts.csv").open() as stream:
        block = {(int(row["gaps"]), int(row["stock_cap"])): 1 + int(row["contact_cap"])
                 for row in csv.DictReader(stream)}
    require(block == {(2, 56): 9, (2, 16): 12, (3, 56): 12, (4, 56): 13},
            "block floors changed")
    # At constant stock 16, the gap supplies c writes. At most 16-E2
    # of those survive untouched across both following gaps.
    floor = {(c, h): a+1 for c, _, _, h, a, *_ in records}
    for c in range(1, 17):
        both = max(c if c <= 2 else floor.get((c, 2), 0), c + block[2, 16] - 16)
        for nxt in range(1, 17):
            least = max(floor.get((c, 1), 0), c + nxt - 16)
            if least + block[2, 16] <= c + nxt:
                require(2*both + int(nxt >= 11) >= c+2 + int(c >= 11),
                        "two-entrance deficit")
            require(least + floor.get((nxt, 1), 0) >= 1, "next-gap deficit")
    return records


def checks(jobs, full):
    records = thresholds()
    example()
    with tempfile.TemporaryDirectory() as root:
        programs = []
        for name in ("phase", "profile"):
            binary = Path(root) / name
            subprocess.run([os.environ.get("CXX", "c++"), "-std=c++17", "-O3",
                            HERE / (name+".cpp"), "-o", binary], check=True)
            programs.append(binary)

        def test(item):
            binary, row = item
            raw = subprocess.check_output([binary, *map(str, row[:5])], text=True)
            require(tuple(map(int, raw.strip().split(","))) == row, f"{binary}: {row}")

        # Include both deadlines and a nonempty continuation in quick mode.
        tasks = [(p, r) for r in records if full or (r[0], r[3]) in ((1, 1), (3, 2))
                 for p in programs]
        with ThreadPoolExecutor(max_workers=jobs) as pool:
            list(pool.map(test, tasks))
        print(f"Checked {len(records)} deadline receipts and ran {len(tasks)} searches")
    for name in ("blocks", "charges", "geometry", "beyond"):
        command = [sys.executable, "-B", HERE / name / "verify.py"]
        if full:
            command.append("--full")
        if name != "charges":
            command.extend(["--jobs", str(min(jobs,16))])
        subprocess.run(command, check=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true")
    parser.add_argument("--jobs", type=int, choices=range(1, 33), default=1)
    args = parser.parse_args()
    checks(args.jobs, args.full)
