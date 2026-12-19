"""Rebuild the symbolic tree and compare the two independent receipts."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import csv
import os
from pathlib import Path
import subprocess
import sys
import tempfile

here = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--full", action="store_true", help="also repeat all 4,096 depth-five jobs in both searches")
parser.add_argument("--jobs", type=int, default=4, help="number of simultaneous path-search jobs")
args = parser.parse_args()
if not __debug__ or args.jobs < 1:
    raise ValueError("Enable assertions and use a positive number of jobs")


def load(path):
    with path.open(newline="") as f:
        return [tuple(map(int, row)) for row in csv.reader(f)]


def total(rows):
    counts = [sum(x[i] for x in rows) for i in (3,4,5)]
    peaks = [max(x[i] for x in rows) for i in (6,7)]
    assert counts[0]+1 == counts[1]+counts[2]
    return (rows[0][0],0,*counts,*peaks)


other = here.parent / "lines"
reference = load(other / "lines.csv")
shards = load(here / "r5.csv")
assert [x[:3] for x in shards] == [(5,12,i) for i in range(4096)]
assert all(len(x)==8 and min(x[3:])>=0 for x in shards)
assert total(shards)==reference[-1]==(5,0,8104645420,3238495146,4866150275,13,536)
with tempfile.TemporaryDirectory() as tmp:
    exe = Path(tmp) / "reach"
    subprocess.run([os.environ.get("CXX","c++"),"-std=c++17","-O3",here/"reach.cpp","-o",exe],check=True)
    def visit(o):
        out = subprocess.check_output([exe,*map(str,o)],text=True)
        return tuple(map(int,out.strip().split(",")))
    for r in range(1,5):
        alone = visit((r,0,0))
        assert total([alone]) == reference[r-1]
        print("matched path search",r,flush=True)
    assert total([visit((3,5,i)) for i in range(32)])==reference[2]
    if args.full:
        with ThreadPoolExecutor(args.jobs) as pool:
            assert list(pool.map(visit,[row[:3] for row in shards]))==shards
        print("reproduced every r=5 subtree",flush=True)
subprocess.run([sys.executable,"-B",other/"check_lines.py",*(["--full"] if args.full else [])],check=True)
print("Receipts agree through r=5")
