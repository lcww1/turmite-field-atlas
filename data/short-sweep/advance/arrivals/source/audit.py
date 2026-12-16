"""Compare both slow continuations, their discovery predictions and full fields."""
from pathlib import Path
from collections import Counter
import csv,hashlib,sys
import front18, deadline
if not __debug__:raise RuntimeError("Enable assertions")
def table(p):
    return list(csv.DictReader(open(p)))
def read18(path):
    with open(path)as f:
        t,n,x,y,d=map(int,next(f).split())
        z=[tuple(map(int,r.split()))for r in f]
    g={(i,j):v for i,j,v in z}
    assert len(g)==len(z) and len(g)+int((x,y) not in g)==n
    assert all(0<c<=18 for c in g.values()) and sum(g.values())%18==t%18
    assert abs(x)<1024 and abs(y)<1024 and t%2==(x+y)%2==d%2
    return (None,t,x,y,d),g
def receipt(p,q):
    left=Path(p).read_bytes()
    if "--raw"in sys.argv:assert left==Path(q).read_bytes()
    print(p,len(left),hashlib.sha256(left).hexdigest())
for k in ("end","events"):
    receipt("output/early."+k,"work/two."+k)
    receipt("output/next."+k,"work/again."+k)
pins=table("input/pinned.csv")
more=table("output/further.csv")
def index(rs,n,t,rad):
    rows=[z for z in rs if int(z['length'])==n and int(z['clock'])==t and int(z['radius'])==rad]
    a={(int(z['x']),int(z['y'])):int(z['viable_pose_count'])for z in rows}
    assert len(rows)==len(a)
    return a
starts={18:10**12,23:7*10**12}
for n in starts:
    t=starts[n];sol=index(pins,n,t,2)
    assert sol==index(more,n,t,2)
    for rad in (4,6,9):
        nxt=index(more,n,t,rad)
        assert sol.keys()==nxt.keys()and all(nxt[z]<=sol[z]and bool(nxt[z])==bool(sol[z])for z in sol)
        sol=nxt
    eps=table(f"output/episodes{n}.csv")
    dropped={(int(r["x"]),int(r["y"]))for r in eps if r["status"]=="excluded"}
    assert not any(sol[p] for p in dropped)
    print("Candidate counts",n,len(sol),sum(bool(z)for z in sol.values()),"episode exclusions",len(dropped),"additional",0)
last,board=front18.load("input/1000000000000.snap")
for name in ("early","next"):
    t0=last[1]
    a=[tuple(map(int,row))for row in csv.reader(open("output/"+name+".events"))]
    last,g=read18("output/"+name+".end")
    seen=set(board)
    for count,t,x,y,d in a:
        assert (x,y) not in seen and count==len(seen)+1 and t0<t<=last[1]and (x+y)%2==t%2==d%2
        seen.add((x,y));t0=t
    assert seen==set(g)|{last[2:4]}
    if name=="early":
        assert a[0]==(13370,1101171052667,-44,-11,3)
        assert index(pins,18,starts[18],2)[-44,-11]==2
        assert [(int(r["clock"]),int(r["x"]),int(r["y"]),int(r["h"]))for r in table("output/trace.csv") if int(r["new"])]==[z[1:]for z in a if z[1]<=a[0][1]+10**6]
    print("18",last,len(a),len(g))
    board=g
prev=list(deadline.states(Path("input/23-late.state")))[-1]
for n,key in zip(("late","extra","final"),("check","more","last"),strict=True):
    p=Path("output/"+n)
    first,end=list(deadline.states(p.with_suffix(".state")))
    assert first==prev
    fresh=table(p.with_suffix(".csv"))
    seen=set(first[1])|{first[0][2:4]}
    for r in fresh:
        x,y=int(r["x"]),int(r["y"])
        assert (x,y)not in seen
        seen.add((x,y))
        assert len(seen)==int(r["area"])
    assert seen==set(end[1])|{end[0][2:4]}
    if "--raw"in sys.argv:
        assert end==next(deadline.states(Path("work/"+key+".end")))
        assert p.with_suffix(".csv").read_bytes().split(b"\n",1)[1]==Path("work/"+key+".events").read_bytes()
    print("23",end[0],len(fresh),len(end[1]))
    prev=end
assert prev[0][1]==8*10**12
print("Verification passed", "with alternate exports" if "--raw"in sys.argv else "on packaged evidence")

