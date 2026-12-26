"""Exploratory diagnostic. Preserve the pre-registered rankings and outcomes."""
from routes31 import *
from fractions import Fraction

def options(m,d):
    a=m["access"]
    ports={(i%132-55,i//132-76,h):(v,n) for i,h,s,v,n,t,g in a["sites"]}
    protected=set().union(*rings(d,*poses(m)))
    first,loss,_,_=test(protected,ports)
    site=lambda z:ix(*z[:2])
    initial={site(u) for u in first}
    still=set(a["winners"])-{site(z) for z in loss}
    traffic={i:t for i,h,s,v,n,t,g in a["sites"]}
    cost={i:n for i,h,s,v,n,t,g in a["sites"]}
    # Exact mean prior traffic per departure required on the path.
    weight={j:Fraction(sum(traffic[i] for i in p),len(p)*cost[j])
            for j,p in zip(a["winners"],a["paths"])}
    def select(order,valid):
        return next((z for z in order if z in valid),None)
    return {"roots":select(a["visit31"],initial),
            "graph":select(a["switch31"],still),
            "mean":min(still,key=lambda j:(-weight[j],j),default=None)}

def main():
    folder=Path("work/preview") if "--live" in sys.argv else P
    boards={(*ident(m),m["stage"]):(m,d) for f in ("frozen","changed") for m,d in frozen(folder/(f+".bin"))}
    checkpoints={ident(r):int(r["checkpoint"]) for r in read(folder/"windows.csv")}
    rows=[]
    for r in read(folder/"chain-cases.csv"):
        pred=options(*boards[(*ident(r),r["stage"])])
        row={k:r[k] for k in ("group","trial","cohort","stage","strict","clock")}
        row["later"]=int(checkpoints[ident(r)]>=39000000000000)
        for k,j in pred.items():
            kind="visit" if k=="roots" else "switch"
            obs=r[kind+"_site"]
            if obs:need(j is not None)
            pick=point(j) if j is not None else ""
            base=r[kind+"31_guess"]
            row[k+"_guess"]=pick
            row[k+"_changed"]=int(pick!=base) if obs else ""
            row[k+"_correct"]=int(pick==obs) if obs else ""
            row[k+"_gain"]=int(pick==obs)-int(base==obs) if obs else ""
        rows.append(row)
    dump(folder,"refined",rows)
    for later in (0,1):
        for name in ("roots","graph","mean"):
            a=[r for r in rows if r["later"]==later and r[name+"_gain"]!=""]
            print(later,name,len(a),sum(r[name+"_changed"] for r in a),sum(r[name+"_correct"] for r in a),
                 Counter(r[name+"_gain"] for r in a))

if __name__=="__main__":
    main()
