"""Independent integer-indexed audit of all recorded counterfactual trials."""
import csv
from pathlib import Path
if not __debug__:raise RuntimeError("Enable assertions")
step=1j,1,-1j,-1
s0={};s1={}
for x,y,a,b in (map(int,v)for v in list(csv.reader(open("output/colours.csv")))[1:]):
    s0[x+y*1j]=a;s1[x+y*1j]=b
actual=[(x+y*1j,d,v,f)for t,x,y,d,v,f,e in (map(int,v)for v in list(csv.reader(open("output/trace.csv")))[1:])if t>=1101171052667]
def replay(switched,full=False):
    replace={}
    p=-44-11j;d=3
    possible=set()
    for j,(q,h,a,f)in enumerate(actual):
        c=replace.get(p,(s1 if p in switched else s0).get(p,0))
        if full:assert (q,h,a)==(p,d,c)
        if int(c==0)!=f or (f and (q,h)!=(p,d)):return j,possible
        if p not in switched and s0.get(p)!=s1.get(p):possible.add(p)
        replace[p]=1+c%18
        d=(d+(1 if c in [2,4,5,17]else -1))%4
        p+=step[d]
    return None,None
assert len(actual)==1025
need=frozenset(q for q,h,a,f in actual if s0.get(q)!=s1.get(q))
assert len(need)==221 and replay(need,True)[0] is None
def cells(s):
    return frozenset(complex(*map(int,q.split(',')))for q in s.split())
record={cells(z["cells"]):int(z["first_discovery_mismatch"]or -1)for z in csv.DictReader(open("output/repairs.csv"))}
checked=set();success=[]
for changes,expected in record.items():
    i,child=replay(changes)
    assert (i if i!=None else -1)==expected
    if i==None:success.append(changes)
    elif len(changes)<3:
        for p in child:assert changes|{p} in record
assert frozenset()in record and len(success)==5 and {len(r) for r in success}=={3}
assert frozenset.intersection(*success)=={-41-7j}
print(len(record),"candidate trials, all nonterminal branches covered through three changes")
print("Five successful triples. Only common change at (-41,-7)",s0[-41-7j],"to",s1[-41-7j])
print(len(need),"true read corrections checked")

