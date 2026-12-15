"""Finite deadline by directed edge capacities for a turn-on-every-move walk.

A no-exit prefix omits the move to a new position. The terminal incoming edge
can occur once without a paired departure. In stage 2 omit that allowance
at sites from which exit cannot be immediate. All arithmetic is integral.
"""
from pathlib import Path
from returns import word,at,D,write
from collections import defaultdict
import sys

if not __debug__:
    raise SystemExit("Run with assertions enabled")

def shift(p,d):
    x,y=p
    dx,dy=D[d%4]
    return x+dx,y+dy

def bound(n,pt,grid,save=None):
    r,t,x,y,d=pt
    start=x,y
    g=grid.copy()
    g.setdefault(start,0)
    assert d%2==(x+y)%2
    turns=word(n)
    forced={}
    for v in range(n):
        for sign in (1,3):
            # Opposite to a turn by 'sign' in the clockwise labelling.
            forced[v,sign]=[j for j in range(n) if turns[(v+j)%n]==('L' if sign==1 else 'R')]
    counts={}
    edge={}
    adjacent=[]
    for p in sorted(g):
        a=sum(p)%2
        if any(shift(p,j) not in g for j in (a+1,a+3)):
            adjacent.append(p)
        for h in (a,a+2):
            if shift(p,h+2) not in g:edge[shift(p,h+2),p]=0
            if shift(p,h+1) not in g:edge[p,shift(p,h+1)]=0
    records=[]
    totals=[]
    passes=[]
    # Each quadrant processes sites in order of increasing distance from
    # the selected exterior, visiting both supplying neighbours first.
    orders=[]
    for sx,sy in ((1,1),(-1,-1),(1,-1),(-1,1)):
        order=[]
        for p in sorted(g,key=lambda p:(sx*p[0]+sy*p[1],p)):
            h=(0 if sy>0 else 2) if sum(p)%2==0 else (1 if sx>0 else 3)
            j=(3 if sx>0 else 1) if sum(p)%2==0 else (2 if sy>0 else 0)
            order.append((p,h,j,(shift(p,h+2),p),(p,shift(p,j)),(shift(p,h),p),(p,shift(p,j+2)),
                          int(p==start and d==h),int(p==start and d!=h),forced[g[p]%n,(j-h)%4]))
        orders.append(order)
    for stage,allowed in enumerate((set(g),set(adjacent)),1):
        for sweep in range(1000):
            before=len(records)
            for order in orders:
                for p,h,j,inc,out,other_i,other_o,u,v,op in order:
                    a=edge[inc]+u
                    b=edge[out]
                    whole,part=divmod(a+b,len(op))
                    m=n*whole+op[part]
                    got=False
                    if p not in counts or m<counts[p]:
                        counts[p]=m; got=True
                    for e,c in ((other_i,m-a-v+(p in allowed)),(other_o,m-b)):
                        assert c>=0
                        if e not in edge or c<edge[e]:
                            edge[e]=c; got=True
                    if got:records.append((stage,*p,h,j,a,b,m))
            if len(records)==before:break
        else:raise RuntimeError("capacity guard")
        assert counts.keys()==g.keys()
        totals.append(1+sum(counts.values()))
        passes.append(sweep)
    assert totals[1]<=totals[0]
    if save:
        write(save,'stage x y incoming_heading outgoing_heading selected_arrivals selected_departures reads',records)
    return (n,r,t,len(g),len(adjacent),*passes,len(records),*totals,t+totals[-1])

def verify(n,pt,grid,source):
    """Independent record replay, using edge directions instead of ordered pairs."""
    import csv
    old=set(grid)|{pt[2:4]}
    start=pt[2:]
    w=word(n)
    axes={p:((1,3) if sum(p)%2 else (0,2)) for p in old}
    facing={p:[(j+1)%4 for j in axes[p]] for p in old}
    def plus(z,i):
        return z[0]+(i==1)-(i==3),z[1]+(i==0)-(i==2)
    def before(z,i):return plus(z,(i+2)%4)
    edges={}
    reads={}
    totals=[]
    stage=1
    def finish():
        assert len(reads)==len(old)
        totals.append(1+sum(reads.values()))
    with source.open() as f:
        for row in list(csv.reader(f))[1:]:
            k,x,y,i,j,a,b,m=map(int,row)
            if k!=stage:
                assert (k,stage)==(2,1)
                finish()
                stage=k
            z=(x,y)
            assert i in axes[z] and j in facing[z]
            assert a==(edges[before(z,i),i] if before(z,i) in old else 0)+int((x,y,i)==start)
            assert b==(edges[z,j] if plus(z,j) in old else 0)
            same='L' if (i-j)%4==1 else 'R'
            v=grid.get(z,0)
            seq=(w[v%n:]+w[:v%n])
            u,s=divmod(m,n)
            assert seq[s]!=same
            assert n*u+s-u*seq.count(same)-seq[:s].count(same)==a+b
            reads[z]=min(reads.get(z,m),m)
            term=int(k==1 or any(plus(z,i0) not in old for i0 in facing[z]))
            i2=(i+2)%4
            j2=(j+2)%4
            for p,h,c in ((before(z,i2),i2,m-a-int((x,y,i2)==start)+term),(z,j2,m-b)):
                if p in old and plus(p,h) in old:
                    assert c>=0
                    edges[p,h]=min(edges.get((p,h),c),c)
    finish()
    return totals if len(totals)==2 else totals*2

def study(folder,dest,clocks):
    dest.mkdir()
    rows=[]
    for n,r in clocks:
        pt,g=at(folder,n,r)
        f=dest/f'n{n}-{r}.csv'
        row=bound(n,pt,g,f)
        assert tuple(verify(n,pt,g,f))==row[-3:-1]
        print(*row,sep=',',flush=True)
        rows.append(row)
    write(dest/'summary.csv','n rights t visited boundary passes1 passes2 updates general_extra boundary_extra absolute_limit',rows)

if __name__=='__main__':
    study(Path(sys.argv[1]),Path(sys.argv[2]),[(22,10**7),(23,10**7),(24,10**7),(23,180*10**9)])
