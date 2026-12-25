"""Jump to just the writes which can toggle the query.
No closing board, recorded clock or observed membership is read by schedule().
This diagnostic was added while the 31–32 trillion interval was running."""
from links32 import route,cycle,compress,H,check
from decision32 import orbit
from collections import Counter

def plan(d,targets):
    order=route(d)
    if order is None:return None
    path,changes=order
    member={}
    if any(t in set(path) for t in targets):return None
    for j,t in enumerate(targets):
        for q in cycle(d,t):
            if q in member:return None
            member[q]=j
    for n,(k,u,v) in enumerate(changes):
        if v in member:
            return path,changes,n,member[v]
    return None

def schedule(d,targets):
    found=plan(d,targets)
    if found is None:return []
    path,changes,n,j=found
    start,u,v=changes[n]
    keep={H,v,targets[j]}
    for _,x,y in changes:keep.update((x,y))
    original={p:b for p,(b,_) in compress(d,keep).items()}
    pos={p:k for k,p in enumerate(path)}
    query=[]
    for role,t in (("partner",v),("target",targets[j])):
        f=original.copy()
        key={q:i for i,(_,x,y) in enumerate(changes) for q in (x,y)}
        check(len(key)==2*len(changes))
        applied=-1
        first=n
        history=[]
        while True:
            # Exchanges on distinct cells commute. Apply the entire interval
            # since the previous deciding write, without inspecting its states.
            for _,x,y in changes[applied+1:first+1]:f[x],f[y]=f[y],f[x]
            k,x,y=changes[first]
            arc=orbit(f,H)
            linked=t in arc
            check(linked==(len(history)%2==0))
            cert=arc[:arc.index(t)] if linked else orbit(f,t)
            check(H not in cert[1:] and pos.get(t,-1)<=k)
            # The retained sources of the certificate do not overlap any
            # physical departure still to occur.
            check(all(pos.get(q,-1)<=k for q in cert))
            history.append((k-start,x,int(linked),len(cert)))
            later=[key[q] for q in cert if key.get(q,-1)>first]
            if not later:break
            applied,first=first,min(later)
            check(changes[first][2] in cert)
        query.append(dict(role=role,first=start,query=str(t),toggles=len(history)-1,
              fixed=history[-1][0],final=history[-1][2],history=str(history),
              after=len(changes)-n-1,skipped=len(changes)-n-len(history),
              remaining=len(path)-1-start,lead=len(path)-1-start-history[-1][0]))
    return query

