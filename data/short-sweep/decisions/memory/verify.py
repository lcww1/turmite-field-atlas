"""Independent unfolding of the periodic segments, plus optional cross-reference tables."""
from pathlib import Path
from collections import Counter
import csv,sys,statistics,hashlib

def read(path):
    with path.open() as f: return list(csv.DictReader(f))

def unfold(word,heading,dx,dy,turns):
    x=y=0
    h=heading
    pts=[]
    for c in turns:
        pts.append((x,y))
        assert c in 'LR'
        h=(h+(1 if c=='R' else -1))%4
        x+=(0,1,0,-1)[h]
        y+=(1,0,-1,0)[h]
    assert (x,y,h)==(dx,dy,heading)
    # Once the first copy no longer overlaps, all older ones are disjoint too.
    coords=[p[int(dx==0)] for p in pts]
    blocks=(max(coords)-min(coords))//abs(dx or dy)+1
    last={}
    count=Counter()
    d=0
    for b in range(blocks+1):
        for i,(x,y) in enumerate(pts):
            z=(x+dx*b,y+dy*b)
            t=b*len(pts)+i
            if b==blocks:
                colour=count[z]%len(word)
                assert word[colour]==turns[i]
                if colour:
                    d=max(d,t-last[z])
            last[z]=t
            count[z]+=1
    return d

def check(root,older=None,quad=None):
    t=(root/'periods.txt').read_text().splitlines()
    out=read(root/'thresholds.csv')
    src=read(root/'sources.csv')
    assert len(t)==len(out)==len(src)==136
    orders={}
    extensions={}
    for line,r,s in zip(t,out,src):
        label,w,h,dx,dy,turns=line.split()
        assert label==r['id']==s['id'] and r['word']==w and r['dx']==dx and r['dy']==dy
        P=len(turns)
        assert int(r['period'])==P
        d=unfold(w,int(h),int(dx),int(dy),turns)
        dist=abs(int(dx))+abs(int(dy))
        assert d==int(r['D'])<=int(r['U'])==((P+dist)//(2*dist))*(P-dist)
        if label.startswith('k'):
            extensions[label]=d
        else:
            key=s['cyclic_order_sha256']
            cycle=min(turns[i:]+turns[:i] for i in range(P))
            assert hashlib.sha256(cycle.encode()).hexdigest()==key
            assert orders.setdefault(key,d)==d
    assert len(orders)==44 and len(extensions)==6
    print('Lean threshold, unfolded lags and horizon checks agree for 130 archived rows and six constructed rows.')
    ds=orders.values()
    print('Distinct archived orders',len(orders),'minimum',min(ds),'median',statistics.median(ds),'maximum',max(ds))
    for label,d in extensions.items():print(label,d)
    if older:
        assert orders=={r['order_sha256']:int(r['max_nonzero_read_lag']) for r in read(older)}
        print('All 44 thresholds agree with the earlier order table.')
    if quad:
        assert extensions=={f"k{r['k']}-p0-r0-i0-n{len(r['word'])}":int(r['D']) for r in read(quad)
            if int(r['k']) in (0,4,16) and not any(int(r[x]) for x in ['p','r','index'])}
        print('All six thresholds agree with the recorded family values.')

if __name__=='__main__':
    assert __debug__
    check(*map(Path,sys.argv[1:]))
