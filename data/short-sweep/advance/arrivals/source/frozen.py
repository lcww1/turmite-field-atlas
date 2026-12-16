"""Retrospective check of conditional discovery reconstruction.
The actual next arrival time and pose are inputs to every reconstruction.
Scoring covers all new arrivals at offsets 0..1024, including false additions."""
from collections import Counter
from pathlib import Path
import csv
import front18
if not __debug__:raise RuntimeError("Enable assertions")
past=Path("input/past")
assert (past/"1000000000000.snap").read_bytes()==Path("input/1000000000000.snap").read_bytes()
rows=[tuple(map(int,r))for r in list(csv.reader((past/"arrivals.csv").open()))[1:]]
rows.extend(tuple(map(int,r)) for r in csv.reader(open("output/early.events")))
assert [r[0]for r in rows]==list(range(1,len(rows)+1))
assert all(a[1]<b[1] for a,b in zip(rows,rows[1:]))
def generate(g,x,y,h):
    g=g.copy()
    for k in range(1025):
        if (x,y) not in g:yield (k,x,y,h)
        c=g.get((x,y),0)
        h=front18.old_colour(18,c,h)
        g[x,y]=1+c%18
        x+=(h==1)-(h==3)
        y+=(h==0)-(h==2)
def score(a,b):
    # Length of exact initial list and earliest absolute differing step.
    j=0
    while j<min(len(a),len(b)) and a[j]==b[j]:j+=1
    left=[r[0]for r in a[j:j+1]+b[j:j+1]]
    return j,min(left,default=1025)
out=[]
groups=Counter()
for t in range(10**10,10**12+1,10**10):
    pt,g=front18.load(past/f"{t}.snap")
    assert pt[1]==t
    n,beg,x,y,h=next(r for r in rows if r[1]>t)
    assert n==len(g)+1 and (x,y)not in g
    actual=[(v-beg,a,b,d) for i,v,a,b,d in rows[n-1:] if v<=beg+1024]
    simulated=list(generate(g,x,y,h))
    j,until=score(actual,simulated)
    assert j>=1
    groups[n]+=1
    out.append([t,n,beg,beg-t,x,y,h,len(actual),len(simulated),j,until,int(simulated==actual)])
with open("output/conditional.csv","w",newline="")as f:
    w=csv.writer(f,lineterminator="\n")
    w.writerow("checkpoint entry_index entry_clock wait x y h actual frozen prefix_count equal_steps exact".split())
    w.writerows(out)
print(len(out),"snapshots",len(groups),"different entry events")
for n in groups:
    a=[z for z in out if z[1]==n]
    print(n,"records",len(a),"exact",sum(r[-1] for r in a),"actual",a[0][7],"prefix",min(r[-3]for r in a),max(r[-3]for r in a),"closest record",a[-1][-5:])

