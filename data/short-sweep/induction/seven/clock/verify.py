"""Check the two opposite parity rays against the same clock totals."""
import csv
import os
from pathlib import Path
from subprocess import check_output
from tempfile import TemporaryDirectory
import argparse

HERE = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--full", action="store_true")
args = parser.parse_args()
with (HERE/"totals.csv").open() as stream:
    next(stream)
    rows = [list(map(int, r)) for r in csv.reader(stream)]
if [(r[0],r[1],r[-1]) for r in rows] != [(7,5,635),(7,7,778),(7,8,779),(7,9,831)]:
    raise ValueError("clock totals")
for _,_,queries,extra,conflicts,alarms,_ in rows:
    if extra+1 != conflicts+alarms or min(queries,extra,conflicts,alarms)<1:
        raise ValueError("tree not closed")
with TemporaryDirectory() as tmp:
    for name in ("ray", "opencheck"):
        binary = Path(tmp)/name
        check_output([os.getenv("CXX","c++"),"-std=c++17","-O3",HERE/(name+".cpp"),"-o",binary])
        for row in rows if args.full else rows[:1]:
            answer = check_output([binary,str(row[0]),str(row[1])],text=True)
            if list(map(int,answer.split(','))) != row:
                raise ValueError(f"mismatch for {name} at allowance {row[1]}")
        print(name,"agrees through allowance", rows[-1][1] if args.full else rows[0][1])
