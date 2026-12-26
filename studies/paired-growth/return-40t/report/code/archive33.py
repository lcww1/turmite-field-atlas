"""Read ten-billion boundaries in archived report directories in order.
Only blocks whose departure ledgers permit a change need direct replay.
Mode 3 of cycle_scan.cpp also checks home-to-home ranks within these blocks.
"""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
from collections import Counter
import csv,subprocess,sys
from observe import read,need
from blocks import HEADER

dest=Path("work/past33")
def rank(r):
    return int(r["homes"])-int((int(r["x"]),int(r["y"]),int(r["h"]))!=(0,0,0))

def scan(archives,tag):
    dest.mkdir(parents=True,exist_ok=True)
    tasks=[]
    total=0
    intervals=[]
    for d in archives:
        raw=d/"raw/walk.bin"
        rows=[r for r in read(d/"raw/walk.csv") if r["kind"] in ("C","I")]
        need(len(rows)==101)
        args=[" ".join(r[k] for k in ("off","t","x","y","h"))+"\n" for r in rows]
        def cmd(mode,base,q):
            return subprocess.check_output(["nice","-n","18","work/cycle_scan",raw,str(mode),base],input=q.encode()).decode()
        lengths=cmd(0,"-","".join(args)).splitlines()
        need(len(lengths)==len(rows)-1)
        for i,val in enumerate(lengths):
            v=list(map(int,val.split(",")))
            true=rank(rows[i+1])-rank(rows[i])
            need(true>0 and (not intervals or intervals[-1][1]==v[0]))
            intervals.append(v+[total,true])
            if v[-1]:
                tasks.append((raw,val,args[i]+args[i+1],v[0],total,true,d))
            total+=true
    print("Boundaries",len(intervals),"trips",total,"active",len(tasks),
        Counter(r[-3] for r in intervals),flush=True)
    if "--count" in sys.argv:return
    def run(item):
        raw,val,arg,start,prior,true,source=item
        base=dest/str(start)
        done=base.with_suffix(".ok")
        if not done.exists():
            out=subprocess.check_output(["nice","-n","18","work/cycle_scan",raw,"3",base],input=arg.encode())
            need(out.decode().strip()==val)
            done.write_text(val)
        need(done.read_text()==val)
        got=int(base.with_suffix(".ranks").read_text())
        need(got==true,"rank",start,true,got)
        raw=base.with_suffix(".bin").read_bytes()
        with base.with_suffix(".csv").open() as f:
            entries=[list(map(int,r)) for r in csv.reader(f)]
        need(len(raw)==20064*len(entries))
        print(start,"ranks checked",true,"potential trips",len(entries),flush=True)
        return [(t,u,k,prior+r,raw[j*20064:(j+1)*20064])for j,(t,u,k,r) in enumerate(entries)]
    with ThreadPoolExecutor(max_workers=3) as pool:
        items=sum(pool.map(run,tasks),[])
    out=Path("report/reference" if tag=="prior" else "report/data")
    # Every previously archived centre and marker witness must be present.
    found={(t,u): (k,b) for t,u,k,_,b in items}
    for archive in archives:
        buf=(archive/"witness/moments.bin").read_bytes()
        with (archive/"witness/moments.csv").open() as f:
            for i,(t,u,mask) in enumerate(csv.reader(f)):
                k,b=found[int(t),int(u)]
                need(int(mask)&k==int(mask) and b==buf[i*20064:(i+1)*20064])
    with (out/(tag+"-33.csv")).open("w")as f:
        w=csv.writer(f,lineterminator="\n")
        w.writerow(["home","end","mask","rank"])
        w.writerows(row[:4] for row in items)
    (out/(tag+"-33.bin")).write_bytes(b"".join(q[-1]for q in items))
    with (out/(tag+"-blocks33.csv")).open("w") as f:
        f.write(HEADER+",start_rank,trip_count\n")
        csv.writer(f,lineterminator="\n").writerows(intervals)
    print("Matched all earlier boards and ranked",len(items),"trips.")
if __name__=="__main__":
    if "--current" in sys.argv:
        scan([Path("report")],"current")
    else:
        scan([Path(a) for a in sys.argv[1:] if not a.startswith("--")],"prior")
