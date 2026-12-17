"""Exact density of old reads delayed by a positive fraction of physical time."""
from analysis import *
from polygon import dot,combo,primitive,rot,neg,D
from functools import cmp_to_key
from fractions import Fraction as F

def rays_order(a,b):
    def half(v):return int(v[1]<0 or (v[1]==0 and v[0]<0))
    return half(a)-half(b) or det(b,a)

def rate(g,p):
    return F(dot(g.tau,p),g.den)

def normal(g,h,c):
    # rate(g) - c * rate(h), scaled by a positive integer
    return combo(g.tau,h.den*c.denominator,h.tau,-g.den*c.numerator)

def fan(G,c):
    rays=set(D)
    for g in G:
        rays.update((primitive(g.r),primitive(g.s),neg(primitive(g.r)),neg(primitive(g.s))))
        for h in G:
            for q in {F(1),c}:
                v=normal(g,h,q)
                if v!=(0,0):
                    p=primitive(rot(v))
                    rays.update((p,neg(p)))
    rays=sorted(rays,key=cmp_to_key(rays_order))
    for a,b in zip(rays,rays[1:]+rays[:1]):
        assert det(a,b)>0
        m=combo(a,1,b,1)
        # The open sector is inside each active cone and outside all others.
        waves=defaultdict(list)
        for g in G:
            if all(dot(v,m)>0 for v,_,_ in g.gates):
                assert all(dot(v,p)>=0 for p in [a,b] for v,_,_ in g.gates)
                waves[rate(g,m)].append(g)
            else:
                assert any(all(dot(v,p)<=0 for p in [a,b]) for v,_,_ in g.gates)
        if not waves:continue
        prev=None
        rank_min=rank_max=0
        for key in sorted(waves):
            H=waves[key]; g=H[0]
            assert all(rate(h,p)==rate(g,p)>0 for h in H for p in [a,b])
            area=F(det(a,b),2*rate(g,a)*rate(g,b))
            include=False
            if prev is not None:
                assert all(rate(prev,p)<=rate(g,p) for p in [a,b])
                # A tie identically on an entire open sector would require lower-order terms.
                assert normal(prev,g,c)!=(0,0),(c,g.r,prev.r)
                include=rate(prev,m)<c*rate(g,m)
                assert all((rate(prev,p)<=c*rate(g,p) if include else rate(prev,p)>=c*rate(g,p)) for p in [a,b])
            yield (a,b,m,g,prev,include,area,rank_min,rank_max)
            rank_min+=sum(h.low for h in H)
            rank_max+=sum(h.high for h in H)
            prev=g

def geometry(ex,meta):
    forms,blocks,f,J=prepare(ex)
    G=[g for g in forms if not g.fixed]
    for g in G:
        cells=Counter((dot(g.gates[0][0],(x,y))%g.den,dot(g.gates[1][0],(x,y))%g.den)
                      for r,s,pts in blocks if (r,s)==(g.r,g.s) for x,y,_ in pts)
        assert len(cells)==g.den==g.classes
        g.low=min(cells.values());g.high=max(cells.values())
    counts={};rank=set();reg=[]
    for c in (F(1),F(19,20),F(9,10),F(4,5),F(3,4),F(3,5)):
        initial=F(0);mass=F(0)
        for a,b,m,g,prev,include,area,i,j in fan(G,c):
            if prev is None:initial+=area
            if include:
                mass+=area
                rank.add((i,j))
                if c==1:
                    reg.append(dict(word=ex['word'],ax=a[0],ay=a[1],bx=b[0],by=b[1],
                        earlier_x=prev.tau[0],earlier_y=prev.tau[1],earlier_divisor=prev.den,
                        later_x=g.tau[0],later_y=g.tau[1],later_divisor=g.den,
                        min_rank=i,max_rank=j,area=area,frequency=2*area/J))
        assert 2*initial/J==F(meta['limit'])
        counts['positive_mass' if c==1 else 'lag_over_'+str(1-c*c).replace('/','_')]=2*mass/J
    return counts,rank,reg

def main():
    assert __debug__
    data=[];regs=[]
    for path,name in [('polygons','inputs/verified.csv'),('forks','inputs/switched.csv')]:
        for m in rows(name):
            e=json.loads(Path('inputs',path,m['rule']+'.json').read_text())
            counts,r,reg=geometry(e,m)
            data.append(dict(source=path,word=m['rule'],discovery=m['limit'],
                             ranks=' '.join(str(a)+'-'+str(b) for a,b in sorted(r)),**counts))
            regs.extend(reg)
            print(m['rule'],m['limit'],r,' '.join(map(str,counts.values())),flush=True)
    save('output/waves.csv',data)
    save('output/sectors.csv',regs)
if __name__=='__main__':main()
