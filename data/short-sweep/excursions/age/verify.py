"""Check receipts, age-labelled control rays and optionally both exhaustive computations."""
import argparse
import csv
import os
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent
CASES={"LRL":44, "LRR":40, "LRLL":40, "LRRR":36,
       "LLLRR":32, "LLRRL":32, "LLRRR":32, "LRRLL":32, "LRRRL":32,
       "LLR":12, "LLLR":28}
NAMES=("clocks","ledger")


def control(w, period, drift, expected):
    """Blank origin heading east. Prove repeated age profile, including the maximum."""
    p,d=0j,1
    tape={}
    start=1000
    sites=set()
    ages=[]
    for t in range(start+period):
        if t==start:
            first=tape.copy()
            a,b=p,d
        c,s=tape.get(p,(0,t))
        if t>=start:
            sites.add(p)
            if c:
                ages.append(t-s)
        tape[p]=((c+1)%len(w),t)
        d*=1j if w[c]=="L" else -1j
        p+=d
    assert (p,d)==(a+drift,b)
    assert max(ages)==expected
    # Read age is irrelevant when c=0. The absolute x speed is at least one per block.
    def label(board,z,t):
        c,s=board.get(z,(0,t))
        return (c,t-s) if c else (0,0)
    r=int(max(abs(z.real) for z in tape))
    assert abs(drift.real)>=1
    for z in sites:
        for k in range(2*r+2):
            assert label(first,z+k*drift,start)==label(tape,z+(k+1)*drift,start+period)
    print(w,"maximum eventual age",expected,"period",period,"drift",drift)


def main():
    if not __debug__:
        raise RuntimeError("enable assertions")
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full",action="store_true",help="run both exhaustive programs on every case")
    parser.add_argument("--controls",action="store_true",help="recompute only the two control cases")
    args=parser.parse_args()
    receipts=[(ROOT/(name+".csv")).read_text().splitlines() for name in NAMES]
    assert receipts[0]==receipts[1]
    raw=receipts[0]
    assert len(raw)==len(CASES)
    for row,(w,D) in zip(csv.reader(raw),CASES.items()):
        assert len(row)==7 and row[:2]==[w,str(D)]
        states,exits,alarms,peak,last=map(int,row[2:])
        assert states<=exits+1 and min(states,exits,alarms,peak,last)>0
        print(w,"age limsup at least",D+4,"slice width",peak+1)
    control("LLR",18,-1+1j,16)
    control("LLLR",52,-2+2j,32)
    if args.full or args.controls:
        with tempfile.TemporaryDirectory() as temp:
            for name in NAMES:
                program=Path(temp)/name
                subprocess.run([os.environ.get("CXX","c++"),"-std=c++17","-O3",
                                ROOT/(name+".cpp"),"-o",program],check=True)
                for (w,h),line in zip(CASES.items(),raw):
                    control_case=w in {"LLR","LLLR"}
                    if not args.full and not control_case:
                        continue
                    assert subprocess.check_output([program,w,str(h)],text=True)==line+"\n"
                    if control_case:
                        failed=subprocess.run([program,w,str(h+4)],capture_output=True,text=True)
                        assert failed.returncode==3 and failed.stderr=="excursion guard reached\n"
                    print(name,w,"matched",flush=True)


if __name__=="__main__":
    main()
