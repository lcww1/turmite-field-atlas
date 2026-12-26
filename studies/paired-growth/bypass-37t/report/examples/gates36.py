"""Check the two-gate certificate. A site is editable here only if it
was used during the interval, except in the stated bypass experiment."""
from ports36 import *
from math import prod
from collections import deque
from gzip import decompress
from itertools import combinations
R=Path(__file__).resolve().parent
U=ix(45,1);L=ix(45,-2);G={U,L}
def cells(z):
    x,y,_=z
    return ix(x,y) if -55<=x<=76 and -76<=y<=75 else -1
def switch(d,ks):
    v=bytearray(d)
    for k in ks:v[k]=int(RIGHT[d[k]]=='R')
    return v
def goto(v,p,alt=False):
    k=cells(p);c=v[k]if k!=-1 else 0
    return step(p,int(RIGHT[c]=='R') if alt else c)
def loop(v,z):
    path=[];p=z
    while True:
        need(len(path)<85000);path.append(p)
        p=goto(v,p)
        if p==z:return path
def closed(v,p,free):
    seen={p};queue=deque([p])
    while queue:
        z=queue.popleft()
        for alt in range(1+int(cells(z)in free)):
            w=goto(v,z,alt)
            if w not in seen:seen.add(w);queue.append(w)
        need(len(seen)<85000)
    need(all(goto(v,z)in seen and (cells(z)not in free or goto(v,z,True)in seen) for z in seen))
    return seen
def seal(d,free):
    # Hold both gate turns left, then both right. All other free cells
    # may take either turn, independently, even at both opposite headings.
    off=bytearray(d);off[U]=off[L]=1
    on=switch(off,G)
    S=closed(off,C,free);T=closed(on,W,free)
    data=dict(off_c=len(S),off_excludes=int(W not in S),on_w=len(T),on_excludes=int(C not in T))
    paths=[]
    for k in (U,L):
        x,y=loc(k);h=(x+y)%2
        pa=(x,y,h);pb=(x,y,h+2)
        if pa not in S:pa,pb=pb,pa
        for port,z in ((pa,C),(pb,W)):
            a=loop(off,z)
            options=[]
            if port in a:
                i=a.index(port)
                for direct,seq in [(True,a[i:]),(False,a[:i])]:
                    if all(cells(p)not in free for p in seq):
                        options.append(dict(port=port,target=z,forward=direct,distance=len(seq)))
            if options:paths.append(min(options,key=lambda v:v['distance']))
    data.update(paths=paths,xor=int(len(paths)==4 and W not in S and C not in T))
    return data
def shortest(d,enabled):
    # Cost 0 for existing arcs and 1 for each enabled contact between
    # different cycles. A shortest simple path uses distinct contacts.
    paths,contacts,owner=catalogue(d)
    graph=defaultdict(list)
    for (i,j),arcs in contacts.items():
        possible=[k for k,u,v in arcs if k in enabled]
        if possible:
            k=min(possible);graph[i].append((j,k));graph[j].append((i,k))
    p,q=owner[C],owner[W]
    prev={p:None};queue=deque([p])
    while queue:
        i=queue.popleft()
        for j,k in sorted(graph[i]):
            if j not in prev:prev[j]=(i,k);queue.append(j)
    sites=[]
    if q in prev:
        h=q
        while h!=p:
            h,k=prev[h];sites.append(k)
        sites.reverse()
        circ=loop(switch(d,sites),C);need(W in circ)
    else:
        circ=[];need(W not in closed(d,C,enabled))
    return dict(components_reached=len(prev),distance=len(sites)if circ else None,
                example=[loc(k)for k in sites],length=len(circ)or None)
def report(a,b):
    d=bytearray(n%10 for n in b);eligible,wide,rows=freedom(a,b)
    used={j for j,(u,v) in enumerate(zip(a,b)) if u<v}
    free=eligible-G
    factors=Counter(criterion(a[i]%10,b[i]-a[i]) for i in used)
    total=prod(k**n for k,n in factors.items())
    only=seal(d,free)
    joined=Counter();branches=[];values=[]
    for k in (U,L):
        n=b[k]-a[k]
        opts=options(a[k]%10,n) if n else [a[k]%10]
        values.append(opts)
    for hi,lo in product(*values):
        field=d.copy();field[U]=(hi+b[U]-a[U])%10;field[L]=(lo+b[L]-a[L])%10
        left=loop(field,C);right=loop(field,W)
        ok=W in left
        need(ok==(C in right))
        turns=RIGHT[field[U]]+RIGHT[field[L]]
        if only['xor']:need(ok==(turns[0]!=turns[1]))
        joined[turns]+=1
        branches.append([hi,lo,turns,int(ok),len(left),len(right)])
    denom=sum(joined.values());num=sum(count for mode,count in joined.items()if mode[0]!=mode[1])
    need(total%denom==0)
    skip=shortest(d,free);unrestricted=shortest(d,(wide-eligible)-G)
    return dict(used=len(used),editable=len(eligible),factors=dict(sorted(factors.items())),
          assignments=total,protected=only,gate_assignments=branches,
          counts=dict(sorted(joined.items())),connected=total//denom*num if only['xor'] else None,
          keep_gates=skip,untouched_only=unrestricted)
def loadInterval(t):
    raw=decompress((R/f'counts{t}.gz').read_bytes())
    need(len(raw)==SIZE*8)
    a=list(struct.unpack('<20064Q',raw));need(sum(a)==t*10**12)
    return a
def validate(r):
    k=r['protected']
    need((r['used'],r['editable'],k['xor'],k['off_c'],k['on_w'])==(5662,646,1,16,828))
    need(r['counts']=={'LL':1,'LR':4,'RL':4,'RR':16} and 25*r['connected']==8*r['assignments'])
    need(r['keep_gates']['distance'] is None and r['untouched_only']['distance']==2)
    need(len(str(r['assignments']))==419)
def main():
    testDigits()
    for t in (34,35):
        if not (R/f'counts{t+1}.gz').exists():break
        a,b=loadInterval(t),loadInterval(t+1)
        r=report(a,b)
        if t==34:validate(r)
        print(t,t+1,'used, editable, digits in count',r['used'],r['editable'],len(str(r['assignments'])))
        print('Certificate',r['protected'])
        print('Gate choices',r['counts'])
        print('Untouched only',r['untouched_only'])
if __name__=='__main__':main()
