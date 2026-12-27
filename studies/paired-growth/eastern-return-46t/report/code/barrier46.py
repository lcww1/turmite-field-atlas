"""Paired comparisons at the closing home. Costs live on a frozen graph."""
from test46 import *
from heapq import heappush,heappop
from functools import lru_cache
from collections import Counter,defaultdict
INF=1<<30
EXIT=4*20064
PRICE=(1,4,3,2,1,6,5,4,3,2)
def key(p):return idx(p)*4+p[2]
def unpack(i):
    j,h=divmod(i,4)
    return j%132-55,j//132-76,h
@lru_cache(None)
def neighbors():
    def turn(i,a):
        x,y,h=unpack(i)
        h=(h+a)%4;x+=D[h][0];y+=D[h][1]
        if not (-55<=x<=76 and -76<=y<=75):return EXIT
        return key((x,y,h))
    return [(turn(i,-1),turn(i,1))for i in range(EXIT)]
def costs(d,targets,weighted,cert=False):
    """Distances to the old circuit and the first departure from the rectangle.
    Edge weights are per departure. No coupling of alternative turns."""
    arcs=neighbors();source=key(H)
    best=[INF]*(EXIT+1);best[source]=0
    back=[-1]*(EXIT+1)
    todo=[(0,source)]
    while todo:
        n,i=heappop(todo)
        if best[i]!=n or i==EXIT:continue
        c=d[i>>2];a,b=arcs[i]
        if not 1<=c<=4:a,b=b,a
        if n<best[a]:
            best[a]=n;back[a]=i;heappush(todo,(n,a))
        m=n+(PRICE[c] if weighted else 1)
        if m<best[b]:
            best[b]=m;back[b]=i;heappush(todo,(m,b))
    end=min(map(key,targets),key=best.__getitem__)
    check(best[end]<INF and best[EXIT]<INF)
    if cert:
        # A path of the stated price proves the upper bound. Edge inequalities
        # from the source prove the lower bound, including for the exit sink.
        for i,(l,r)in enumerate(arcs):
            if best[i]==INF:continue
            c=d[i//4];v=PRICE[c]if weighted else 1
            check(best[l]<=best[i]+(0 if 1<=c<=4 else v))
            check(best[r]<=best[i]+(v if 1<=c<=4 else 0))
        for vertex in (end,EXIT):
            seen=set();price=0;i=vertex
            while i!=source:
                check(i not in seen and back[i]>=0)
                seen.add(i);a=back[i];p=unpack(a);x,y,h=step(d,p)
                nxt=key((x,y,h))if -55<=x<=76 and -76<=y<=75 else EXIT
                if nxt!=i:price+=PRICE[d[idx(p)]]if weighted else 1
                i=a
            check(price==best[vertex])
    return best[end],best[EXIT]

def controls(event):
    r,d,b,old,new,f,end=event
    p=r['pose'];z=r['cut'];q=opposite(p)
    g=f.copy()
    for v in (p,z):g[idx(v)]=d[idx(v)]
    record=dict(home=r['home'],opening=r['opening'],tail=end,pose=p,cut=z,
        original=len(old),added=r['added'],closing=len(ring(f,q)),control=len(ring(g,q)))
    if not r['joint']:reason='split'
    elif ring(f,q)!=new:reason='changed by home'
    elif ring(g,q)!=old:reason='not restored'
    elif not set(old)<=set(new):reason='lost original'
    else:reason='kept'
    record['status']=reason
    return record,g

def certificate(old,new,f,g,p,z):
    # The graph is restricted to reachable heading parity plus the exit sink.
    # At any site is a pair of headings. A legal target has at most one
    # incoming free edge: its heading forces a unique preceding site, where
    # the turn is a permutation. Verify that predecessor belongs to the old loop.
    def legal(v):
        x,y,h=v
        return 0<=h<4 and (x+y-h)%2==0
    def pred(v,d):
        x,y,h=v;a=x-D[h][0];b=y-D[h][1]
        c=d[idx((a,b,h))]
        return a,b,(h+(1 if 1<=c<=4 else -1))%4
    S=set(new);T=set(old)
    check(T<=S and T and H not in S and len(S)==len(new) and len(T)==len(old))
    for v in T:check(legal(v) and pred(v,g)in T and step(g,pred(v,g))==v)
    check(all(legal(v)and step(f,v)==w for v,w in zip(new,new[1:]+new[:1])))
    # Unmodified digits give identical ordinary edges, alternative edges
    # and visit prices. Check every legal departure at the two edited sites.
    check({i for i,(x,y)in enumerate(zip(f,g))if x!=y}<={idx(p),idx(z)})
    for v in (p,opposite(p),z,opposite(z)):
        check(legal(v))
        if v not in S:
            check(v==opposite(z) and step(f,opposite(v))in S)
            check(PRICE[f[idx(v)]]==PRICE[f[idx(z)]])
    return PRICE[f[idx(z)]]-1

def compare(examples,cert=True):
    rows=[];status=[];choices={}
    for event in examples:
        rec,g=controls(event)
        r,d,b,old,new,f,end=event
        status.append(rec)
        if rec['status']!='kept':continue
        p=r['pose'];z=r['cut'];inside=set(new);oldset=set(old)
        check(H not in inside and H not in oldset)
        check({p,opposite(p),z}<=inside and oldset<=inside)
        # The only altered departure outside the enlarged circuit can be
        # the opposite heading at the cutting site. Its other exit leads in.
        a=opposite(z)
        if a not in inside:check(step(f,z) in inside and step(f,z)!=step(f,a))
        row=dict(rec,limit=certificate(old,new,f,g,p,z))
        for mode,name in enumerate(['turns','visits']):
            oldcost=costs(g,old,mode,cert)
            newcost=costs(f,old,mode,cert)
            for k,tag in enumerate([name,'exit_'+name]):
                row[tag+'_control']=oldcost[k];row[tag+'_actual']=newcost[k]
                row[tag+'_change']=newcost[k]-oldcost[k]
        check(row['turns_change']<=0 and row['visits_change']<=PRICE[f[idx(z)]]-1)
        rows.append(row);choices[r['opening']]=(event,g)
    return status,rows,choices

def describe(status,rows):
    print('Matched controls',Counter(x['status']for x in status))
    if not rows:return []
    saved=[]
    for field in ('turns','visits','exit_turns','exit_visits'):
        groups=defaultdict(list)
        for x in rows:groups[x['home']].append(x[field+'_change'])
        delta=sum(groups.values(),[])
        sizes=Counter(delta)
        v=dict(cost=field,paired=len(rows),homes=len(groups),lower=sum(i<0 for i in delta),
               equal=sizes[0],higher=sum(i>0 for i in delta),minimum=min(delta),maximum=max(delta),
               total=sum(delta),trips_lower=sum(sum(g)<0 for g in groups.values()),
               trips_equal=sum(sum(g)==0 for g in groups.values()),trips_higher=sum(sum(g)>0 for g in groups.values()))
        saved.append(v)
        print(field,sorted(sizes.items()),'in',len(groups),'trips')
    return saved

def main(examples):
    status,rows,choices=compare(examples)
    summary=describe(status,rows)
    for f,data in [('eligibility',status),('paired',rows),('costs',summary)]:
        if data:save(f,list(data[0]),data)
    return choices

if __name__=='__main__':
    if '--live'in sys.argv:
        frames=[record for p in sorted(Path('work/span').glob('[0-9]*'))for record in iter_unpack('<QQ20064s',p.read_bytes())]
        status,rows,_=compare(observations(frames)[1],True);describe(status,rows)
    else:main(observations(stored())[1])
