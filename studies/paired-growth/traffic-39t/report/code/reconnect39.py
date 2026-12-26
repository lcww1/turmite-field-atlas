"""Check all trips changing the two zero-read circuits after they detach."""
from pathlib import Path
from observe import records,read,board,need
from guards import digitfield,ix,cuts,R
from race29 import dump
import csv,sys
P=Path('report')
sys.path.insert(0,str(P/'examples'))
from thread39 import cases,arcs,grid,follow,apply,H,upper,lower
def main():
    path=P/'raw/walk'
    end=grid(digitfield(cuts(R,list(records(path))[-1])[1]))
    region=lambda p:max(abs(p[0]),p[1],-p[1]-1)>=27
    examples=cases();homes={u for u,r,g in examples}
    data=[];other=[]
    with path.with_suffix('.outer').open()as src:
        next(src)
        for line in src:
            if int(line[:14])<examples[0][0]:continue
            t,x,y,h,c,old,u=map(int,line.split(','))
            if u in homes or c in (0,4) or (x,y) in ((43,1),(43,-2)):
                data.append((t,x,y,h,c,u))
    events=[];totals=[];spans=[];prior=None
    ranks={int(r['home']):int(r['rank'])for r in read(P/'data/outer-ranks.csv')}
    for i,(u,r,g) in enumerate(examples):
        need(ranks[u]==r+1)
        d=grid(g);board0=arcs(d)
        if prior is not None:need(prior==board0)
        path0=follow(H,d)
        actual=[(t,x,y,h,c) for t,x,y,h,c,home in data if home==u]
        test=[]
        for j,(x,y,h)in enumerate(path0):
            c=d[x,y]
            if region((x,y)):test.append((u+j,x,y,h,c))
            d[x,y]=(c+1)%10
        need(test==actual and all(p==q for p,q in zip(path0,follow(H,grid(g),True),strict=True)))
        prior,log,seen=apply(u,r,g)
        need(arcs(d)==prior)
        sites={p[:2]for arm in prior for p in arm}
        need(all(region(p)for p in sites))
        stop=examples[i+1][0]if i+1<len(examples)else 39*10**12
        gap=[(t,x,y,h,c)for t,x,y,h,c,_ in data if u+len(path0)<=t<stop and (x,y)in sites and c in (0,4)]
        need(not gap)
        visits=[a for a in data if (a[1],a[2]) in ((43,1),(43,-2)) and u<=a[0]<stop]
        need(len(visits)==len(seen)==(2 if not i else 0))
        if i:
            state=[None,None]
            for z in log:
                a=z['arm'];t=z['t']+1
                if z['connected']and state[a]is None:state[a]=(t,z['x'],z['y'])
                if not z['connected']and state[a]is not None:
                    start,x,y=state[a];state[a]=None
                    spans.append(dict(home=u,arm=a,join=start,cut=t,duration=t-start,
                                 start_x=x,start_y=y,end_x=z['x'],end_y=z['y']))
            need(state==[None,None])
        totals.append(dict(home=u,trip=r+1,length=len(path0),before=len(board0[0]),reads=len(seen),
            upper_after=len(prior[0]),lower_after=len(prior[1]),verified_until=stop-1))
        events.extend(log)
    need(prior==arcs(end) and [z['duration']for z in spans]==[2,2,8,4,1,3,9])
    need([z['upper_after']for z in totals]==[4,8,20,32])
    need([len(z)for z in prior]==[32,32])
    need(len(read(P/'data/next-ports.csv'))==204)
    dump(P/'data','spans39',spans);dump(P/'data','toggles39',events);dump(P/'data','trips39',totals)
    print('All three subsequent trips. Joined for',sum(z['duration']for z in spans),'states on seven occasions.')
if __name__=='__main__':main()
