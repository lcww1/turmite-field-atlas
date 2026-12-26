"""Exact minimum number of mirrored site restorations for a single target.
The route uses only the upper half. Verify all selected edits and small
exhaustive cases on the full, uncompressed board. Python 3.10+.
"""
from collections import defaultdict,deque
from functools import lru_cache
from itertools import combinations
from seam41 import H,opposite,idx,step,cycle,need,Path,decompress
from struct import iter_unpack

def same_field(d):
    return all(d[j*132:(j+1)*132]==d[(151-j)*132:(152-j)*132]for j in range(76))

def trip(d):
    f=d.copy();p=H;sw=[];P=[]
    while True:
        if f[idx(p)] in (0,4):sw.append(len(P))
        P.append(p)
        p=step(f,p,True)
        if p==H:break
        need(len(P)<40128)
    return P,f,sw

def solve(edges,source,target):
    """Each edge is (destination, None or label). Dead ends are omitted."""
    back=defaultdict(list)
    for v,opts in edges.items():
        for u,j in opts:
            back[u].append((v,j))
    def distances(block=None):
        d={target:0};q=deque([target])
        while q:
            u=q.popleft()
            for v,j in back[u]:
                if j is not None and j==block:continue
                n=d[u]+int(j is not None)
                if v in d and d[v]<=n:continue
                d[v]=n
                (q.appendleft if j is None else q.append)(v)
        return d
    D=distances()
    if source not in D:return None
    cost=D[source]
    layers=[set() for _ in range(cost)]
    @lru_cache(None)
    def best(v):
        n=D[v]
        if n==0:return 1,()
        # Only one default edge. Each tight alternative drops one
        # distance level. Count a default cycle only once.
        visited=set();count=0;witness=None
        while v is not None and v not in visited:
            visited.add(v);new=None
            for u,j in edges[v]:
                if u not in D or D[u]+int(j is not None)!=n:continue
                if j is None:new=u;continue
                layers[cost-n].add(j)
                ways,tail=best(u)
                count+=ways
                if witness is None:witness=(j,)+tail
            v=new
        need(count>0)
        return count,witness
    count,witness=best(source)
    need(len(witness)==cost and len(set(witness))==cost)
    need(sum(map(len,layers))==len(set().union(*layers)))
    forced={next(iter(layer))for layer in layers if len(layer)==1}
    need((count==1)==(len(forced)==cost))
    # A member of every feasible set must occur in every minimum set.
    critical=set();penalties={}
    for j in sorted(forced):
        b=distances(j)
        if source not in b:critical.add(j)
        else:
            need(b[source]>cost)
            penalties[j]=b[source]-cost
    return dict(distance=cost,ways=count,solution=witness,forced=forced,critical=critical,
        penalties=penalties,layers=layers)

def routes(P,d,f,sw,target):
    i=len(P)//2-1
    tags={P[j][:2]:j for j in sw if j<i}
    need(len(tags)*2+2==len(sw))
    need({(x,-1-y)for x,y in tags}=={P[j][:2] for j in sw if j>i+1})
    need(len(set(P[j][:2]for j in sw))==len(sw))
    return from_tags(P,d,f,tags,target)
def from_tags(P,d,f,tags,target):
    vertices={H,target}
    for j in tags.values():vertices.update([P[j],opposite(P[j])])
    def next_node(p,g):
        p=step(g,p)
        steps=0
        while p[1]>=0 and p not in vertices:
            p=step(f,p);steps+=1;need(steps<40128)
        return p if p[1]>=0 else None
    edges={}
    for p in vertices:
        if p==target:continue
        j=tags.get(p[:2])
        choices=[(next_node(p,f),None)]
        if j is not None:choices.append((next_node(p,d),j))
        edges[p]=[(q,t)for q,t in choices if q is not None]
    return solve(edges,H,target)

def apply(P,d,f,subset):
    trial=f.copy()
    for j in subset:
        x,y,_=P[j]
        for w in (x,y,0),(x,-1-y,0):trial[idx(w)]=d[idx(w)]
    return trial

def brute(P,d,f,sw,target):
    k=[j for j in sw if j<len(P)//2-1]
    res=[];critical=set(k);feasible=0;minimum=None
    for n in range(len(k)+1):
        for subset in combinations(k,n):
            g=apply(P,d,f,subset)
            if target not in cycle(g):continue
            feasible+=1;critical.intersection_update(subset)
            if minimum is None:minimum=n
            if minimum==n:res.append(set(subset))
    return minimum,res,critical,feasible

def components(d,P,sw):
    # Only count old circuits touched by at least one physical switch.
    seen=set(P);num=1
    for j in sw:
        w=opposite(P[j])
        if w not in seen:
            L=cycle(d,w)
            need(not seen.intersection(L));seen.update(L);num+=1
    return num,len(seen)

def examine(d,limit=-1,parts=None):
    P,f,sw=trip(d) if parts is None else parts
    n=len(P);i=n//2-1
    need(n%8==4 and P[i][1]==0 and P[i+1][1:]==(-1,2))
    if not(i in sw and i+1 in sw):return None
    need(same_field(d) and same_field(f) and cycle(d)==P)
    A=P[i];a=opposite(A);k=len(sw)//2-1
    info=routes(P,d,f,sw,A)
    need(info is not None) # restoring all other pairs recovers the prefix
    m=info['distance']
    final=cycle(f)
    need((A in final)==(m==0))
    reached=cycle(apply(P,d,f,info['solution']))
    need(A in reached)
    old,poses=components(d,P,sw)
    # Independently predict whether the other upper heading is even feasible.
    b=opposite(P[i+1]);Q=cycle(d,a)
    need(a not in P and b not in P)
    paired=b in Q
    alt=routes(P,d,f,sw,a)
    need((alt is None)==paired)
    if paired:
        j=Q.index(b)
        # No internal departure of the b to a arc is on P.
        need(not ({q[:2] for q in Q[j+1:]} & {q[:2] for q in P}))
        need(a not in reached and a not in final)
    else:
        need(all(q[1]>=0 for q in Q))
        all_back=apply(P,d,f,[j for j in sw if j<i])
        L=cycle(all_back)
        need(L[:i+1]==P[:i+1] and L[i+1:i+1+len(Q)]==Q[1:]+[a])
        need(a in cycle(apply(P,d,f,alt['solution'])))
        need((a in final)==(alt['distance']==0))
    tested=hits=other_hits=0
    if k<=limit:
        cost,options,critical,hits=brute(P,d,f,sw,A)
        tested=1<<k
        need(cost==m and len(options)==info['ways'] and set(info['solution'])in options)
        need(critical==info['critical'] and set.intersection(*options)==info['forced'])
        need(set.union(*options)==set().union(*info['layers']))
        dist2,opt2,crit2,other_hits=brute(P,d,f,sw,a)
        if paired:need(not other_hits and not opt2 and dist2 is None)
        else:
            need(alt['distance']==dist2 and len(opt2)==alt['ways'])
            need(crit2==alt['critical'] and set.intersection(*opt2)==alt['forced'])
    row=dict(n=n,k=k,old=old,poses=poses,exit_x=A[0],exit_h=A[2],home=len(final),
        after=len(reached),distance=m,ways=info['ways'],critical=len(info['critical']),
        forced=len(info['forced']),alternatives=sum(map(len,info['layers'])),
        paired=int(paired),opp_distance=-1 if paired else alt['distance'],
        opp_ways=0 if paired else alt['ways'],opp_too=int(a in reached),
        tested=tested,feasible=hits,opp_feasible=other_hits)
    return row,info

def display(t,d,limit=9):
    row,q=examine(d,limit)
    print('Home clock',t,row)
    print('One solution',q['solution'],'unavoidable',sorted(q['critical']))
    print('Choices by distance level',[sorted(s)for s in q['layers']])
    return row,q

if __name__=='__main__':
    import rejoin42
    row,info=display(rejoin42.T,rejoin42.board())
    need(row['old']==26 and row['distance']==row['critical']==13 and
        row['ways']==1 and sorted(info['critical'])==rejoin42.REQUIRED)
    for t,d in iter_unpack('<Q20064s',decompress(Path(__file__).with_suffix('.gz').read_bytes())):
        display(t,bytearray(d))
