"""Rank the next untouched sites. Use Manhattan distance from the most
recent discovery. Count ties explicitly. No extra observations after the cut."""
from pathlib import Path
import csv,sys
from pins import solve,tags,d
if not __debug__:raise RuntimeError("Need assertions")
def output(name,rows):
    with open("output/"+name+".csv","w",newline="")as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator="\n")
        w.writeheader()
        w.writerows(rows)
def distances(active,p):
    return {v:abs(v[0]-p[0])+abs(v[1]-p[1])for v in active}
def rank(n,t,pt,g,p):
    assert pt[1]==t and pt[2:4]in g
    table=solve(n,pt,g,2)
    broad=solve(n,pt,g,9)
    assert table.keys()==broad.keys()and all(table[k]>=broad[k]for k in table)
    m=distances([k for k in broad if broad[k]],p)
    side=tags(pt,g)
    pred=[]
    for k in sorted(broad,key=lambda z:(m.get(z,10**9),z)):
        u=m.get(k)
        lo=1+sum(v<u for v in m.values())if u!=None else None
        hi=sum(v<=u for v in m.values())if u!=None else None
        pred.append(dict(length=n,clock=t,last_x=p[0],last_y=p[1],x=k[0],y=k[1],side=side(k),poses2=table[k],poses9=broad[k],distance=u,first_rank=lo,last_rank=hi))
    print(n,t,"border",len(broad),"retained",len(m),"first group",[(r['x'],r['y'])for r in pred if r["first_rank"]==1])
    return pred
hist=[]
with open("input/past/arrivals.csv") as f:
    walk=[tuple(map(int,r))for r in list(csv.reader(f))[1:]]
walk.extend(tuple(map(int,r))for r in csv.reader(open("output/early.events")))
walk.extend(tuple(map(int,r))for r in csv.reader(open("output/next.events")))
prior=list(csv.DictReader(open("input/pinned.csv")))
last=0
for tick in range(10**10,10**12+1,10**10):
    n,t,x,y,h=next(z for z in walk if z[1]>tick)
    if last==n:continue
    last=n
    a,clock,u,v,_=walk[n-2]
    assert a+1==n
    offered={(int(z['x']),int(z['y'])) for z in prior if int(z['clock'])==tick and int(z["length"])==18 and int(z["viable_pose_count"])>0}
    dist=distances(offered,(u,v))
    r=dist[x,y]
    hist.append(dict(checkpoint=tick,arrival=n,clock=t,old_x=u,old_y=v,x=x,y=y,distance=r,first_rank=1+sum(z<r for z in dist.values()),last_rank=sum(z<=r for z in dist.values()),retained=len(dist)))
assert len(hist)==9
output("ranks",hist)
with open("output/next.end")as f:
    t,n,x,y,direction=map(int,next(f).split())
    g={(x,y):v for x,y,v in (map(int,line.split())for line in f)}
    assert len(g)==n==len(walk)and t==1250000000000
new=rank(18,t,(None,t,x,y,direction),g,walk[-1][2:4])
pt,g=list(d.states(Path("output/final.state")))[-1]
visits=list(csv.DictReader(open("input/23-late.csv")))
for name in ("late","extra","final"):visits.extend(csv.DictReader(open("output/"+name+".csv")))
assert len(g)==int(visits[-1]["area"])
new.extend(rank(23,8*10**12,pt,g,tuple(int(visits[-1][k])for k in ("x","y"))))
output("ranked",new)

