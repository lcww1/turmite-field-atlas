"""Check exact clocks, previous square entrances, independent prefixes and the long continuation."""
from pathlib import Path
from bisect import bisect_right
from returns import states,D,word,write
from crossing import DATA,read
import csv
import hashlib

def canonical(g):
    return hashlib.sha256(''.join(f'{x},{y},{g[x,y]}\n'for x,y in sorted(g)).encode()).hexdigest()

def reverse(n,pt,g,t0):
    turns=word(n)
    r,t,x,y,d=pt
    assert t>=t0
    for _ in range(t-t0):
        x-=D[d][0]
        y-=D[d][1]
        v=g[x,y]-1
        if v:g[x,y]=v
        else:del g[x,y]
        right=turns[v%n]=='R'
        r-=right
        d=(d-(1 if right else -1))%4
    return r,t0,x,y,d

def box(g,x,y):
    points=set(g)|{(x,y)}
    X,Y=zip(*points)
    return len(points),min(X),max(X),min(Y),max(Y)

def check(base,dest):
    source=base/'centre'
    earlier={int(q['n']):q for q in read(DATA/'controls.csv')}
    records=[tuple(map(int,q.values())) for q in read(DATA/'n23.csv')]
    assert len(records)==180
    metrics=[]
    comparison=[]
    series=[]
    gaps=[]
    for n in (22,23,24):
        g0=source/f'n{n}'
        rows=[tuple(map(int,q[:11]))for q in csv.reader(g0.with_suffix('.checks').open())]
        visits=[tuple(map(int,q))for q in csv.reader(g0.with_suffix('.new').open())]
        assert visits[0]==(1,0,0,0,0,0)
        if visits[-1][0]<rows[-1][2]:
            r,t,a,x,y,h=rows[-1][:6]
            assert a==visits[-1][0]+1
            visits.append((a,t,r,x,y,h))
        assert visits[-1][0]==rows[-1][2]
        seen=set()
        times=[]
        for i,(a,t,r,x,y,d) in enumerate(visits,1):
            assert a==i and (x,y) not in seen
            assert not times or t>times[-1]
            assert (x+y)%2==t%2 and d==(2*r-t)%4
            times.append(t)
            seen.add((x,y))
        if n==23:
            write(dest/'discoveries.csv','visited t rights x y heading',visits)
            assert visits[1857][1]<=2*10**12
            if len(visits)>1858:assert visits[1858][1]>records[-1][1]
        mark=next(row[1] for row in rows if row[0]==10**7)
        j=bisect_right(times,mark)
        # The control windows end at the historical reference entrance.
        stop=int(earlier[n]['t']) if n!=23 else rows[-1][1]
        biggest=max((times[k]-times[k-1],k) for k in range(1,len(times)) if times[k]<=stop)
        hold,k=biggest
        gaps.append([n,mark,j,times[j],times[j]-mark,k,times[k-1],times[k],hold,
                     stop,bisect_right(times,stop),stop-times[bisect_right(times,stop)-1]])
        count=0
        prev=None
        for idx,(pt,g) in enumerate(states(g0.with_suffix('.state'))):
            count+=1
            r,t,x,y,d=pt
            a,l,k,b,u=box(g,x,y)
            assert rows[idx]==(r,t,a,x,y,d,l,k,b,u,g.get((0,0),0))
            assert sum((c//n)*2+(c%n>1)+(c%n>n-2) for c in g.values())==r
            assert abs(2*t-n*r)<=(n-4)*a
            assert sum(c for p,c in g.items() if sum(p)%2)==t//2
            assert bisect_right(times,t)==a
            assert set(g)|{(x,y)}=={z[3:5] for z in visits[:a]}
            if pt==prev:
                assert idx==len(rows)-1
                continue
            prev=pt
            if 10**9<=r<=180*10**9 and n==23 and r%10**9==0:
                assert records[r//10**9-1]==rows[idx][:10]
                comparison.append(rows[idx][:10])
            if r==10**7:
                path=base/'second'/f'n{n}.{t}'
                with path.open() as f:
                    assert tuple(map(int,f.readline().split()))==(t,x,y,d,l,k,b,u)
                    assert g=={(x0,y0):v for x0,y0,v in (map(int,s.split())for s in f)}
                metrics.append([n,'literal',r,t,x,y,d,a,canonical(g)])
            centre=[g.get(z,0)for z in ((0,0),(-1,0),(-1,-1),(0,-1))]
            series.append([n,r,t,a,x,y,d,l,k,b,u,*centre,2*t-n*r,canonical(g)])
        assert count==len(rows)
        metrics.append([n,'final',r,t,x,y,d,a,canonical(g)])
        if n in (22,24):
            ctrl=earlier[n]
            assert ctrl['word']==word(n)
            h=reverse(n,pt,g,int(ctrl['t']))
            rr,tt,x,y,d=h
            a,l,k,b,u=box(g,x,y)
            assert (a,x,y,d,l,k,b,u)==tuple(int(ctrl[key]) for key in 'A x y d west east south north'.split())
            assert sum(g.values())==tt and (x,y) not in g
            assert canonical(g)==ctrl['raw_sha256']
            metrics.append([n,'prior_entrance',rr,tt,x,y,d,a,canonical(g)])
        else:
            assert comparison==records
            assert rows[-1][0]>=180*10**9
            assert len(visits)>1858 or rows[-1][0]==500*10**9
    write(dest/'gaps.csv','n ten_million_rights visited next_t delay plateau_size last_t then_t largest_complete_gap horizon final_area open_delay',gaps)
    write(dest/'checkpoints.csv','n rights t visited x y h west east south north NE NW SW SE twice_clock_residual raw_sha256',series)
    write(dest/'validation.csv','n reference rights t x y heading visited raw_sha256',metrics)
    print('Earlier right-turn markers checked',len(comparison))
    return [r for r in series if r[0]==23][-1]
