"""Compare the graph and splicing hypotheses with the saved forecasts and replays."""
from sites30 import *
from tables30 import blocks
from ast import literal_eval
from splice31 import forecast

def key31(r):
    return (*ident(r),r["stage"])


def main():
    folder=Path("work/preview") if "--live" in sys.argv else P
    frames={key31(m):(m,d) for f in ["frozen","changed"] for m,d in frozen(folder/(f+".bin"))}
    fields=iter(blocks(folder/"site-before.bin"))
    graph={key31(r):r for r in read(folder/"capacity-cases.csv")}
    times={ident(r):int(r["checkpoint"]) for r in read(folder/"windows.csv")}
    stats=defaultdict(Counter)
    result=[]
    for r in read(folder/"site-cases.csv"):
        b=bytearray(next(fields)) if r["switch_clock"] else None
        if r["cohort"]=="earlier" or r["reason"]!="open":
            continue
        m,d=frames[key31(r)]
        sites=m["access"]
        ports={i:((i%132-55,i//132-76,h),n) for i,h,s,v,n,t,g in sites["sites"]}
        p,q=poses(m)
        calls=forecast(sites["paths"],ports,rings(d,p,q),(p,q))
        need(set(calls)==set(sites["winners"]))
        base={k:r[k] for k in ("cohort","group","trial","strict","stage","clock")}
        checkpoint=times[ident(r)]
        period="held" if checkpoint>=38000000000000 else "earlier"
        row=base|dict(checkpoint=checkpoint,period=period,possibilities=len(calls))
        count=Counter(boards=1)
        for name in ("ports","chain","graph","cut","first","entry","exit"):
            count[name]=int(graph[key31(r)][name])
        if b is not None:
            j=ix(*literal_eval(r["switch_site"]))
            expected=calls[j]
            path=sites["paths"][sites["winners"].index(j)]
            offset=expected[0][0]
            i0=int(r["switch_clock"])-int(r["switch_home"])-offset
            tr=home(b.copy())
            observed=[]
            # Replay through the last site, including quieter intervening reads.
            for i,(x,y,h,v,*_) in enumerate(tr[:i0+len(path)]):
                loc=ix(x,y)
                need(b[loc]==v)
                b[loc]=(v+1)%10
                if i>=i0 and v in (0,4):
                    observed.append((i-i0,mask(rings(b,p,q))))
            need(observed)
            bit=1 if r["switch_side"]=="1" else 2
            good=int(observed==expected)
            lost=int(any(not (v&bit) for k,v in observed))
            both=int(any(v==3 for k,v in observed))
            row.update(path_length=len(path),poses=str([ports[u][0] for u in path]),
                       costs=str([ports[u][1] for u in path]),expected=str(expected),
                       observed=str(observed),correct=good,first_side=bit,loss=lost,both=both,
                       end_mask=observed[-1][1],closing_mask=r["after_mask"])
            count.update(switches=1,correct=good,swaps=len(observed),
                    multiple=int(len(observed)>1),multiple_ok=good*int(len(observed)>1),
                    loss=lost,both=both,changed=int(observed[-1][1]!=bit),
                    different_by_home=int(observed[-1][1]!=int(r["after_mask"])),
                    regained=int(lost and int(r["retained"])))
        result.append(row)
        for sample in (["extra"] if r["group"]=="extra" else ["all"]+(["primary"] if int(r["strict"]) else [])):
            stats[period,r["cohort"],sample,r["stage"]].update(count)
    need(next(fields,None) is None)
    keys=dict.fromkeys(k for row in result for k in row)
    dump(folder,"splice-cases",[keys|r for r in result])
    cols=sorted(set().union(*(set(x) for x in stats.values())))
    dump(folder,"splice-summary",[dict(period=k[0],cohort=k[1],sample=k[2],stage=k[3],
                                 **{n:s[n] for n in cols}) for k,s in sorted(stats.items())])
    for period in ("earlier","held"):
        c=sum((s for k,s in stats.items() if k[0]==period and k[2]!="primary"),Counter())
        print(period,dict(c))
    for row in result:
        if row.get("correct")==0:print("Mismatch",row)


if __name__=="__main__":
    main()
