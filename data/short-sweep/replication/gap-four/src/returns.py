"""Central return diagnostic. Basic moves and range checks from archived raw fields."""
import csv
from collections import Counter
from itertools import accumulate
from pathlib import Path
from bisect import bisect_right
import sys

if not __debug__:
    raise SystemExit("Run with assertions enabled")

C=((0,0),(-1,0),(-1,-1),(0,-1))
D=((0,1),(1,0),(0,-1),(-1,0))

def word(n):
    return 'LR'+'L'*(n-4)+'RL'

def states(file):
    with file.open() as f:
        while s:=f.readline():
            r,t,x,y,d,area=map(int,s.split())
            g={}
            for i in range(area):
                xx,yy,c=map(int,f.readline().split())
                assert c>0 and (xx,yy) not in g
                g[xx,yy]=c
            assert sum(g.values())==t
            assert (x+y-t)%2==0 and d==(2*r-t)%4
            yield (r,t,x,y,d),g

def at(folder,n,rights):
    return next((pt,g) for pt,g in states(folder/f'n{n}.state') if pt[0]==rights)

def write(path,header,rows):
    with path.open('w',newline="") as f:
        w=csv.writer(f,lineterminator='\n')
        w.writerow(header.split())
        w.writerows(rows)

def trajectory(n,pt,g,count):
    """Record every visit to the four corners. Stop exactly at the requested return."""
    r,t,x,y,d=pt
    turns=word(n)
    central=[]
    starts=[]
    for _ in range(10000000):
        v=g.get((x,y),0)
        if x==y==d==0:
            starts.append((len(central),t,r,*(g[z] for z in C)))
        turn=turns[v%n]
        if starts and (x,y) in C:
            z=C.index((x,y))
            assert d==(-z)%4 or d==(2-z)%4
            central.append((t,z,d==(-z)%4,v,turn))
        if len(starts)==count+1:
            assert sum(g.values())==t
            return central, starts
        g[x,y]=v+1
        d=(d+1 if turn=='R' else d-1)%4
        x,y=x+D[d][0],y+D[d][1]
        t+=1
        r+=turn=='R'
    raise RuntimeError("return guard")

def parts(n,central):
    """Split between successive arrivals along the four directed inner edges."""
    i=0
    while i+1<len(central):
        t,z,inner,v,turn=central[i]
        assert inner
        j=i+1
        while not central[j][2]:
            j+=1
        end,w,_,_,_=central[j]
        extra=[0]*4
        if turn=='L':
            assert (j-i,end-t,(w-z)%4)==(1,1,1)
            mode='plain'
        else:
            assert j>=i+2 and central[j-1][-1]=='R'
            assert w==(central[j-1][1]+1)%4
            for k in range(i+1,j-1):
                assert central[k][-1]=='L'
            if w!=(z+1)%4:
                mode='reroute'
            elif v%n!=n-2:
                assert v%n==1 and sum(a[1]==z for a in central[i:j])==n-2
                mode='long'
            else:
                assert [a[3]%n for a in central[i:j] if a[1]==z]==[n-2,n-1,0,1]
                for k in range(i+1,j-1):
                    a=central[k][1]
                    extra[a]+=int(a!=z)
                mode='contact' if sum(extra) else 'short'
        yield i,j,mode,extra
        i=j

def analyse(n,pt,g,count,dest,details=False):
    central,starts=trajectory(n,pt,g,count)
    assert central[-1][1:3]==(0,True)
    N=n-3
    ts=Counter()
    hazards=[]
    aux=[[0,0,0,0,0] for _ in range(count+1)]
    ix=0
    failure=None
    for i,j,mode,extra in parts(n,central):
        ts[mode]+=1
        while i>=starts[ix+1][0]:
            ix+=1
        assert starts[ix][0]<=i<j<=starts[ix+1][0]
        aux[ix][0]+=int(mode in ('reroute','long'))
        for z,v in enumerate(extra):
            aux[ix][1+z]+=v
        if mode in ('contact','reroute','long') and len(hazards)<64:
            hazards.append((ix,i,j,mode))
        if mode=='contact' and failure is None and central[i][3]%n==n-2:
            failure=ix,i,j
    prefix=[list(accumulate(a,initial=0)) for a in zip(*aux)]
    metrics=Counter()
    examples={}
    for a in range(len(starts)-N):
        b=a+N
        delta=[v-u for u,v in zip(starts[a][3:],starts[b][3:])]
        perfect=delta==[n]*4
        whole=starts[b][1]-starts[a][1]==4*n+36 and starts[b][2]-starts[a][2]==8 and perfect
        metrics['total']+=1
        metrics['perfect']+=perfect
        metrics['duration_and_central']+=whole
        bad,*contacts=[p[b]-p[a] for p in prefix]
        q=[v%n-2 for v in starts[a][3:]]
        if min(q)<0 or max(q)>=N:
            case='initial_phase'
        elif bad:
            case='change'
        else:
            case='corrected' if sum(contacts)>0 else 'clean'
            expected=[N+m+3*((s+N+m)//N) for s,m in zip(q,contacts)]
            assert delta==expected
            assert perfect==(case=='clean')
            metrics['law']+=1
        metrics[case]+=1
        if not perfect:
            examples.setdefault('first_miss',(a,b,case,bad,q,contacts,delta))
        examples.setdefault(case,(a,b,case,bad,q,contacts,delta))
    assert metrics['total']==count+1-N
    assert metrics['total']==sum(metrics[k]for k in ('initial_phase','change','corrected','clean'))
    assert ts.total()==sum(v[2] for v in central)-1
    if details:
        stem=f'n{n}-{pt[0]}'
        write(dest/(stem+'-returns.csv'),'return_index t rights NE NW SW SE',
            ((i,*s[1:]) for i,s in enumerate(starts[:257])))
        write(dest/(stem+'-contacts.csv'),'return_index kind t corner incoming raw old turn',
            ((rank,mode,t,z,('inner' if inner else 'outer'),v,v%n,h)
            for rank,i,j,mode in hazards for t,z,inner,v,h in central[i:j+1]))
        write(dest/(stem+'-examples.csv'),'diagnostic i j t_start t_end case nonlocal_branches q0 q1 q2 q3 extra0 extra1 extra2 extra3 gain0 gain1 gain2 gain3',
            ((kind,a,b,starts[a][1],starts[b][1],case,bad,*q,*contacts,*delta)
             for kind,(a,b,case,bad,q,contacts,delta) in examples.items()))
        # Full unreduced counts at the first recorded return and the first contact,
        # plus the first window failing the uncorrected law.
        moments={starts[0][1],starts[256][1]}
        if failure is not None:
            _,i,j=failure
            moments.update(k[0] for k in central[i:j+1])
        if 'first_miss' in examples:
            a,b,*_=examples['first_miss']
            moments.update([starts[a][1],starts[b][1]])
        return ts,metrics,starts[0][1],starts[-1][1],moments
    return ts,metrics,starts[0][1],starts[-1][1],set()

def snapshots(n,pt,grid,moments):
    g=grid.copy()
    r,t,x,y,h=pt
    turns=word(n)
    for tick in range(t,max(moments)+1):
        if tick in moments:
            for u,v in sorted(g):
                yield tick,x,y,h,u,v,g[u,v]
        c=g.get((x,y),0)
        g[x,y]=c+1
        h=(h+(1 if turns[c%n]=='R' else -1))%4
        x+=D[h][0]
        y+=D[h][1]

def study(folder,dest):
    dest.mkdir()
    table=[]
    for n,r in ((22,10**7),(23,10**7),(24,10**7),(23,180*10**9)):
        pt,g=at(folder,n,r)
        ts,metrics,start,stop,moments=analyse(n,pt,g.copy(),100000,dest,True)
        write(dest/f'n{n}-{r}-fields.csv','t x y heading cell_x cell_y raw',snapshots(n,pt,g,moments))
        row=[n,r,start,stop,*(ts[q] for q in 'plain short contact long reroute'.split()),
             *(metrics[q] for q in 'total perfect duration_and_central law clean corrected initial_phase change'.split())]
        print(*row,sep=',',flush=True)
        table.append(row)
    write(dest/'summary.csv','n rights begin stop plain short contact long reroute windows four_gain_n duration_and_central covered_by_law clean corrected bad_phase branch_change',table)

if __name__=='__main__':
    study(Path(sys.argv[1]),Path(sys.argv[2]))
