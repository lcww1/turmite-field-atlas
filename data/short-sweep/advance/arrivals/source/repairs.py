"""Minimum corrections on the 18-letter burst.
A correction replaces one old reading phase at entry with its true value.
Any successful extension must change a read on the erroneous replay before
its first discrepancy. Branch only on those differing sites."""
import csv
from pathlib import Path
from collections import Counter
from functools import lru_cache
from front18 import WORD
if not __debug__:raise RuntimeError("Enable assertions")
first=1101171052667
real=[tuple(map(int,z)) for z in list(csv.reader(open("output/trace.csv")))[1:] if first<=int(z[0])<=first+1024]
assert len(real)==1025
base={};correct={}
for x,y,c,d in [tuple(map(int,z))for z in list(csv.reader(open("output/colours.csv")))[1:]]:
    base[x,y]=c;correct[x,y]=d
assert len(base)==13369 and all(base.values())and all(correct.values())
changed=frozenset(a for a in base if base[a]!=correct[a])
def steps(x,y,h,v):
    h=(h+(1 if WORD[v%18]=="R"else -1))%4
    return x+int(h==1)-int(h==3),y+int(h==0)-int(h==2),h
@lru_cache(None)
def replay(cells):
    local={}
    x,y,h=-44,-11,3
    tr=[];possible=set();earliest=None
    for i,(t,a,b,d,c,fresh,e)in enumerate(real):
        p=x,y
        v=local.get(p,correct.get(p,0) if p in cells else base.get(p,0))
        assert t==first+i
        if cells==frozenset(changed):assert (a,b,d,c)==(x,y,h,v)
        if (not v)!=fresh or (fresh and (x,y,h)!=(a,b,d)):
            if earliest is None:earliest=i,tuple(sorted(possible))
        if p in changed and p not in cells:possible.add(p)
        tr.append((x,y,h,v))
        local[p]=v%18+1
        x,y,h=steps(x,y,h,v)
    return earliest,tuple(tr)
actual=replay(frozenset(changed))[1]
miss,old=replay(frozenset())
def divergence(j):
    return next((i for i,(a,b)in enumerate(zip(actual,old)) if a[:j]!=b[:j]),None)
print("Changes",len(changed),"of",len(base))
print("First differences, read event",divergence(4),"pose",divergence(3),"position",divergence(2),"discovery list",miss[0])
for j in [divergence(4),divergence(3),miss[0]]:
    print(j,"actual",actual[j],"initial",old[j])
assert divergence(4)==91 and miss[0]==131
print("First differing readings on the true path")
need={}
for i,(x,y,h,c)in enumerate(actual):
    if (x,y)in changed:need.setdefault((x,y),i)
print(len(need),list(need.items())[:10])
assert replay(frozenset(need))[1]==actual
print("Changed cells along true path",[(p,base[p],correct[p])for p in list(need)[:10]])
states={frozenset()}
rows=[]
for k in range(5):
    new=set()
    good=[]
    for chosen in sorted(states,key=lambda s:sorted(s)):
        error,track=replay(chosen)
        if error is None:good.append(chosen)
        else:
            for p in error[1]:new.add(chosen|{p})
        rows.append([k," ".join(f"{x},{y}" for x,y in sorted(chosen)),error[0]if error else "",int(not error)])
    print("depth",k,"tested",len(states),"successes",len(good))
    if good:
        print("minimum solutions",list(map(sorted,good[:10])))
        break
    if len(new)>2500:break
    states=new
with open("output/repairs.csv","w",newline="")as f:
    w=csv.writer(f,lineterminator="\n")
    w.writerow("changes cells first_discovery_mismatch passes".split())
    w.writerows(rows)

