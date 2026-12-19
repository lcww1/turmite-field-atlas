"""Check both implementations on a partition or the entire 15-site tree."""
import argparse
import csv
import os
from pathlib import Path
from subprocess import check_output
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent


def decode(lines, quota, first, end):
    data = {}
    for line in csv.reader(lines):
        r, q, job, *fields = map(int, line)
        if ((r,q) != (7,quota) or job in data or not first <= job < end or
                len(fields) != 7 or min(fields) < 0 or fields[6] >= 4096):
            raise ValueError(f"bad job {job}")
        data[job] = fields
    if len(data) != end-first:
        raise ValueError("missing jobs")
    return data


def totals(data):
    return [(sum if i < 5 else max)(a) for i, a in enumerate(zip(*data.values()))]


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--jobs", type=int, default=1)
    group = cli.add_mutually_exclusive_group()
    group.add_argument("--full", action="store_true")
    group.add_argument("--range", type=int, nargs=2)
    args = cli.parse_args()
    lo, hi = (0,512) if args.full else (args.range or (0,0))
    if not (1 <= args.jobs <= 32 and (0 <= lo < hi <= 512 or (not args.range and hi == 0))):
        cli.error("use 1 to 32 workers, with a nonempty range inside [0,512)")
    with (HERE/"jobs.csv").open() as stream:
        next(stream)
        data = decode(stream, 15, 0, 512)
    summary = totals(data)
    if summary != [809627721128,71873799316,6511270441,1908966127,63453562749,19,936]:
        raise ValueError("summary mismatch")
    if summary[1]+1 != sum(summary[2:5]):
        raise ValueError("open branches")
    print("Cap seven, allowance 15", *summary)
    with TemporaryDirectory() as tmp:
        for name in ("qcolumns", "qepochs"):
            binary = Path(tmp)/name
            check_output([os.getenv("CXX","c++"), "-std=c++17", "-O3", "-pthread",
                          HERE.parents[2]/"quota14"/(name+".cpp"), "-o", binary])

            def run(depth, a, b, quota):
                cmd = [binary,*map(str, (7,args.jobs,depth,a,b,quota))]
                return decode(check_output(cmd,text=True).splitlines(), quota, a,b)

            unsplit = totals(run(0,0,1,7))
            if unsplit != totals(run(5,0,32,7)) or unsplit != [4119974,361676,39012,2026,320639,14,571]:
                raise ValueError(name+" split control failed")
            if hi == 0:
                print(name, "matched split and unsplit controls")
                continue
            rows = run(9,lo,hi,15)
            if any(row != data[k] for k,row in rows.items()):
                raise ValueError(name+" disagrees with receipt")
            print(name, "recomputed", len(rows), "jobs and split controls")


if __name__ == "__main__":
    main()
