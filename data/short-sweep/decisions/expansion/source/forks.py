"""Prepared transfer based solely on the five edited schedules, never their preludes."""
from analysis import *

def support(ex,meta):
    w=ex['word']
    forms,blocks,f,j=prepare(ex)
    assert w==meta['rule'] and len(w)==21
    assert f==int(meta['fixed']) and j==int(meta['additional'])
    assert all(g.r!=(0,0) for g in forms)
    T=ex['radius']
    check_cover(forms,T,ex['zones'])
    last=max(g.last(T) for g in forms)
    assert last==ex['final_block']
    stride=2*T+1
    center=T*(stride+1)
    # Each site's first scheduled old colour is exactly the one needed at the cut.
    grid=bytearray(stride**2)
    checks=0
    initial={}
    for t,sx,sy,pts in pieces(blocks,last,T,0):
        for px,py,a in pts:
            x,y=px+sx,py+sy
            if -T<=x<=T and -T<=y<=T:
                i=center+x*stride+y
                if not grid[i] and a:
                    grid[i]=a
                    initial[x,y]=a
                assert grid[i]%21==a
                grid[i]+=1;checks+=1
    assert checks==int(meta['checks'])
    R=max(max(abs(x),abs(y)) for x,y in initial)
    assert R+max(max(abs(x),abs(y)) for *_,x,y in ex['zones'])<=T
    K=max(grid)
    assert K<=21 and K==max(c for _,_,p in blocks for x,y,c in p)+1
    statement=next((i,k) for i,(_,_,p) in enumerate(blocks) for k,(_,_,c) in enumerate(p) if c+1==K)
    after={(x,y):grid[center+x*stride+y]-a for (x,y),a in initial.items()}
    candidates=[w[:l] for l in range(1,K+1) if pref(w[:l],K)==pref(w,K)]
    best=candidates[0]
    seed=painted(ex,initial,after,best)
    name='fork-'+w
    Path('fork_seeds',name+'.json').write_text(json.dumps(seed,separators=(',',':'))+'\n')
    # Independent physical turn check on the first two complete blocks.
    x=y=h=steps=0
    grid2={(x,y):c for x,y,c in seed['cells']}
    assert len(grid2)==len(seed['cells'])
    for n in range(2):
        for row in ex['rows']:
            for i,s in enumerate(row):
                for c in s*(n if i%2 else 1):
                    z=x,y
                    a=grid2.get(z,0)
                    assert w[int(c,21)]==best[a]
                    grid2[z]=(a+1)%len(best)
                    h=(h+(-1 if best[a]=='L' else 1))%4
                    x+=(0,1,0,-1)[h];y+=(1,0,-1,0)[h]
                    steps+=1
    assert steps==2*f+j
    return dict(source=w,rate=meta['limit'],K=K,prepared_prefix=w[:K],witness_piece=statement[0],
                witness_offset=statement[1],contacts=checks,initial_nonzero=len(initial),radius=R,
                supported_lengths_through_K=' '.join(str(len(q)) for q in candidates),shortest=best,
                paint=len(seed['cells']),physical_check=steps,x=x,y=y,heading=h)

def main():
    assert __debug__
    result=[]
    panel=rows('output/panel.csv')
    assert len({q['word'] for q in panel})==304
    for meta in rows('inputs/switched.csv'):
        ex=json.loads(Path('inputs/forks',meta['rule']+'.json').read_text())
        r=support(ex,meta)
        r['panel_matches']=sum(pref(v['word'],r['K'])==r['prepared_prefix'] for v in panel)
        result.append(r)
        print(r['source'],r['rate'],r['K'],r['shortest'],r['paint'],r['panel_matches'],flush=True)
    assert len(result)==5
    save('output/forks.csv',result)
    out=[]
    for p in panel:
        applicable=[r for r in result if pref(p['word'],r['K'])==r['prepared_prefix']]
        old=set(p['rates'].split())
        rates={r['rate'] for r in applicable}
        out.append(dict(word=p['word'],group=p['group'],original_rates=p['rates'],
                        extra_sources=len(applicable),additional_rates=' '.join(sorted(rates-old,key=Fraction)),
                        count=len(old|rates),combined_rates=' '.join(sorted(old|rates,key=Fraction))))
    save('output/supplement.csv',out)
    print('Counts after switched starts',Counter(v['count'] for v in out))
if __name__=='__main__':main()
