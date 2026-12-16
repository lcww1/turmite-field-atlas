"""Check all integer shell tests and the handoff to the earlier area table."""
from reconcile import stream
import itertools,collections,sys,csv
from pathlib import Path
if not __debug__:raise RuntimeError("Use assertions")
tail="--tail" in sys.argv
sources=["shells"]if tail else ["earlier","shells"]
stats=collections.Counter()
worst={}
focus=[]
prior=None
a=7472366 if tail else 6679852
expected=(r for r in stream("output/complete.csv.gz")if r["area"]>=a)
shells=itertools.chain.from_iterable(stream("output/"+p+".csv.gz") for p in sources)
important={z['area']:z for z in stream("output/parent.csv")}
for row,ref in zip(shells,expected,strict=True):
    assert all(ref[k]==row[k]for k in ('area','opening','closing','sites32'))
    assert row["area"]==a and (not prior or row["opening"]==prior+1)
    a+=1
    prior=row["closing"]
    o,s,light,q,d=(row[k]for k in ("O","sites","sites32","quota0","retreat64"))
    stats["complete"]+=1
    stats["returns"]+=int(row["returns"]>0)
    assert 0<=light<=s<=row["closing"]-row["opening"]
    if not o:
        assert q==d==ref["V"]==0
        continue
    assert row["returns"] and s and light
    stats['positive O']+=1
    stats['units']+=o
    if row["area"] in important:
        z=important[row["area"]]
        assert (z["start"],z["end"],z["sites"],z["s32"],z["returns"],z["O"])==(row["opening"],row["closing"],s,light,row["returns"],o)
    assert (d<0)==(64*o>light) and (d==0)==(q>=64)
    conditions={"square light":o*o>40*light,"square all":o*o>40*s,"linear all":64*o>s,"linear light":64*o>light,"retreat":d>0,"over twelve":d>12}
    for k,x in conditions.items():stats[k]+=int(x)
    if any(conditions.values()):focus.append(row)
    for k,n,b in [("square light",o*o,light),("square all",o*o,s),("linear all",64*o,s),("linear light",64*o,light),("retreat",d,1)]:
        old,den,_=worst.get(k,(-1,1,None))
        if n*den>b*old:worst[k]=n,b,row["area"]
print("Totals",dict(stats))
assert stats["complete"]==(604818 if tail else 1397332)
print("Closing",prior,"last opening area",a-1)
for k,(n,d,a)in worst.items():print(k,n,d,n/d,a)
for a,g in itertools.groupby(stream("output/radii.csv"),lambda z:z["area"]):
    sets=list(g)
    o=s=0
    q=10**10;bottleneck=None
    for v,z in enumerate(sets):
        assert z["radius"]==len(sets)-v-1
        o+=z["clips"];s+=z["light"]
        assert (o,s)==(z["requests_above"],z["pool_above"])
        if o and s//o<q:q=s//o;bottleneck=z
    assert o==important[a]["O"] and s==important[a]["s32"]
    assert q=={7472366:225,8063730:289}[a]
    assert all(q*z["requests_above"]<=z["pool_above"]for z in sets)
    print("No retreat",a,"quota",q,"attained",bottleneck)
if not tail:
    assert "every byte" in Path("checks/earlier.log").read_text()
    with open("output/exceptions.csv","w",newline="")as f:
        w=csv.DictWriter(f,fieldnames=list(focus[0]),lineterminator="\n")
        w.writeheader()
        w.writerows(focus)

