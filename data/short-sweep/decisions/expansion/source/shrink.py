"""Exact backward search over all cuts from blank through the scheduled entrance.
After the entrance every never-before-touched cell accepts colour zero.
"""
from analysis import *

def timeline(ex):
    x=y=0;h=ex['north_in_frame'];w=ex['word']
    trace=[];counts={}
    for t in range(ex['first'][0]):
        z=x,y
        a=counts.get(z,0);counts[z]=a+1
        r=w[a%21];trace.append((z,h,r))
        h=(h+(1 if r=='R' else -1))%4
        x+=(0,1,0,-1)[h];y+=(1,0,-1,0)[h]
    assert (x,y,h)==tuple(ex['first'][1:])
    return trace

def sweep(ex,tr,rank,after,w):
    start=ex['first'][0]
    source=ex['word'];n=len(w)
    turns={c:sum(1<<j for j,v in enumerate(w) if v==c)for c in 'LR'}
    anymask=(1<<n)-1
    def rewind(mask,c):
        return ((mask>>1)|((mask&1)<<(n-1)))&turns[c]
    initial={}
    for z,k in after.items():
        m=anymask
        for q in reversed(range(rank[z],rank[z]+k)):m=rewind(m,source[q%21])
        assert m
        initial[z]=m
    active=initial.copy()
    cost=sum(1 for m in initial.values() if m&1==0)
    high=cost;best=cost;cut=start
    blocked=None
    for t in range(start-1,-1,-1):
        z,h,r=tr[t]
        m=active.get(z,anymask);k=rewind(m,r)
        if k==0:
            blocked=(t,*z,h,r,m)
            break
        cost+=(m&1)-(k&1)
        active[z]=k
        if cost<=best:best=cost;cut=t
    assert blocked and best>0
    # Recover a minimal seed for the earliest best cut.
    for t in range(start-1,cut-1,-1):
        z,h,r=tr[t]
        initial[z]=rewind(initial.get(z,anymask),r)
    if cut<start:
        (x0,y0),h0,_=tr[cut]
    else:_,x0,y0,h0=ex['first']
    chosen=[]
    for (x,y),m in initial.items():
        assert m>0
        if m&1:continue
        u,v=x-x0,y-y0
        for _ in range(h0):u,v=-v,u
        c=(m&-m).bit_length()-1
        chosen.append([u,v,c])
    assert len(chosen)==best
    seed=dict(format='turmite-golly-state-v1',rule=w,step=0,head=[0,0,0,1],cells=sorted(chosen))
    t,x,y,h,r,m=blocked
    stats=dict(source=source,target=w,entrance=start,original=high,earliest=t+1,best_cut=cut,paint=best,
               blocked_x=x,blocked_y=y,blocked_heading=h,blocked_turn=r,blocked_after_mask=m)
    return stats,seed

def main():
    assert __debug__
    target=rows('output/paint.csv')
    stats=[];best={}
    for w in sorted(set(r['source'] for r in target)):
        ex=json.loads(Path('inputs/polygons',w+'.json').read_text())
        forms,blocks,_,_=prepare(ex)
        rank,pre,first,R=prelude(ex)
        stop,after=touched(ex,forms,blocks,rank,first,R)
        del forms,blocks
        tr=timeline(ex)
        for r in target:
            if r['source']!=w:continue
            value,seed=sweep(ex,tr,rank,after,r['target'])
            assert value['original']==int(r['paint'])
            value.update(rate=r['rate'])
            stats.append(value)
            key=r['target'],r['rate']
            if key not in best or (value['paint'],w)<best[key][:2]:
                best[key]=value['paint'],w,seed,value
        del tr,after,first,rank
    save('output/cuts.csv',stats)
    chosen=[]
    for (t,q),(cost,source,seed,s) in sorted(best.items()):
        name=t+'-'+q.replace('/','-')
        chosen.append(dict(name=name,source=source,word=t,rate=q,paint=cost,original=s['original'],earliest=s['earliest'],cut=s['best_cut'],entrance=s['entrance']))
        Path('reduced',name+'.json').write_text(json.dumps(seed,separators=(',',':'))+'\n')
    save('output/reduced.csv',chosen)
if __name__=='__main__':main()
