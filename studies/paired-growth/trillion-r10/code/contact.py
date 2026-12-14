"""Retrospective test of the candidate first-contact condition. Uses the same input as home.py."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from home import *
def route(n):
    # Tim's R-first direction. Use fixed inset 10, independent of the actual landing.
    z=(20-n,n,0);a=n-10;b=n-1
    colours='0021'+'0011'*(a-1)+'0002'+'1001'*b+'10'
    f={};required={}
    for c in map(int,colours):
        p=z[:2];required.setdefault(p,c)
        f.setdefault(p,c)
        verify(f[p]%10==c,'repeated read')
        z=move(z,f)
    verify(z==(n+1,-n-1,2),'hypothetical endpoint')
    return required
def run():
    ev={r['side']:(src/'input',r) for r in read(src/'input/events.csv')}
    for p in sorted((src/'raw/chunks').glob('b*')):
        ev.update({r['side']:(p,r) for r in read(p/'events.csv')})
    cutoff=read(p/'samples.csv')[-1]
    data=[]
    for e in range(32,153,2):
        n=e//2;sites=route(n);target=(21-n,n-1);neighbour=(20-n,n-1)
        p,r=ev[e]
        closed=e!=152
        q,b=ev[e+1] if closed else (src/'raw/chunks/b1000',cutoff)
        f,g=state(p,r),state(q,b)
        first=point(r);verify(first==(n,-n,2),'initial corner')
        z=move(first,f)
        verify(z[:2] not in sites and z[:2]!=neighbour,'initial move')
        verify(target in sites and neighbour not in sites and sites[target]==2 and f.get(target,0)%10==1,'target')
        verify(all(f.get(p,0)%10==c for p,c in sites.items() if p!=target),'ready')
        verify(f.get(neighbour,0)%10==0,'neighbour')
        if closed:
            verify(point(b)==(20-n,n,0),'entry')
            penultimate=undo(point(b),g)
            contact=undo(penultimate,g)
            verify(penultimate==neighbour+(3,) and contact==target+(0,),'contact pose')
        else:
            verify(point(b)[:2] not in sites and point(b)[:2]!=neighbour,'open landing')
        protected=set(sites)|{neighbour}
        verify(all(f.get(p,0)==g.get(p,0) for p in protected),'earlier contact')
        data.append(dict(even=e,first_departure=r['t'],monitor_from=r['t']+1,route_sites=len(sites),
             target_x=target[0],target_y=target[1],neighbour_x=neighbour[0],neighbour_y=neighbour[1],
             first_contact=b['t']-2 if closed else None,entry=b['t'] if closed else None,
             outcome='observed' if closed else 'pending'))
    save('contact.csv',data)
    print('Historical first contacts',Counter(r['outcome'] for r in data))
if __name__=='__main__':run()
