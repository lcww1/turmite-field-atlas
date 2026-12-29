"""Finite certificates for an infinite blank walk. No checkpoint input."""
from collections import Counter
from itertools import product
from family import A, D, turns, W
# World headings E,S,W,N with second coordinate down in family.D.
def blank(w,N):
    x=y=0
    h=3
    g=Counter()
    out=[]
    for t in range(N):
        c=g[x,y]
        out.append((x,y,h,c))
        g[x,y]+=1
        h=(h+(1 if w[c%len(w)]=='R' else -1))%4
        x,y=x+D[h][0],y+D[h][1]
    return out

def certificate(w):
    N=40000
    p=blank(w,N)
    obs=[(h,c%len(w)) for x,y,h,c in p]
    b=next(b for b in range(1,43) if obs[-256:]==obs[-256-b:-b])
    def cut(items):
        return 1+max(j for j in range(N-b) if items[j]!=items[j+b])
    a=cut(obs)
    heading=cut([h for h,c in obs])
    dx,dy=p[a+b][0]-p[a][0],p[a+b][1]-p[a][1]
    assert abs(dx)==abs(dy)==1
    g=Counter((x,y) for x,y,h,c in p[:a])
    path=p[a:a+b]
    counts=Counter((x,y) for x,y,h,c in path)
    # For each phase, compare every potentially exceptional translate.
    # Beyond the last one, the initial digit is zero and the sum is fixed.
    hi=max(dx*x for x,y in g.keys()|counts.keys())
    earlier=Counter()
    peak=max(c for x,y,h,c in p[:a])
    for x,y,h,c in path:
        fixed=earlier[x,y]
        for q in range(hi-dx*x+2):
            z=x+q*dx,y+q*dy
            if q:
                fixed+=counts[z]
            raw=g[z]+fixed
            assert raw%len(w)==c%len(w)
            peak=max(peak,raw)
        earlier[x,y]+=1
    # Check that the repeated centred pose plan closes as designated.
    assert p[a][2]==p[a+b][2] and a+b<N
    assert all(p[j+b][:2]==(p[j][0]+dx,p[j][1]+dy) for j in range(heading,N-b))
    period=''.join(w[c] for h,c in obs[a:a+b])
    assert all(period[k:]+period[:k]!=period for k in range(1,b))
    k=next((k for k in range(b) if period[k:]+period[:k]==turns(W)),None)
    assert (k is not None)==(b==42)
    return (b,dx,-dy,heading,a,a+k if k is not None else '-',peak)

def rules():
    for n in range(7,17):
        for extra in product('LR',repeat=max(0,n-len(A))):
            w=A[:n]+''.join(extra)
            if (w+w).startswith(A):
                yield w

if __name__=='__main__':
    pairs={w:certificate(w) for w in rules()}
    assert len(pairs)==128 and Counter(p[0] for p in pairs.values())=={42:124,34:4}
    assert pairs['RRLLRLR'][:6]==(42,1,-1,301,301,327)
    assert pairs['RRLLRLRRRLLRRR']==(42,1,-1,297,297,323,13)
    print('word,period,dx,dy,heading_start,observation_start,first_aligned_from_observation,maximum_raw_prior_visits')
    for w,row in pairs.items():
        print(w,*row,sep=',')
