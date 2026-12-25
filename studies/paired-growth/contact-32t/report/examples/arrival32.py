"""A physical arrival time from a post-write board when a link is secure."""
from links32 import H,check,initial,cycle,cost
from snapshot32 import advance,next_change
from collections import Counter

def arrival(d,p,q):
    z=next_change(d,p,q)
    if not z["linked"] or z["delay"]!="":return None
    arc=cycle(d,H)
    arc=arc[:arc.index(q)]
    back=[]
    while p!=H:
        back.append(p)
        p=advance(p,initial(d,p))
    check(len(back)==z["remaining"] and len(arc)==z["length"])
    counts=Counter()
    # Check that the frozen suffix is valid and that the subsequent
    # home-to-query arc will still use the same outgoing arrows.
    for u in back:
        counts[u[:2]]+=1
        check(counts[u[:2]]<=cost(initial(d,u)))
    for u in arc:
        check(counts[u[:2]]<cost(initial(d,u)))
    encounters=sum(u[:2]==q[:2] for u in arc)
    return dict(ahead=1+len(back)+len(arc),back=len(back),arc=len(arc),
        read=(initial(d,q)+counts[q[:2]]+encounters)%10,
        disjoint=int(z["contacts"]==0),shared=z["contacts"])

def snapshot(d,k):
    b=bytearray(d)
    p=H
    for j in range(k+1):
        x,y,h=p
        i=132*(y+76)+x+55
        check(-55<=x<=76 and -76<=y<=75)
        c=b[i]
        b[i]=(c+1)%10
        p=advance(p,c)
    return b,p

def paired(entry,following):
    from links32 import predict
    d=bytearray(map(int,"".join(entry["board"])))
    queries=[tuple(i) for i in entry["targets"]]
    g=predict(d,queries)
    k,port,partner,j=g["first"]
    b,p=snapshot(d,k)
    answer=arrival(b,p,queries[j])
    check(answer==dict(ahead=361,back=148,arc=212,read=0,disjoint=1,shared=0))
    # The following board is consulted only after making the call.
    end,_=snapshot(d,g["length"]-1)
    check(end==bytearray(map(int,"".join(following["board"]))))
    z=predict(end,[tuple(i) for i in following["targets"]])
    i,site,_,_=z["first"]
    check(i==answer["arc"] and site==queries[j])
    check(entry["start"]+k+answer["ahead"]==following["start"]+i)
    print("Arrival at",site,entry["start"]+k+answer["ahead"],answer)

def main(live):
    from survival32 import P,read,dump,poses,cases,replay,home
    from outer32 import sources
    from pathlib import Path
    from ast import literal_eval
    folder=Path("work/preview") if live else P
    guards=Path("work/outer-sample") if live else P
    rows=[]
    def score(kind,clock,d,targets):
        truth=replay(d,targets)
        opening,_,partner,j=truth["first"]
        calls=[]
        for role,t,ix in [("target",targets[j],j),("partner",partner,-1)]:
            prior=0
            for k,u,state in truth["states"]:
                now=state[ix][0]
                if now and not prior:
                    a=arrival(*snapshot(d,k),t)
                    if a is not None:calls.append((role,t,k,a))
                prior=now
        end=bytearray(d)
        n=len(home(end))
        need_roles={role for role,ix in [("partner",-1),("target",j)] if truth["states"][-1][2][ix][0]}
        check(len(calls)==len(need_roles) and {c[0] for c in calls}==need_roles)
        if not calls:return
        tr=home(end)
        for role,t,k,a in calls:
            read_at=n+a["arc"]
            check(read_at==k+a["ahead"] and tr[a["arc"]]==(*t,a["read"]))
            check(all(w[:3]!=t for w in tr[:a["arc"]]))
            rows.append(dict(kind=kind,event=clock,role=role,query=t,offset=k-opening,
                first=int(k==opening),arrival=int(clock)+read_at-opening,**a))
    for r,d in cases(folder):score("placement",r["switch_clock"],d,poses(r))
    for (r,d),g in zip(sources(live),read(guards/"guard-survival.csv"),strict=True):
        check(r["clock"]==g["clock"])
        score("outer",r["clock"],d,[literal_eval(g["tracked"])])
    for kind in ("placement","outer"):
        for role in ("target","partner"):
            group=[r for r in rows if r["kind"]==kind and r["role"]==role]
            print(kind,role,len(group),sum(r["first"] for r in group),sum(r["disjoint"] for r in group))
    dump(folder,"arrivals32",rows)

if __name__=="__main__":
    import sys
    main("--live" in sys.argv)
