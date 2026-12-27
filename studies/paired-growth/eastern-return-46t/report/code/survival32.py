"""A second, writing implementation checks each no-write prediction."""
from tables30 import blocks
from sites30 import read, poses, chain, home, need, dump, P
from links32 import predict,results
from collections import Counter
from pathlib import Path
import sys,json
from ast import literal_eval

def replay(d,targets):
    # Work from the unchanged initial board. The physical witness code uses
    # the original per-write reference functions rather than the predictor.
    def inspect(queries):
        states=[]
        for p in queries:
            ring=chain.ring(b,p)
            states.append((int(chain.HOME in ring),len(ring)))
        return tuple(states)
    b=bytearray(d)
    start=inspect(targets)
    first=None
    out=[]
    tr=home(bytearray(d))
    count=0
    for k,(x,y,h,v) in enumerate(tr):
        j=132*(y+76)+55+x
        need(v==b[j])
        b[j]=(v+1)%10
        if v not in (0,4):continue
        count+=1
        if first is None:
            now=inspect(targets)
            linked=[i for i,s in enumerate(now) if s[0] and not start[i][0]]
            if not linked:continue
            first=(k,(x,y,h),(x,y,(h+2)%4),linked[0])
        out.append((k,(x,y,h),inspect((*targets,first[2]))))
    return dict(length=len(tr),swaps=count,first=first,start=start,states=out)

def detail(d,targets):
    guess=predict(d,targets)
    truth=replay(d,targets)
    summary=dict(made=int(guess is not None),correct="",length=truth["length"],
                 retained_nodes="",swaps=truth["swaps"])
    if guess is not None:
        summary.update(retained_nodes=guess["retained"],
                       correct=int(all(guess[k]==v for k,v in truth.items())))
    if truth["first"] is None:return summary,truth
    k,p,q,i=truth["first"]
    a=results(truth,i)
    b=results(truth,-1)
    summary.update(open_offset=k,port=str(p),partner=str(q),target=str(targets[i]),
        same_loss=int(a["loss"]==b["loss"]),same_end=int(a["final"]==b["final"]),
        remaining=truth["length"]-1-k)
    for prefix,r in (("target",a),("partner",b)):
        summary.update({prefix+"_"+key:v for key,v in r.items()})
    for lag in (0,6,12,24):
        linked=[s[i][0] for u,_,s in truth["states"] if u<=k+lag]
        summary["seen"+str(lag)]=linked[-1] if k+lag+1<truth["length"] else ""
    return summary,truth

def aggregate(rows):
    if not rows:return {}
    a=Counter(joins=len(rows),made=sum(r["made"] for r in rows),
              correct=sum(r["correct"]==1 for r in rows),
              unique=len(set(r["event"] for r in rows)),
              different=sum(not r["same_loss"] for r in rows),
              end_diff=sum(not r["same_end"] for r in rows),
              poses=sum(r["length"] for r in rows),
              retained=sum(r["retained_nodes"] or 0 for r in rows),
              changes=sum(r["swaps"] for r in rows))
    for k in ("target","partner"):
        a[k+"_lost"]=sum(r[k+"_loss"]!="" for r in rows)
        a[k+"_rejoined"]=sum(r[k+"_back"]!="" for r in rows)
        a[k+"_final"]=sum(r[k+"_final"] for r in rows)
        for n in (4,8):
            a[k+"_"+str(n)]=sum(r[k+"_size"]==n for r in rows)
    for lag in (0,6,12,24):
        field="seen"+str(lag)
        pool=[r for r in rows if r[field]!=""]
        a[field]=len(pool)
        a[field+"_right"]=sum(r[field]==r["target_final"] for r in pool)
        a[field+"_loss"]=sum(not r["target_final"] for r in pool)
        a[field+"_cert"]=sum(r["correct"]==1 for r in pool)
    return dict(a)

def cases(folder):
    stream=iter(blocks(folder/"site-before.bin"))
    for r in read(folder/"site-cases.csv"):
        if not r["switch_clock"]:continue
        d=next(stream)
        if r["cohort"]!="earlier" and r["reason"]=="open":yield r,d
    need(next(stream,None) is None)

def check(folder,dev=False):
    rows=[]
    for r,d in cases(folder):
        queries=poses(r)
        summary,truth=detail(d,queries)
        k,p,q,i=truth["first"]
        need(p[:2]==literal_eval(r["switch_site"]) and i==(0 if r["switch_side"]=="1" else 1))
        need(int(r["switch_home"])+k==int(r["switch_clock"]))
        need(int(r["switch_home"])+truth["length"]==int(r["close"]))
        need(str(summary["target_loss"])==r["cut_after"] and summary["target_final"]==int(r["retained"]))
        key={u:r[u] for u in ("cohort","group","trial","strict","stage","clock","switch_home")}
        rows.append(key|dict(event=r["switch_clock"])|summary)
    result=[]
    for tag,part in [("all",rows),("primary-C",[r for r in rows if r["cohort"]=="separated" and
              r["stage"]=="C" and r["group"]=="main" and r["strict"]=="1"])]:
        if part:
            result.append(dict(sample=tag,**aggregate(part)))
            print(result[-1])
    if not dev:
        dump(folder,"survival",rows)
        dump(folder,"survival-summary",result)
    for r in rows:
        if r["correct"]!=1:print("Uncovered or incorrect",r["event"],r["correct"])
    return rows
if __name__=="__main__":
    if "--development" in sys.argv:check(Path(sys.argv[-1]),True)
    else:check(Path("work/preview") if "--live" in sys.argv else P)

