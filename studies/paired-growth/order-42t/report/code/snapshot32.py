"""Next membership change from one snapshot. No trial updates to the board."""
from links32 import check,opposite,initial,cycle,H

def advance(p,c):
    x,y,h=p
    j=(h+(3 if 1<=c<=4 else 1))%4
    return x+(j==1)-(j==3),y+(j==0)-(j==2),j

def next_change(d,p,t):
    # d and p refer to the instant just after the write we are testing.
    # Form only the home-to-query path or the detached query circuit.
    check(t!=H)
    ring=cycle(d,t)
    linked=H in ring
    cert=ring[ring.index(H):] if linked else ring
    protected=set(cert)
    exposed={opposite(z) for z in cert if opposite(z) not in protected}
    armed={q for q in exposed if initial(d,q) in (0,4)}
    seen=set()
    contacts=[]
    while p!=H:
        check(p not in seen and p not in protected and p!=t)
        seen.add(p)
        if p in exposed:
            contacts.append((len(seen),p,initial(d,p)))
        p=advance(p,initial(d,p))
    hits=[a for a in contacts if a[1] in armed]
    prediction=hits[0] if hits else ("","","")
    return dict(linked=int(linked),length=len(cert),exposed=len(exposed),
        armed=len(armed),remaining=len(seen),contacts=len(contacts),
        earliest=contacts[0][0] if contacts else "",delay=prediction[0],
        pose=prediction[1],digit=prediction[2])

def samples(data,targets,first,states):
    # Observation supplies the instants to inspect, never the next change.
    opening,port,partner,j=first
    queries=(("partner",partner,-1),("target",targets[j],j))
    rows=[]
    for role,t,idx in queries:
        d=bytearray(data)
        log=[]
        for k,u,status in states:
            bit=status[idx][0]
            if not log or bit!=log[-1][2]:log.append((k,u,bit))
        p=H
        offset=0
        for n,(k,u,bit) in enumerate(log):
            while offset<=k:
                x,y,h=p
                a=132*(y+76)+x+55
                c=initial(d,p)
                check(-55<=x<=76 and -76<=y<=75 and c==d[a])
                d[a]=(c+1)%10
                if offset==k:check(u==p)
                p=advance(p,c)
                offset+=1
            result=next_change(d,p,t)
            check(bit==result["linked"])
            if n+1<len(log):
                v,q,_=log[n+1]
                check(result["delay"]==v-k and result["pose"]==q)
            else:check(result["delay"]=="")
            rows.append(dict(role=role,query=t,ordinal=n,offset=k-opening,**result))
    return rows
