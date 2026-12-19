"""Recompute independent line-clock checks in a temporary directory."""
import argparse
import csv
import os
from pathlib import Path
import subprocess
import tempfile


def main():
    root=Path(__file__).resolve().parent
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full",action="store_true",help="include the large r=5 search")
    args=parser.parse_args()
    with (root/"lines.csv").open() as f:
        rows=[list(map(int,row)) for row in csv.reader(f)]
    if len(rows)!=5:
        raise ValueError("incomplete receipt")
    with tempfile.TemporaryDirectory() as folder:
        exe=Path(folder)/"lines"
        subprocess.run([os.environ.get("CXX","c++"),"-std=c++17","-O3","-Wall","-Wextra",
                        "-pthread",root/"lines.cpp","-o",exe],check=True)
        for i,row in enumerate(rows,1):
            r,side,forks,returns,stops,depth,last=row
            if (r,side)!=(i,0) or forks+1!=returns+stops:
                raise ValueError(row)
            if r==5 and not args.full:
                continue
            result=subprocess.check_output([exe,str(r),"5","12"],text=True)
            if list(map(int,result.strip().split(",")))!=row:
                raise ValueError((row,result))
            print("matched",result.strip(),flush=True)


if __name__=="__main__":
    main()
