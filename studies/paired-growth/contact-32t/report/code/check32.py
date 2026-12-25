"""Compare robust decisions with later physical replays. One row per query."""
from collections import Counter
from statistics import median
from pathlib import Path
from survival32 import read,dump,cases,poses,P,need
from decision32 import analyse
import sys

def summary(part):
    if not part:return {}
    f=Counter(joins=len(part),survive=sum(r["final"] for r in part),
        already=sum(r["fixed"]==0 for r in part),
        same_last=sum(r["fixed"]==r["last"] for r in part),
        improves=sum(r["simple"]>r["fixed"] for r in part),
        any_same=sum(r["fixed"]==r["any_read"] for r in part),
        counterexamples=sum(r["toggle_subset"]!="[]" for r in part),
        any_counterexamples=sum(r["any_toggle_subset"]!="[]" for r in part))
    for col in ("fixed","any_read","last","lead","simple"):
        f["median_"+col]=median(r[col] for r in part)
    for n in (0,6,12,24):
        eligible=[r for r in part if r["after"]>n]
        for k in ("fixed","any_read","simple"):
            f[k+str(n)]=sum(r[k]<=n for r in eligible)
        f["open"+str(n)]=len(eligible)
    return dict(f)

def test(folder,dev=False):
    when={(r["group"],r["trial"]):int(r["checkpoint"]) for r in read(folder/"windows.csv")}
    rows=[]
    for r,d in cases(folder):
        start=when[r["group"],r["trial"]]
        tag="earlier" if start<31200000000000 else "later"
        results=analyse(d,poses(r))
        if not results:
            print("Skipped",r["switch_clock"])
            continue
        for result in results:
            case={k:r[k] for k in ("group","trial","strict","cohort","stage","switch_clock")}
            need(result["offset"]+int(r["switch_home"])==int(r["switch_clock"]))
            if result["role"]=="target":need(result["final"]==int(r["retained"]))
            rows.append(case|dict(period=tag,checkpoint=start)|result)
    totals=[]
    for period in ("earlier","later"):
        for role in ("partner","target"):
            pool=[r for r in rows if r["role"]==role and r["period"]==period]
            if not pool:continue
            s=dict(period=period,role=role,**summary(pool))
            print(s,flush=True)
            totals.append(s)
    if not dev:
        dump(folder,"decisions",rows)
        dump(folder,"decision-summary",totals)
    return rows

if __name__=="__main__":
    if "--development" in sys.argv:test(Path(sys.argv[-1]),True)
    else:test(Path("work/preview") if "--live" in sys.argv else P)
