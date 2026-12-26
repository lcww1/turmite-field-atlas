"""Secondary tests specified in reference/comparison33.txt.
The all-window and first-per-key comparisons are exploratory.
"""
from models33 import label,rows
from experiment33 import (placements,read,dump,need,code,cycle,initial,cost,opposite,traffic)
from pathlib import Path
from ast import literal_eval
import sys

def measure(r,d,qs):
    loop=set().union(*(set(cycle(d,q)) for q in qs))
    sites={opposite(q) for q in loop}-loop
    raw={p:traffic[code(p)//4]for p in sites}
    adj={p:v*(60//cost(initial(d,p)))for p,v in raw.items()}
    need(len(sites)==int(r["ports"]) and max(adj.values())==int(r["flow"]))
    f=dict(radius=int(r["radius"]),flow=int(r["flow"]),raw=max(raw.values()),
           cheap=-int(r["price"]),early=int(label(r,4096)),rank="",ties="",leader="",rawleader="")
    if f["early"]:
        p=literal_eval(r["pose"])
        need(p in sites)
        v=adj[p]
        f.update(rank=1+sum(w>v for w in adj.values()),ties=sum(w==v for w in adj.values()),
                 leader=int(v==f["flow"]),rawleader=int(raw[p]==f["raw"]))
    return f

def pairs(a,key,same):
    good=[v for v in a if v["early"]]
    bad=[v for v in a if not v["early"]]
    aligned=[(p[key],q[key])for p in good for q in bad if not same or p["radius"]==q["radius"]]
    w=sum(x>y for x,y in aligned);t=sum(x==y for x,y in aligned)
    return dict(wins=w,ties=t,pairs=len(aligned),
            agreement=round((w+t/2)/len(aligned),6) if aligned else "")

def main():
    live="--live" in sys.argv
    root=Path("work/preview" if live else "report/data")
    data=read(root/"experiment33.csv")
    more=[];table=[]
    for r,(v,d,qs,_) in zip(data,placements(root),strict=True):
        need(str(v["home"])==r["home"] and str(tuple(qs))==r["targets"])
        if not int(r["complete"]):continue
        more.append(dict(sample=r["sample"],group=r["group"],trial=r["trial"],stage=r["stage"],home=int(r["home"]))|measure(r,d,qs))
    if not live:
        from named33 import historic
        d=historic()[2]
        for r in read(root/"delays33.csv"):
            if r["target"]!="centre" or int(r["home"])<27*10**12 or int(r["observed_trips"])<4096:continue
            u=int(r["home"])
            more.append(dict(sample="centre",group="physical",trial=u,stage="observed",home=u)|measure(r,d[u],literal_eval(r["targets"])))
    for key in sorted({v["sample"] for v in more}):
        group=[r for r in more if r["sample"]==key]
        first={}
        for r in sorted(group,key=lambda x:x["home"]):
            first.setdefault((r["group"],r["trial"]),r)
        parts=[("all",group)]
        if key!="centre":
            parts.extend([("first",list(first.values())),("late",[r for r in group if r["home"]>=37500000000000])])
        for name,a in parts:
            p=[v for v in a if v["early"]]
            for conditioned in (0,1):
                for metric in ("raw","flow","cheap"):
                    t=dict(sample=key,subset=name,same=conditioned,metric=metric,n=len(a),opened=len(p),
                          top=sum(v["leader"]for v in p),sole=sum(v["leader"] and v["ties"]==1 for v in p),
                          rawtop=sum(v["rawleader"]for v in p))|pairs(a,metric,conditioned)
                    table.append(t)
                    if conditioned and metric=="flow":print(*t.values())
    dump(root,"priority33",more);dump(root,"compare33",table)
if __name__=="__main__":main()
