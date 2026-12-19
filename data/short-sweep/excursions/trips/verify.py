"""Check the geometry records. Deep streams are optional and outside the repository."""
import argparse
import csv
from hashlib import sha256
import os
from pathlib import Path
import subprocess
import tempfile

here = Path(__file__).resolve().parent
base = here.parents[1] / "short-powers"
if not __debug__:
    raise RuntimeError("Assertions required")
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--bits", type=int, choices=range(14,35), help="replay blank cases through 2^bits (plus 128 at 34)")
parser.add_argument("--streams", type=Path, help="also replay four hashed continuation streams, requires --bits")
args = parser.parse_args()
if args.streams and not args.bits:
    parser.error("--streams needs --bits")


def read(p):
    with p.open() as f:
        return list(csv.DictReader(f))


summary = {(r["rule"], r["run"]):r for r in read(base / "summary.csv")}
seeds = {r["rule"]:r for r in read(base / "checkpoints.csv")}
expected = {name: digest for digest, name in
            (line.split() for line in (base / "streams.sha256").read_text().splitlines())}
cases = {}
for row in read(here / "trips.csv"):
    key = (row["rule"],row["start"])
    cases.setdefault(key, []).append(row)
assert set(cases) == {(w,"blank" if run=="blank" else "checkpoint") for w,run in summary
                      if run!="tail" and w not in {"LLR","LLLR"}}
for (w,kind), rows in cases.items():
    prior=summary[w,"blank" if kind=="blank" else "deep"]
    t0=last=int(prior["start"])
    assert len(rows)==21
    for i,row in enumerate(rows,14):
        lo,hi,r,a,h,b,age,x,y,p,q,c,xx,yy,d=map(int,list(row.values())[2:])
        assert lo==last and hi==t0+2**i+(128 if i==34 else 0)
        assert lo<=a<h<b<hi and b-a==age and age%4==0 and age>=4*r
        assert 0<c<len(w) and 0<=d<4 and max(abs(x-p),abs(y-q))==r>0
        last=hi
    assert (last,xx,yy,d)==tuple(int(prior[k]) for k in ("stop","x","y","heading"))
print("Checked geometry, intervals and prior endpoints for",sum(map(len,cases.values())),"records")
if args.bits:
    with tempfile.TemporaryDirectory() as tmp:
        find,check=(Path(tmp)/k for k in ("radius","replay"))
        for exe in (find,check):
            subprocess.run([os.getenv("CXX","c++"),"-std=c++17","-O3",here/(exe.name+".cpp"),"-o",exe],check=True)
        for (w,kind),rows in cases.items():
            extra=[]
            if kind=="checkpoint":
                if not args.streams:
                    continue
                f=args.streams/(w+".bin")
                digest=sha256()
                with f.open("rb") as src:
                    for chunk in iter(lambda:src.read(1<<20),b""):
                        digest.update(chunk)
                assert digest.hexdigest()==expected[f.name]
                extra=[f]+[seeds[w][k] for k in ("clock","x","y","heading")]
            text="".join(",".join(r.values())+"\n" for r in rows[:args.bits-13])
            assert subprocess.check_output([find,w,str(args.bits),*extra],text=True)==text
            subprocess.run([check,w,*extra],input=text,text=True,check=True)
