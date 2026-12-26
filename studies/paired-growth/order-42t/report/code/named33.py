"""Trip ranks, waits and closure tests for the actual three headings.
No estimates from moves per second or mean trip length are used here."""
from pathlib import Path
from collections import Counter
from statistics import median
import sys,json,hashlib
from circuit27 import chain
from experiment33 import test,read,dump,need,LIMIT,cycle,H

A=Path("report/reference")
B=Path("report/data")
def extract(folder,tag,rank=0):
    manifest=read(folder/(tag+'-blocks33.csv'))
    old=rank
    for r in manifest:
        need(int(r["start_rank"])+old==rank)
        rank+=int(r["trip_count"])
    buf=(folder/(tag+"-33.bin")).read_bytes()
    items=read(folder/(tag+"-33.csv"))
    need(len(buf)==20064*len(items))
    a=[(int(r["home"]),int(r["end"]),int(r["mask"]),bytearray(buf[j*20064:(j+1)*20064]))for j,r in enumerate(items)]
    ranks={int(r["home"]):int(r["rank"])+old for r in items}
    need(len(ranks)==len(items))
    return a,ranks,rank,int(manifest[-1]["end"])

def historic(current=True):
    a,ranks,n,endpoint=extract(A,"prior")
    if current:
        b,r,total,end=extract(B,"current",n)
        a+=b;ranks.update(r);n=total;endpoint=end
    entries,steps=chain.analyse(a)
    boards={}
    for t,u,k,d in a:
        f=d.copy();chain.home(f)
        if t in boards:need(d==boards[t])
        boards[t]=d;boards[u]=f
    return entries,steps,boards,ranks,n,endpoint

def main():
    current="--prior" not in sys.argv
    e,s,d,rank,n,end=historic(current)
    print("Physical",n,"complete trips through",end,Counter((r["target"],r["outcome"],r["failed"]) for r in e))
    pending=[];truth=[]
    target={name:q for name,q,mask in chain.TARGETS}
    for k in e:
        if not k["failed"]: continue
        u=k["end"]; a=k["target"];i=rank[k["home"]]
        j=next((r for r in s if r["target"]==a and r["clock"]>=u and r["event"]=="join"),None)
        pending.append((dict(target=a,home=u,prior=k["radius_before"],rank=i),d[u],[target[a]],{}))
        truth.append(dict(next_rank=rank[j["home"]] if j else "",wait=rank[j["home"]]-i if j else "",
             clock=j["clock"] if j else "",moves=j["clock"]-u if j else "",
             next_site=j["site"] if j else "",read=j["read"] if j else "",
             observed_trips=n-i-1,observed_moves=end-u))
    result=test(pending)
    for v,t in zip(result,truth,strict=True):
        need(v["radius"]==next(r["radius_after"] for r in e if r["end"]==v["home"] and r["target"]==v["target"]))
        if t["clock"] and t["wait"]<=LIMIT:
            need((v["trip"],v["opening"],v["pose"],v["digit"])==(t["wait"],t["clock"],t["next_site"],t["read"]))
        elif t["observed_trips"]>=LIMIT:need(v["trip"]=="")
        else:need(not v["trip"] or v["trip"]>t["observed_trips"])
        v.update(t)
    for key in target:
        part=[v for v in result if v["target"]==key]
        if not part:continue
        print(key,len(part),"observed",sum(bool(v["wait"]) for v in part),"in 65536",sum(bool(v["trip"]) for v in part))
        for testname,cond in [("all",lambda r: True),("r<=1",lambda r:r["radius"]<=1),
          ("inward",lambda r:r["delta"]<0),("other",lambda r:r["delta"]>=0)]:
            vals=[r["wait"] for r in part if cond(r) and r["wait"]]
            if vals:print(testname,len(vals),sum(x<=4096 for x in vals),min(vals),median(vals),max(vals))
    if current:
        dump(B,"actual33",e)
        dump(B,"changes33",s)
        dump(B,"delays33",result)
if __name__=="__main__":main()
