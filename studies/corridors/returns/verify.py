"""Quick numerical audit from the record observations and compact replay logs."""
from collections import Counter, defaultdict
from pathlib import Path
import subprocess

here = Path(__file__).resolve().parent
prior = here.parent

def rows(name, base=here):
    raw = subprocess.check_output(['zstd', '-dcq', str(base / 'data' / (name + '.zst'))])
    return [tuple(map(int, l.split())) for l in raw.splitlines()]

def census(k):
    rec = {}
    for t,d,n,z,r,*_ in rows('views' if k == 7 else 'sixteen', prior):
        rec[(5-d)%4 if k == 16 else d,n] = t,z,r
    need = {t for t,z,r in rec.values() if r >= 3}
    tab = Counter()
    edge = Counter()
    for t,d,n,z,r,bad,rail,x,y,c,T,u,v,h in rows('cuts'+str(k)):
        need.remove(t)
        assert (t,z,r) == rec[d,n] and 0 <= rail <= min(4,bad)
        assert T == -1 or (T>t+2*r+1 and max(abs(u-1),abs(v+1))==r+1)
        if (d,n+1) not in rec:
            tab['censored'] += 1
            continue
        t2,z2,r2 = rec[d,n+1]
        gate = (u,v,h) == (-1-r%2,-r-2,0)
        if gate:
            assert rail == 0
            if t2 == T+2*r+7:
                assert z2 == z-1
            else:
                assert t2<T and z2 != z-1
        if z2 != z-1:
            tab['other launch'] += 1
            tab['preempted gate'] += gate
            tab['preempted clean gate'] += gate and not bad
            continue
        assert T>0
        assert (r2>r) == (gate and bad==0)
        assert r2 <= r+1
        if gate and bad==1:
            assert (x,y)==(-r,-r-2) and r2==r
            edge[c] += 1
        if gate and bad:
            assert r2 >= r-1
        label = 'miss' if not gate else 'clean' if not bad else 'one' if bad==1 else 'several'
        tab[label, 'grow' if r2>r else 'equal' if r2==r else 'shrink'] += 1
    assert not need
    print(k, 'letters')
    for key in ('clean','one','several','miss'):
        print(key, *[tab[key,g] for g in ('grow','equal','shrink')])
    for key in ('other launch','preempted gate','preempted clean gate','censored'):
        print(key,tab[key])
    print('single defects',sorted(edge.items()))

def west():
    earlier = rows('preparation')
    assert len(earlier) == 861
    for i,(k,lo,hi,end,first,count,wrong,late) in enumerate(earlier,6082):
        assert k==i and lo==k-5967+min(k-5332,1277)+1 and hi==2255
        assert count==2*(hi-lo+1) and wrong==late==0
        assert end-first==2*(2255-(k-5967))+3
    print('Departures inside future supply region',sum(x[5] for x in earlier))
    later = rows('incoming')
    assert len(later)==862
    for j,(k,t,r,idle,once,several,edits,changed,wrapped,bad,last) in enumerate(later):
        assert k==6082+j and r==min(k-5332,1277)
        assert idle+once+several==2*r and edits==4*j and wrapped==0
        assert once==(4 if j else 0) and changed==once+several
        assert several==max(0,2*j-2)
        assert bad==(k>=6609) and t-last==2*r+6
    print('Incoming cells counted with multiplicity',sum(2*x[2] for x in later))
    visits=defaultdict(list)
    for j,t,h,c,n in rows('diagonal'):
        visits[j].append((t,h,c,n))
    assert sorted(visits)==list(range(335))
    for j in range(335):
        a,b,c,d=visits[j]
        assert a[1:]==(3,0,1) and b[1:]==(1,1,2)
        if j<334:
            assert b[0]==visits[j+1][0][0]+2
        assert a[0]<b[0]<c[0]<d[0]<later[0][1]
        assert c==(23646962023+42*j,3,2,3) and d==(23647863219+2*j,3,3,4)
    print('Four visits to each of',len(visits),'sites')
    D = {t:(x,y,h,c) for t,x,y,h,c in rows('passages')}
    for t,x,y,h,c in rows('impact'):
        assert D[t]==(x,y,h,c)
    for t,(x,y,h,c) in D.items():
        if t+1 in D:
            h1 = (h + (1 if 'LRRRLLR'[c]=='R' else 3)) % 4
            assert D[t+1][:3] == (x+(h1==3)-(h1==1),y+(h1==0)-(h1==2),h1)
    def blocks(t,n,p):
        origin=D[t][:2]
        for j in range(n):
            for i in range(p):
                x,y,h,c = D[t+i]
                assert D[t+p*j+i]==(x+j,y+j,h,c)
        assert D[t+p*n][:3]==(origin[0]+n,origin[1]+n,D[t][2])
        return ''.join(str(D[t+i][3]) for i in range(p))
    first=blocks(23646962023,335,42)
    assert blocks(23647863219,335,2)=='34'
    assert blocks(25396707247,200,42)==first
    print('Recurring word',first)
    assert D[25396707247]==(5666,2227,3,2)
    assert D[25396707835]==(5680,2241,3,2)
    assert [(t,c) for t,x,y,h,c in rows('impact') if (x,y)==(5680,2241)]==[(25396707835,2)]
    print('First corner hit at 25396707835 after 14 repeats')

if __name__=='__main__':
    assert __debug__
    census(7)
    census(16)
    west()
