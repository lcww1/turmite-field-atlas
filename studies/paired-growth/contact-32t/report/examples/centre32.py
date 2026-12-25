"""Physical centre and marker checks. The small replay uses successful() only."""
from links32 import H,check,predict,route,initial,cycle
from arrival32 import snapshot,arrival
from snapshot32 import samples
from collections import Counter

def successful(entry):
    d=bytearray(map(int,"".join(entry["board"])))
    q=(44,0,2)
    z=predict(d,[q])
    k,port,other,_=z["first"]
    post,p=snapshot(d,k)
    call=arrival(post,p,q)
    check(call==dict(ahead=262,back=9,arc=252,read=9,disjoint=0,shared=1))
    check(k==2 and port==(1,1,0) and other==(1,1,2))
    arc=cycle(post,H)
    arc=arc[:arc.index(q)]
    suffix=route(d)[0][k+1:]
    check([u for u in suffix if u[:2] in {v[:2] for v in arc}]==[(1,0,3)])
    check((1,0,1) in arc and initial(post,(1,0,3))==2)
    # Work out the next two itineraries from the first board by counting
    # departures on each frozen path. Then run a separate writing walk.
    visits=[]
    a=d.copy()
    forecast=[]
    for j in range(3):
        path,_=route(a)
        if j==2:
            from links32 import results
            west=(-45,46,3)
            w=predict(a,[west])
            check(w["start"]==((0,796),) and w["first"]==(232,q,(44,0,0),0))
            left=results(w,0)
            right=results(w,-1)
            check((left["loss"],left["size"],left["final"])==(4,804,0))
            check((right["loss"],right["size"],right["final"])==(3,4,0))
            check(west not in path)
            test=samples(a,[west],w["first"],w["states"])
            check([r["delay"] for r in test]==[3,"",4,""])
        n=Counter()
        for u in path:
            c=(initial(a,u)+n[u[:2]])%10
            if u==q:visits.append((entry["start"]+len(forecast),c))
            n[u[:2]]+=1
            forecast.append((u,c))
        for (x,y),v in n.items():
            i=132*(y+76)+x+55
            a[i]=(a[i]+v)%10
    check(visits==[(entry["start"]+k+call["ahead"],call["read"]),(31797232741028,0)])
    b={(i%132-55,i//132-76):c for i,c in enumerate(d)}
    p=H
    ends=[]
    def frozen(q):
        start=q
        linked=False
        n=0
        while True:
            linked |= q==H
            x,y,h=q
            h=(h+(1 if "RLLLLRRRRR"[b[q[:2]]]=="R" else -1))%4
            q=(x+(0,1,0,-1)[h],y+(1,0,-1,0)[h],h)
            n+=1
            check(n<=40128)
            if q==start:return int(linked),n
    truth=[]
    for j,(u,c) in enumerate(forecast):
        check(p==u and c==b[p[:2]])
        b[p[:2]]=(c+1)%10
        if len(ends)==2 and j>=12+508+232 and c in (0,4):
            truth.append((j-12-508,u,(frozen(west),frozen((44,0,0)))))
        x,y,h=p
        h=(h+(1 if "RLLLLRRRRR"[c]=="R" else -1))%4
        p=(x+(0,1,0,-1)[h],y+(1,0,-1,0)[h],h)
        if p==H:ends.append(entry["start"]+j+1)
    check(truth==w["states"])
    check(ends==[31797232740288,31797232740796,31797232741264])
    print("Centre visits",visits,"from",entry["start"],"first call",call)
    return visits

def run(live):
    from survival32 import P,read,dump,replay,home,chain
    from circuit27 import selected
    from pathlib import Path
    import json
    folder=Path("work/preview") if live else P
    group=list(selected() if live else chain.frames())
    logged,events=chain.analyse(group)
    rows=[]
    visits=[]
    answers=[]
    for t,u,mask,d in group:
        for name,q,flag in chain.TARGETS:
            if not mask&flag:continue
            ref=replay(d,[q])
            z=predict(d,[q])
            check(all(z[k]==v for k,v in ref.items()))
            b=bytearray(d)
            tr=home(b)
            check(t+len(tr)==u)
            seen=[(t+i,c) for i,(x,y,h,c) in enumerate(tr) if (x,y,h)==q]
            if name=="centre":visits.extend(seen)
            if not z["first"]:continue
            k=z["first"][0]
            parts=samples(d,[q],ref["first"],ref["states"])
            for r in parts:
                if r["role"]!="target":continue
                tick=k+r["offset"]
                if r["linked"]:answers.append((name,t+tick))
                f=arrival(*snapshot(d,tick),q)
                if f is not None:
                    tr2=home(bytearray(b))
                    check(tr2[f["arc"]]==(*q,f["read"]) and u+f["arc"]==t+tick+f["ahead"])
                rows.append(dict(name=name,home=t,clock=t+tick,**r,
                    arrival=t+tick+f["ahead"] if f else "",read=f["read"] if f else ""))
    check(answers==[(r["target"],r["clock"]) for r in events if r["event"]=="join" and
             any(s["home"]==r["home"] and s["name"]==r["target"] for s in rows)])
    for r in rows:
        a=next(e for e in events if r["name"]==e["target"] and r["clock"]==e["clock"])
        check((a["event"]=="join")==bool(r["linked"]))
    expected=successful(json.loads(Path("report/examples/approaches.json").read_text())[-1])
    check(visits[:2]==expected)
    dump(folder,"physical-survival",rows)
    print("From initially detached trips",len(answers),"joins",len(rows),"changes",visits)

if __name__=="__main__":
    import sys
    run("--live" in sys.argv)
