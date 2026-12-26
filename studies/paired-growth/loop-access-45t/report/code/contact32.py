"""Exploratory test of the single-snapshot criterion at every change."""
from survival32 import cases,poses,replay,dump,P,need
from snapshot32 import samples
from outer32 import sources
from ast import literal_eval
from pathlib import Path
from collections import Counter
import sys

def run(live):
    folder=Path("work/preview") if live else P
    rows=[]
    def score(kind,event,d,q):
        ref=replay(d,q)
        for r in samples(d,q,ref["first"],ref["states"]):
            need(ref["first"][0]+r["offset"]+1+r["remaining"]==ref["length"])
            rows.append(dict(kind=kind,event=event,**r))
    for r,d in cases(folder):score("placement",r["switch_clock"],d,poses(r))
    guards=Path("work/outer-sample") if live else P
    if (guards/"guard-survival.csv").exists():
        import csv
        with (guards/"guard-survival.csv").open() as f:
            for (r,d),g in zip(sources(live),csv.DictReader(f),strict=True):
                need(r["clock"]==g["clock"])
                score("outer",r["clock"],d,[literal_eval(g["tracked"])])
    only=[r for r in rows if r["kind"]=="placement"]
    print("All snapshot tests",len(rows),"placements",len(only),
          "extra contacts without switch",sum(r["earliest"]!=r["delay"] for r in only))
    totals=[]
    for k in ("target","partner"):
        for size in ("4","8","other","all"):
            part=[r for r in only if r["role"]==k and r["ordinal"]==1 and
                  (size=="all" or (str(r["length"]) if r["length"] in (4,8) else "other")==size)]
            need(all(not r["linked"] for r in part))
            result=dict(role=k,size=size,losses=len(part),
                        no_digit=sum(not r["armed"] for r in part),
                        no_meeting=sum(not r["contacts"] for r in part),
                        contact_only=sum(r["contacts"]>0 and r["delay"]=="" for r in part),
                        returned=sum(r["delay"]!="" for r in part),
                        delayed=sum(r["delay"]!="" and r["earliest"]!=r["delay"] for r in part))
            print(*(str(v) for v in result.values()))
            totals.append(result)
    dump(folder,"snapshot",rows)
    dump(folder,"first-loss",totals)

if __name__=="__main__":run("--live" in sys.argv)
