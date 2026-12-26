"""Smallest sets of fixed turns that guarantee the two-gate truth table.
Only Python 3.10+ is required. The lower bound uses edits in the rectangle.
For the upper bound even the exterior is allowed to change (finite support).
"""
from gates36 import *
from itertools import combinations
D=tuple(range(-6,0)) # C, lower C, upper C, W, lower W, upper W
EXT=SIZE*4
INF=SIZE+1

def pieces(d):
    paths,_,owner=catalogue(d)
    outside={i for i,p in enumerate(paths) if any(cells(z)==-1 for z in p)}
    for z,start in ((C,-6),(W,-3)):
        need(owner[z] not in outside)
        label=start
        for p in loop(d,z):
            if cells(p) in G:
                label+=1
                need(cells(p)==(L if label==start+1 else U))
            owner[p]=label
        need(label==start+2)
    links={}
    for k in range(SIZE):
        if k in G:continue
        x,y=loc(k);h=(x+y)%2
        l,r=owner[x,y,h],owner[x,y,h+2]
        if l!=r:links[k]=tuple(sorted((l,r)))
    return links,outside

def edges(links,outside,locked,free):
    # A finite-capacity edge costs one pinned turn. Infinite edges are
    # unpinnable. Outside the box, joining every possible excursion is safe.
    result=defaultdict(list)
    for j,v in links.items():
        if j not in locked:result[v].append(j)
    for i in sorted(outside):result[i,EXT].append(-1)
    return {k:(INF if any(x in free or x==-1 for x in vs) else len(vs),vs)
                for k,vs in result.items()}
def parts(E):
    # Direct terminal contacts, then components with disjoint edge sets.
    direct=set(); adj=defaultdict(set)
    for (i,j),(w,ks) in E.items():
        if j<0:need(w<INF);direct.update(ks);continue
        adj[i].add(j);adj[j].add(i)
    seen=set();out=[]
    for i in sorted(adj):
        if i<0 or i in seen:continue
        nodes=[i];seen.add(i);q=set();g={}
        for x in nodes:
            for y in sorted(adj[x]):
                e=min(x,y),max(x,y);g[e]=E[e]
                if y<0:q.add(y)
                elif y not in seen:seen.add(y);nodes.append(y)
        if len(q)>1:out.append((sorted(q),g))
    return direct,out

def isolate(g,t,s):
    # Undirected flow by augmenting paths, followed by a cut of the same
    # weight. The complement of reverse reachability is a maximal source side.
    res=defaultdict(dict)
    for (i,j),(c,_)in g.items():res[i][j]=res[j][i]=c
    sink=EXT+1
    for i in t:
        if i!=s:res[i][sink]=res[sink][i]=INF
    total=0
    while True:
        seen={sink:None};todo=[sink]
        for i in todo:
            for j in res[i]:
                if j not in seen and res[j][i]:
                    seen[j]=i;todo.append(j)
            if s in seen:break
        if s not in seen:break
        route=[];p=s
        while p!=sink:
            q=seen[p];route.append((p,q));p=q
        z=min(res[i][j] for i,j in route)
        for i,j in route:res[i][j]-=z;res[j][i]+=z
        total+=z
    A=set(res)-seen.keys()
    need(A.intersection(t)=={s} and total<INF)
    need(total==sum(c for (i,j),(c,ks) in g.items()if(i in A)!=(j in A)))
    # Independently verify capacities, flow conservation and source value.
    bal=Counter()
    for (i,j),(c,_) in g.items():
        f=c-res[i][j];need(abs(f)<=c and res[j][i]==c+f)
        bal[i]+=f;bal[j]-=f
    need(bal[s]==total and all(v==0 if i not in t else v<=0 or i==s for i,v in bal.items()))
    return total,A

def lower(E):
    pins,P=parts(E);rows=[];bound=len(pins)
    for t,g in P:
        aux={i for e in g for i in e if i>=0}
        if len(aux)==1:
            w=[c for c,_ in g.values()]
            value=sum(w)-max(w)
            tag='star'
        else:
            w=[isolate(g,t,i)[0]for i in t]
            value=(sum(w)+1)//2
            tag='flows'
        rows.append(dict(terminals=t,rule=tag,weights=w,bound=value))
        bound+=value
    return dict(direct=len(pins),parts=rows,minimum=bound)

def upper(E):
    # Find a concrete cut. Optimality is certified independently by lower().
    chosen,P=parts(E)
    for t,g in P:
        while True:
            for i in t:
                _,A=isolate(g,t,i)
                if len(A)>1:break
            else:break
            m={}
            for (x,y),(v,ks) in g.items():
                p=i if x in A else x;q=i if y in A else y
                if p==q:continue
                key=min(p,q),max(p,q);w,old=m.get(key,(0,[]))
                m[key]=(min(v+w,INF),old+ks)
            g=m
        for e in list(g):
            if max(e)<0:
                c,vs=g.pop(e);need(c<INF);chosen.update(vs)
        if g:
            need(len({j for e in g for j in e if j>=0})==1)
            keep=max(g,key=lambda e:g[e][0])
            for e,(w,vs)in g.items():
                if e!=keep:need(w<INF);chosen.update(vs)
    return chosen

def separated(links,outside,fixed):
    adj=defaultdict(list)
    for k,(i,j)in links.items():
        if k not in fixed:
            adj[i].append((j,k));adj[j].append((i,k))
    for x in outside:adj[x].append((EXT,-1));adj[EXT].append((x,-1))
    for start in D:
        found={start:None};queue=[start]
        for i in queue:
            for j,k in adj[i]:
                if j in found:continue
                found[j]=(i,k);queue.append(j)
                if j<0:
                    p=j;ks=[]
                    while p!=start:
                        p,k=found[p];ks.append(k)
                    return start,j,ks
    return None

MARKS=(C,(45,-2,1),(45,1,0),W,(45,-2,3),(45,1,2))
NEXT=(1,2,0,4,5,3)
def direct_check(d,fixed):
    # Work on legal poses instead of the contracted graph. Propagate each
    # mark's label backwards along *every* permitted incoming arc, stopping
    # at a marked pose. All outside excursions share a single vertex.
    outside=(0,0,9);goal={p:i for i,p in enumerate(MARKS)}
    want=defaultdict(list)
    def vertex(z):return z if cells(z)!=-1 else outside
    outputs=defaultdict(set)
    for k in range(SIZE):
        x,y=loc(k)
        for h in ((x+y)%2,(x+y)%2+2):
            p=x,y,h
            outputs[p].add(vertex(goto(d,p)))
            if k not in fixed and k not in G:outputs[p].add(vertex(goto(d,p,True)))
            if p not in goal:
                for dest in outputs[p]:want[dest].append(p)
            xx=x-(h==1)+(h==3);yy=y-(h==0)+(h==2)
            if cells((xx,yy,h))==-1:want[p].append(outside)
    todo=list(MARKS)
    for z in todo:
        for p in want[z]:
            if p in goal:need(goal[p]==goal[z])
            else:goal[p]=goal[z];todo.append(p)
    for i,p in enumerate(MARKS):
        need(all(goal[z]==NEXT[i]for z in outputs[p]))
    # Check the forward invariant used in Lean. Any components that cannot
    # reach a mark must admit the same default colour throughout.
    for z,ps in want.items():
        for p in ps:need(goal.get(z,-1)==goal.get(p,-1))
    return [sum(j==i for z,j in goal.items()if z!=outside)for i in range(6)]

def transposed(d,ks,start,end):
    v=switch(d,ks);order=list(NEXT)
    j,k=start+6,end+6;order[j],order[k]=order[k],order[j]
    for i,p in enumerate(MARKS):
        z=goto(v,p);m=1
        while z not in MARKS:
            z=goto(v,z);m+=1;need(m<85000)
        need(z==MARKS[order[i]])


def falsify(d,ks):
    need(-1 not in ks)
    alt=switch(d,ks)
    for mark in (set(),{U},{L},G):
        v=switch(alt,mark)
        if (W in loop(v,C))!=(len(mark)==1):return ''.join(RIGHT[v[j]]for j in (U,L))
    raise ValueError('no failing gate setting')

def solve(a,b,path):
    d=bytearray(j%10 for j in b)
    need(all(RIGHT[d[j]]=='L'for j in G))
    links,outside=pieces(d)
    eligible=freedom(a,b)[0]
    locked={j for j in range(SIZE)if a[j]<b[j]}-eligible if path else set()
    free=(eligible-G) if path else set()
    bound=lower(edges(links,set(),locked,free))
    pins=upper(edges(links,outside,locked,free))
    need(len(pins)==bound['minimum'] and not pins&(G|locked|free))
    need(separated(links,outside,locked|pins)is None)
    # Each omission yields a concrete violating field in the original box.
    counter=[]
    for j in sorted(pins):
        start,end,sw=separated(links,set(),locked|(pins-{j}))
        need(j in sw and not set(sw)&locked)
        transposed(d,sw,start,end)
        mode=falsify(d,sw)
        counter.append(dict(omit=j,arcs=[start,end],switch=sw,mode=mode))
    bound.update(label_sizes=direct_check(d,locked|pins),exterior_free=True,locked=len(locked),pins=sorted(pins),
                 one_omitted=counter)
    return bound
def simple(a,b):
    d=bytearray(j%10 for j in b)
    flex=freedom(a,b)[0]-G
    on=switch(d,G)
    S,T=closed(d,C,flex),closed(on,W,flex)
    anchors=set()
    for v,Y in ((d,S),(on,T)):
        for z in Y:
            if goto(v,z,True)not in Y:anchors.add(cells(z))
    for p in seal(d,flex)['paths']:
        start=p['port']if p['forward']else p['target']
        anchors.update(cells(z) for z in loop(d,start)[:p['distance']])
    anchors-=G
    need(-1 not in anchors and not anchors&flex and len(anchors)==804)
    cert=seal(d,set(range(SIZE))-G-anchors)
    need(cert['xor']==1 and cert['off_c']==16 and cert['on_w']==828)
    return dict(pins=sorted(anchors),certificate=cert)
def stability(b,z,pins):
    return dict(size=len(pins),read=sum(b[i]!=z[i] for i in pins),
                switched_during=sum(z[i]-b[i]>=cost(b[i]%10)for i in pins),
                different_at_end=sum(RIGHT[b[i]%10]!=RIGHT[z[i]%10] for i in pins))

if __name__=='__main__':
    a,b=map(loadInterval,(34,35))
    for path in (False,True):
        r=solve(a,b,path)
        print('path fixed',path,r['minimum'],r['parts'],flush=True)
