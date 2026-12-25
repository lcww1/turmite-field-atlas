"""Conditional forecast using only the digits at the starting home and query poses.
No observed port, trip length, intermediate state, ending state or labels as inputs.
In every prediction a jump retains its original length after swapping arcs."""
from collections import Counter
H=(0,0,0)
def check(x):
    if not x:raise ValueError("Invalid routing or parity")

def opposite(p):
    return p[0],p[1],p[2]^2

def initial(d,p):
    x,y,_=p
    return d[132*(y+76)+x+55] if -55<=x<=76 and -76<=y<=75 else 0

def cost(c):
    return 1 if c==0 else 5-c if c<=4 else 11-c

def cycle(d,p):
    start=p
    vs=[]
    while True:
        check(len(vs)<90000)
        vs.append(p)
        x,y,h=p
        h=(h+(3 if 1<=initial(d,p)<=4 else 1))%4
        p=x+(h==1)-(h==3),y+(h==0)-(h==2),h
        if p==start:return vs

def route(d):
    path=cycle(d,H)
    count=Counter()
    switches=[]
    for k,p in enumerate(path):
        x=p[:2]
        count[x]+=1
        n=cost(initial(d,p))
        if count[x]>n:return None
        if count[x]==n:switches.append((k,p,opposite(p)))
    return path,switches

def compress(d,keep):
    # All and only original cycles touched by a retained heading are needed.
    jumps={}
    pending=set(keep)
    while pending:
        vs=cycle(d,next(iter(pending)))
        retained=[(i,p) for i,p in enumerate(vs) if p in keep]
        for (i,p),(j,q) in zip(retained,retained[1:]+retained[:1]):
            pending.remove(p)
            jumps[p]=(q,(j-i)%len(vs) or len(vs))
    return jumps

def trace(jumps,queries):
    info={}
    for p in (H,*queries):
        if p in info:continue
        q=p
        total=0
        nodes=[]
        while True:
            nodes.append(q)
            q,n=jumps[q]
            total+=n
            if q==p:break
            check(len(nodes)<=len(jumps))
        for v in nodes:info[v]=(int(p==H),total)
    return tuple(info[p] for p in queries)

def predict(d,targets):
    made=route(d)
    if made is None:return None
    path,events=made
    keep={H,*targets}
    for k,p,q in events:
        keep.update((p,q))
    jumps=compress(d,keep)
    start=trace(jumps,targets)
    first=None
    out=[]
    for k,p,q in events:
        jumps[p],jumps[q]=jumps[q],jumps[p]
        if first is None:
            now=trace(jumps,targets)
            joined=[i for i,x in enumerate(now) if x[0] and not start[i][0]]
            if not joined:continue
            first=(k,p,q,joined[0])
        out.append((k,p,trace(jumps,(*targets,first[2]))))
    return dict(length=len(path),retained=len(jumps),swaps=len(events),first=first,
                start=start,states=out)

def results(guess,i):
    # Offsets are relative to the first join, immediately after that write.
    begin=guess["first"][0]
    changes=[(k-begin,p,a[i][0],a[i][1]) for k,p,a in guess["states"]]
    check(changes[0][2]==1)
    first=next((r for r in changes if not r[2]),None)
    reconnect=next((r[0] for r in changes if first and r[0]>first[0] and r[2]),None)
    return dict(loss=first[0] if first else "",at=str(first[1]) if first else "",
                size=first[3] if first else "",back=reconnect if reconnect is not None else "",
                final=changes[-1][2],closing_size=changes[-1][3])

