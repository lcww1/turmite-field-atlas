"""Blank transfer bounds, prepared transfer and fixed-cut sparse seeds.
Input schedules must first pass the polygon verifier in the companion study.
"""
from polygon import prepare,check_cover,det
from pathlib import Path
from collections import Counter,defaultdict
if not __debug__:raise RuntimeError("enable assertions")
from fractions import Fraction
import json,csv,sys

def rows(path):
    with open(path) as src:return list(csv.DictReader(src))
def save(name,data):
    with open(name,'w') as f:
        w=csv.DictWriter(f,fieldnames=list(data[0]),lineterminator='\n')
        w.writeheader();w.writerows(data)
def pref(w,j):return (w*((j+len(w)-1)//len(w)))[:j]

def prelude(ex):
    w=ex['word']; h=ex['north_in_frame']; x=y=0
    rank={};peak=0; first=[];R=0
    for t in range(ex['first'][0]):
        q=x,y; m=rank.get(q,0)
        if m>=peak:peak=m+1;first.append((t,x,y,h))
        rank[q]=m+1
        R=max(R,abs(x),abs(y))
        h=(h+(1 if w[m%21]=='R' else -1))%4
        x+=(0,1,0,-1)[h];y+=(1,0,-1,0)[h]
    assert (x,y,h)==tuple(ex['first'][1:]) and len(first)==peak
    return rank,peak,first,R

def pieces(blocks,last,R,clock):
    lifted=[]
    for (rx,ry),other,pts in blocks:
        if other:dx,dy=other[0]-rx,other[1]-ry
        else:dx=dy=0
        xmin=min(x for x,y,a in pts);xmax=max(x for x,y,a in pts)
        ymin=min(y for x,y,a in pts);ymax=max(y for x,y,a in pts)
        lifted.append((rx,ry,dx,dy,bool(other),-R-xmax,R-xmin,-R-ymax,R-ymin,pts))
    for n in range(last+1):
        for rx,ry,dx,dy,repeated,l,r,b,t,pts in lifted:
            count=n if repeated else 1
            for j in range(count):
                x=rx*n+dx*j;y=ry*n+dy*j
                if l<=x<=r and b<=y<=t:yield clock,x,y,pts
                clock+=len(pts)

def touched(ex,forms,blocks,rank,first,R):
    # All departures on every prelude site, up through its last possible visit.
    end=max(g.last(R) for g in forms)
    after=Counter()
    peak=len(first)
    for t,sx,sy,pts in pieces(blocks,end,R,ex['first'][0]):
        for k,(x,y,c) in enumerate(pts):
            z=x+sx,y+sy
            if z in rank:
                prev=rank[z]+after[z]
                assert prev%21==c
                after[z]+=1
                if prev>=peak:
                    peak=prev+1
                    first.append((t+k,*z,-1))
    assert peak==max(r+after[z] for z,r in rank.items())==len(first)
    return end,after

def last_colour(ex,forms,blocks,known):
    # Sole case reading 20. Count without modular resets over the entire finite square.
    T=ex['radius'];stride=2*T+1;center=T*(stride+1)
    last=ex['final_block']; assert max(g.last(T) for g in forms)==last
    grid=bytearray(stride**2)
    for (x,y),v in known.items():grid[center+x*stride+y]=v%21
    checks=0
    for t,sx,sy,pts in pieces(blocks,last,T,ex['first'][0]):
        for px,py,a in pts:
            x,y=px+sx,py+sy
            if -T<=x<=T and -T<=y<=T:
                i=center+x*stride+y
                assert grid[i]%21==a
                grid[i]+=1;checks+=1
    bound=max(grid)
    assert checks==12700598 and bound==24
    assert grid[center+271*stride+392]==24 and (271,392) not in known
    print('Wrapped tail, upper bound and interior reads',bound,checks,flush=True)
    return bound

def solve(r,s,z):
    if not s:
        q=(z[0]//r[0]) if r[0] else (z[1]//r[1])
        return (q,0) if q>=0 and z==(q*r[0],q*r[1]) else None
    a,b=divmod(det(z,s),det(r,s));c,d=divmod(det(r,z),det(r,s))
    return (a,c) if not b and not d and a>=0 and c>=0 else None

def ray24(blocks):
    target=(271,392);vec=(52,78);rows=[]
    for k,(r,s,pts) in enumerate(blocks):
        shift=solve(r,s,vec)
        for u,(x,y,a) in enumerate(pts):
            q=solve(r,s,(target[0]-x,target[1]-y))
            if not q or (s and q[0]==0): continue
            assert shift in [(1,0),(0,1)]
            rows.append(dict(block=sum(q),piece=k,copy=q[1],offset=u,base_x=x,base_y=y,old=a,
                             r_x=r[0],r_y=r[1],s_x=s[0] if s else '',s_y=s[1] if s else '',
                             block_increment=sum(shift),copy_increment=shift[1]))
    rows.sort(key=lambda z:tuple(z[k] for k in ('block','piece','copy','offset')))
    assert len(rows)==24 and [r['old'] for r in rows]==[i%21 for i in range(24)]
    save('output/ray24.csv',rows)

def painted(ex,known,after,w):
    # Place the initial head at the origin facing north. Independent choice at each cell.
    source=ex['word']
    _,x0,y0,h0=ex['first']
    cells=[]
    for (x,y),count in after.items():
        j=known[x,y]%21
        seq=pref(source,j+count)[j:]
        assert len(seq)==count and len(seq)+j<=24
        if pref(w,count)==seq:continue
        c=j%len(w)
        assert c and pref(w,c+count)[c:]==seq
        u,v=x-x0,y-y0
        for _ in range(h0):u,v=-v,u
        cells.append([u,v,c])
    return dict(format='turmite-golly-state-v1',rule=w,step=0,head=[0,0,0,1],cells=sorted(cells))

def analyse(ex,meta):
    w=ex['word']
    assert len(w)==21
    forms,blocks,F,J=prepare(ex)
    T=ex['radius'];check_cover(forms,T,ex['zones'])
    assert all(g.r!=(0,0) for g in forms)
    rank,pre,first,R=prelude(ex)
    assert R+max(max(abs(x),abs(y)) for *_,x,y in ex['zones'])<=T
    stop,after=touched(ex,forms,blocks,rank,first,R)
    K0=max(c for _,_,pts in blocks for x,y,c in pts)+1
    if K0<21:
        K=K0
        assert all(rank[z]%21+n<=K for z,n in after.items())
    else:
        K=last_colour(ex,forms,blocks,rank)
        ray24(blocks)
    # For every moving or fixed read, taking copy zero and increasing n goes to infinity.
    piece,offset=next((p,i) for p,(_,_,pts) in enumerate(blocks)
                           for i,(_,_,c) in enumerate(pts) if c+1==K0)
    M=len(first);assert M>K
    yield_row=dict(word=w,limit=meta['limit'],prelude=ex['first'][0],prelude_peak=pre,
                   prelude_radius=R,last_possible_return_block=stop,contacted_prelude_sites=len(after),
                   tail_max_symbol=K0-1,witness_piece=piece,witness_offset=offset,
                   K=K,prepared_prefix=pref(w,K),M=M,
                   earliest_rank_M_minus_one=first[-1][0],frame_x=first[-1][1],frame_y=first[-1][2])
    return yield_row,rank,after

def main():
    assert __debug__
    meta=rows('inputs/verified.csv'); support=[];best={};seeds=[]
    for r in meta:
        w=r['rule'];ex=json.loads(Path('inputs/polygons',w+'.json').read_text())
        row,rank,after=analyse(ex,r)
        support.append(row)
        for target in ['LLRLRRL','LLRLRRLL']:
            if pref(target,row['K'])!=row['prepared_prefix']:continue
            seed=painted(ex,rank,after,target)
            num=len(seed['cells'])
            rate=r['limit']
            seeds.append(dict(target=target,source=w,rate=rate,paint=num))
            key=target,rate
            if key not in best or (num,w)<best[key][:2]:best[key]=num,w,seed
        print(w,'prelude',row['prelude_peak'],'M',row['M'],'K',row['K'],'last',row['earliest_rank_M_minus_one'],flush=True)
    save('output/bounds.csv',support)
    save('output/paint.csv',seeds)
    final=[]
    for (target,rate),(m,w,seed) in sorted(best.items()):
        name=target+'-'+rate.replace('/','-')
        final.append(dict(name=name,source=w,word=target,limit=rate,paint=m))
        Path('seeds',name+'.json').write_text(json.dumps(seed,separators=(',',':'))+'\n')
    save('output/seeds.csv',final)
    panel=[]
    for r in rows('inputs/panel.csv'):
        w=r['word']
        allowed=[q for q in support if pref(w,q['K'])==q['prepared_prefix']]
        blank=[q['word'] for q in support if pref(w,q['M'])==pref(q['word'],q['M'])]
        assert blank in ([],[w])
        rates=sorted(set(q['limit'] for q in allowed),key=Fraction)
        panel.append(dict(word=w,group=r['group'],result=r['result'],blank_sources=len(blank),
                          prepared_sources=len(allowed),n_rates=len(rates),rates=' '.join(rates)))
    save('output/panel.csv',panel)
    print('Rate counts',Counter(x['n_rates'] for x in panel))
    print('Full prefix lengths',Counter(x['M'] for x in support))
    print('Prepared prefix lengths',Counter(x['K'] for x in support))
    print('Same blank',sum(x['blank_sources'] for x in panel))
    print('Fraction L-first',sum(Fraction(1,2**(x['M']-1)) for x in support).__float__())

if __name__=='__main__':main()
