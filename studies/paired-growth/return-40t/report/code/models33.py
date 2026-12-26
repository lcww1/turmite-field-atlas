"""Score fixed thresholds trained on 31-32T. The precision of a radius-one
warning and its recall are reported separately. No independence assumption."""
import csv,sys
from collections import Counter
from statistics import median
from pathlib import Path
from experiment33 import read,dump,need,HORIZONS
DEV=Path("report/reference/development32.csv")
LIMITS=Path("report/reference/cuts33.csv")
def label(r,n):
    return bool(r["trip"]) and int(r["trip"])<=n

def value(r,k):
    if k=="one":return int(r["radius"])
    if k=="inward":return int(r["delta"])
    if k=="flow":return -int(r[k])
    return int(r[k])

def indicators(sample):
    return ["radius","price","flow","one"] + (["inward"] if sample=="reopen" else [])

def rows(data,sample):
    return [r for r in data if r["sample"]==sample and int(r["complete"])]

def fit(dev):
    result=[]
    for sample in ("pair","reopen"):
        a=rows(dev,sample)
        for n in HORIZONS:
            labels=[label(r,n) for r in a]
            for k in indicators(sample):
                xs=[value(r,k) for r in a]
                # Maximise training hits, choose fewer alerts if tied.
                def score(u):return sum((x<=u)==y for x,y in zip(xs,labels))
                cuts=sorted(set([min(xs)-1]+xs))
                best={"one":1,"inward":-1}.get(k)
                if best is None:best=max(cuts,key=score)
                # thresholds in original units, flow increasing
                result.append(dict(sample=sample,trips=n,metric=k,cmp=">=" if k=="flow" else "<=",
                   threshold=-best if k=="flow" else best,development=len(a),hits=score(best)))
    return result

def auc(positive,negative):
    if not positive or not negative:return ""
    return round(sum((x<y)+.5*(x==y) for x in positive for y in negative)/(len(positive)*len(negative)),6)

def score(a,k,n,limit,which):
    good=[value(r,k) for r in a if label(r,n)]
    bad=[value(r,k) for r in a if not label(r,n)]
    t= -limit if k=="flow" else limit
    tp=sum(x<=t for x in good)
    fp=sum(x<=t for x in bad)
    return dict(subset=which,total=len(a),opened=len(good),tp=tp,fp=fp,
      fn=len(good)-tp,tn=len(bad)-fp,correct=tp+len(bad)-fp,baseline=max(len(good),len(bad)),
      auc=auc(good,bad),distinct_events=len({r["opening"] for r in a if label(r,n)}))

def evaluate(data,table):
    result=[]
    for z in table:
        a=rows(data,z["sample"])
        n=int(z["trips"]);k=z["metric"];t=int(z["threshold"])
        only=[r for r in a if r["strict"]=="1" and r["group"]=="main"]
        main=[r for r in only if r["cohort"]=="separated" and r["stage"]=="C"]
        # Recheck one earliest eligible stage per placement. This reduces,
        # but does not remove, dependence between the overlapping samples.
        seen={}
        for r in sorted(a,key=lambda v:int(v["home"])):
            seen.setdefault((r["group"],r["trial"]),r)
        for tag,part in [('all',a),('first',list(seen.values())),('strict-main',only),('primary-C',main)]:
            result.append(z|score(part,k,n,t,tag))
    return result

def compact(v):
    for q in v:
        if q["subset"]=="all" and int(q["trips"])==4096:
            print(*(q[k] for k in 'sample metric threshold total opened tp fp fn tn correct baseline auc'.split()))

def main():
    if "--fit" in sys.argv:
        from pathlib import Path
        dev=read(DEV)
        table=fit(dev)
        dump(DEV.parent,"cuts33",table)
        compact(evaluate(dev,table));return
    from pathlib import Path
    table=fit(read(DEV))
    need([{k:str(v) for k,v in r.items()} for r in table]==read(LIMITS))
    folder=Path("work/preview" if "--live" in sys.argv else "report/data")
    data=read(folder/"experiment33.csv")
    v=evaluate(data,table)
    dump(folder,"predictions33",v)
    compact(v)
    for s in ("pair","reopen"):
        a=rows(data,s)
        print(s,"radii",[(lo,hi,len(part),sum(label(r,4096) for r in part)) for lo,hi in
          [(0,1),(2,4),(5,8),(9,12),(13,16),(17,21),(22,100)] if
          (part:=[r for r in a if lo<=int(r["radius"])<=hi])])
if __name__=="__main__":main()
