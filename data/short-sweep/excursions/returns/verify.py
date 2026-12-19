"""Verify attaining examples, negative controls and the two independent sweep receipts."""
import argparse
import csv
from pathlib import Path
import os
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
COUNTS = {"LRL": ([2,0,0,0],5), "LRR": ([0,0,2,-2,0],6),
          "LRLL": ([0,0,0],5), "LRRR": ([2,2,0,0,0,0,0],9)}


LIMITS = {w:14 for w in COUNTS}
LIMITS.update(LRL=16, LLLRR=26, LLRRL=21, LLRRR=18, LRRLL=14, LRRRL=14)


def move(w, tape, p, d):
    c=tape.get(p,0)
    tape[p]=(c+1)%len(w)
    d*=1j if w[c]=="L" else -1j
    return p+d,d


def departures(w, heights):
    tape={}
    crosses=0
    for y in heights:
        assert y%2==0
        p,d=1j*y,1
        depth=side=t=0
        while p.real>=0:
            crosses+=p.real==1 and d==1
            depth=max(depth,p.real)
            side=max(side,abs(p.imag-y))
            p,d=move(w,tape,p,d)
            t+=1
            assert t<=1000000
    return (t,depth,side),crosses,tape


def control(w, heights, period, drift):
    _,_,tape=departures(w,heights[:-1])
    p,d=heights[-1]*1j,1
    for start in range(100):
        q,e=p,d
        future=tape.copy()
        sites=set()
        for _ in range(period):
            sites.add(q)
            q,e=move(w,future,q,e)
        if q==p+drift and d==e and all(z.real>=0 for z in sites):
            # Test all required forward rays, including the first zero beyond both supports.
            limit=2+max(abs(z.real) for z in set(tape)|set(future)|sites)
            if all(tape.get(z+j*drift,0)==future.get(z+(j+1)*drift,0)
                   for z in sites for j in range(int(limit)+1)):
                print(w, "control: nonreturn from entry",len(heights),"after",start,"moves, period",period,"drift",drift)
                return
        p,d=move(w,tape,p,d)
        assert p.real>=0
    raise AssertionError("missing control")


def main():
    if not __debug__:
        raise RuntimeError("enable assertions")
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full",action="store_true",help="recompute both enumerations, one process at a time")
    opt=parser.parse_args()
    for w,n in LIMITS.items():
        lines=(ROOT/f"data/{w}.csv").read_text().splitlines()
        assert len(lines)==n
        assert [",".join(s.split(",")[:9]) for s in lines]==(ROOT/f"checks/{w}.chk").read_text().splitlines()
        observed=[]
        for k,row in enumerate(csv.reader(lines),1):
            assert row[:2]==[w,str(k)] and len(row)==12
            for j in range(3):
                seq=list(map(int,row[9+j].split()))
                assert len(seq)==k and seq[-1]==0
                val,_,_=departures(w,seq)
                assert val[j]==int(row[6+j]),(w,k,j)
            observed.append(list(map(int,row[6:9])))
        if w in COUNTS:
            heights,expected=COUNTS[w]
            assert departures(w,heights)[1]==expected>len(heights)
        print(w,n,"entries, maxima",*(max(col) for col in zip(*observed)))
    control("LLR",[0,-2,0,0,0],18,1+1j)
    control("LLLR",[0,-2,0,0,0,0],52,2+2j)
    if opt.full:
        with tempfile.TemporaryDirectory() as td:
            for name in ("frontier","restart"):
                exe=Path(td)/name
                subprocess.run([os.getenv("CXX","c++"),"-std=c++17","-O3",ROOT/(name+".cpp"),"-o",exe],check=True)
                for w,n in LIMITS.items():
                    args=[exe,w,str(n)]
                    target=ROOT/f"checks/{w}.chk"
                    if name=="frontier":
                        args.append("10000000")
                        target=ROOT/f"data/{w}.csv"
                    assert subprocess.check_output(args)==target.read_bytes(),(name,w)
                    print(name,w,"matched",flush=True)


if __name__=="__main__":
    main()
