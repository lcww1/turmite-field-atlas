"""Restage 120B straddling gap and new horizons for the terminal test.

Reading the new positive rows as they are committed allows both replays to
overlap. A finished replay with its terminal receipt works identically.
"""
import csv,sys,time,subprocess
from pathlib import Path

if not __debug__: raise RuntimeError("Enable assertions")
log=Path(sys.argv[1])
def data():
    yield next(z for z in csv.DictReader(open("output/recovered.csv")) if int(z["area"])==6376630)
    with open("output/new.csv") as f:
        head=f.readline().strip().split(",")
        while True:
            p=f.tell()
            line=f.readline()
            if line.endswith("\n"):
                yield dict(zip(head,line.strip().split(","),strict=True))
            else:
                f.seek(p)
                if "finished 129999622124 180000000000" in log.read_text():
                    check=f.readline()
                    if not check:break
                    f.seek(p)
                time.sleep(3)

with open("work/future.csv","w") as dest:
    with subprocess.Popen(["work/boundary"],stdin=subprocess.PIPE,stdout=dest,text=True) as proc:
        for z in data():
            print(*(z[k] for k in ("area","opening","closing","V","H","sites32")),file=proc.stdin,flush=True)
        proc.stdin.close()
        assert proc.wait()==0
