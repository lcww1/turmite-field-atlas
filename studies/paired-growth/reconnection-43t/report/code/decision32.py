"""Robustness over all subsets of remaining exchanges.
Use the starting home board only. Never read the observed closing board."""
from collections import defaultdict,deque
from links32 import H,check,opposite,compress,route,predict,results

def rootset():
    parent={}
    def root(u):
        path=[]
        while u in parent:
            path.append(u)
            u=parent[u]
        for v in path:parent[v]=u
        return u
    def join(u,v):
        a,b=root(u),root(v)
        if a!=b:parent[b]=a
    return root,join

def apply(jumps,edges):
    f=jumps.copy()
    for k,u,v in edges:f[u],f[v]=f[v],f[u]
    return f

def cut(f,t):
    root,join=rootset()
    for u,v in f.items():
        # Remove both incoming arcs. Every completion has two ends.
        if v!=H and v!=t:join(u,v)
    check(root(H)!=root(t))
    return root,join

def orbit(f,start):
    u=start
    vs=[]
    while True:
        vs.append(u)
        u=f[u]
        if u==start:return vs
        check(len(vs)<=len(f))

def witness(f,t,remaining):
    # Split each cycle into maximal arcs delimited by the two queries.
    # Find a simple path in the graph of possible future exchanges.
    root,_=cut(f,t)
    edges=defaultdict(list)
    for e in remaining:
        k,u,v=e
        a,b=root(u),root(v)
        edges[a].append((b,e))
        edges[b].append((a,e))
    a,b=root(H),root(t)
    parent={a:None}
    todo=deque([a])
    while todo and b not in parent:
        p=todo.popleft()
        for q,e in edges[p]:
            if q not in parent:
                parent[q]=(p,e)
                todo.append(q)
    check(b in parent)
    path=[]
    while b!=a:
        b,e=parent[b]
        path.append(e)
    path.sort()
    # Verify this specific counterexample by actually taking just that subset.
    other=apply(f,path)
    check((t in orbit(other,H))!=(t in orbit(f,H)))
    return [k for k,u,v in path]

def first_fixed(f,t,actual,possible,begin):
    # Starting from the calculated final permutation is just an optimisation.
    # Once the sources are joined, exchanging their outgoing ends leaves the
    # undirected components unchanged. Reverse addition gives the threshold.
    root,join=cut(apply(f,actual),t)
    result=begin
    for k,u,v in reversed(possible):
        join(u,v)
        if root(H)==root(t):
            result=k
            break
    # Rebuild from the prediction at the proposed stopping point. No future
    # exchange needs to be applied to verify the positive certificate.
    g=apply(f,[e for e in actual if e[0]<=result])
    root,join=cut(g,t)
    for k,u,v in possible:
        if k>result:join(u,v)
    a=root(H)
    check(a!=root(t))
    label={p:root(p)==a for p in g}
    for u,v in g.items():
        if v not in (H,t):check(label[u]==label[v])
    for k,u,v in possible:
        if k>result:check(label[u]==label[v])
    answer=t in orbit(g,H)
    check(answer==next(label[u] for u,v in g.items() if v==t))
    alt=[]
    if result>begin:
        g=apply(f,[e for e in actual if e[0]<result])
        alt=witness(g,t,[e for e in possible if e[0]>=result])
    return result,answer,alt

def simple(f,t,remaining,begin):
    # Earliest intact connecting arc or untouched detached circuit.
    last={v:k for k,u,v in remaining}
    last.update({u:k for k,u,v in remaining})
    def good(k):
        a=orbit(f,H)
        def intact(xs):return all(last.get(p,begin)<=k for p in xs)
        if t in a:
            j=a.index(t)
            return intact(a[:j]) or intact(a[j:])
        return intact(a) or intact(orbit(f,t))
    f=f.copy()
    if good(begin):return begin
    # A simple certificate can first hold only at a scheduled switch.
    for k,u,v in remaining:
        f[u],f[v]=f[v],f[u]
        if good(k):return k
    raise ValueError("No closing certificate")

def analyse(d,targets):
    guess=predict(d,targets)
    if guess is None or guess["first"] is None:return []
    path,switches=route(d)
    begin,port,partner,i=guess["first"]
    future=[e for e in switches if e[0]>begin]
    arbitrary=[(k,u,opposite(u)) for k,u in enumerate(path) if k>begin]
    kept={H,partner,targets[i]}
    for _,u,v in switches+arbitrary:kept.update((u,v))
    f={u:v for u,(v,_) in compress(d,kept).items()}
    g=apply(f,[e for e in switches if e[0]<=begin])
    rows=[]
    for name,t,j in (("partner",partner,-1),("target",targets[i],i)):
        check(t!=H and t in orbit(g,H))
        a,linked,w=first_fixed(g,t,future,future,begin)
        b,linked2,z=first_fixed(g,t,future,arbitrary,begin)
        c=simple(g,t,future,begin)
        now=1
        last=begin
        for k,p,states in guess["states"]:
            if states[j][0]!=now:
                last=k
                now=states[j][0]
        check(last<=a<=b and a<=c and now==linked==linked2)
        rows.append(dict(role=name,query=str(t),port=str(port),offset=begin,
           after=len(path)-begin-1,final=now,last=last-begin,fixed=a-begin,
           any_read=b-begin,simple=c-begin,lead=len(path)-a-1,
           toggle_subset=str([k-begin for k in w]),any_toggle_subset=str([k-begin for k in z])))
    return rows
