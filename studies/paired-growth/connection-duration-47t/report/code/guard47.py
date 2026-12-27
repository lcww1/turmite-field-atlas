"""Follow the eastern guard by physical departure. Rebuild after the first switch on each affected trip."""
from cohort47 import *
import ast
from guards import build,colour
from discount import steps,pairs,calculate
from paths31 import chains
from wait47 import capture
from advance47 import seed as first
from axis import cuts,R
from walk21 import digitfield
from observe import records
from archive33 import rank
Z=Q['east']
def candidates(t,f):
    g=build(f,False,27,[(-46,7,1),Z])
    L=ring(f,Z)
    if g['outside'] or g['failed'] or not set(L)<=g['guard']:return g,L,{},{}
    fees,D,cost=calculate(f,g,10**6,True)
    dynamic=list(steps(pairs.pair(f),500))
    spec={idx(p):(p[2],f[idx(p)],cost(p))for p in g['ports']}
    check(len(spec)==len(g['ports']))
    labels=chains(spec)
    leaders=set(labels['winners'])
    cand={};bounds={}
    for p in g['ports']:
        phase=1-colour(opposite(p),f)
        lo=fees[p]
        bound=next(j for j,n in enumerate(dynamic)if j>=lo and n>=lo and (t//4+j)%2==phase)
        bounds[p]=bound
        if idx(p) in leaders and opposite(p) in L:
            v=f[idx(p)];cand[p]=(bound,' '.join(str((v+i)%10)for i in range(cost(p))))
    return g,L,cand,bounds
def series(trips,boards,start,rank0,write):
    state=first();t=A-28;startboard=state.copy()
    g,L,cand,bounds=candidates(t,state)
    prev={ast.literal_eval(q['pose']):(int(q['bound']),q['reads'])for q in parse(P/'reference/eastNext46.csv')if q['can_lead']=='1'}
    check(cand==prev,(cand,prev))
    known={p[:2]for p in prev}
    visits=[];summary=[];reg=[];traces=[];needed=set()
    base=0
    def enter():
        for v,(lo,pattern) in sorted(cand.items()):
            reg.append(dict(start=t,rank=base,pose=v,bound=lo,reads=pattern))
        return dict(start=t,rank=base,poses=len(L),guard=len(g['guard']),ports=len(g['ports']),eligible=len(cand),
            reads=0,first='',clock='',close='',completed='',lower='',connected='',reconnected_at_home='')
    row=enter()
    for u,part in trips:
        cause=None
        for v,x,y,h,c in part:
            p=x,y,h
            if (x,y)in known or p in cand:
                visits.append(dict(start=t,home=u,clock=v,pose=p,digit=c,original=int((x,y)in known),current=int(p in cand),
                     switch=int(c in (0,4)),valid=int(cause is None)))
            if cause is None and (x,y) in g['sites']:
                row['reads']+=1
                if c in (0,4):cause=v,p,c
        if cause is None:continue
        v,p,c=cause
        if u not in boards:
            if not write:raise ValueError(('missing transition',u))
            boards.update(capture({u}))
        needed.add(u);d=boards[u];k=rank0[u]-1
        check(v-u>=0 and k>=base)
        if bounds:
            check(p in bounds and k-base>=bounds[p],(p,k,base))
            check((opposite(p) in L)==(p in cand))
            check(ring(d,Z)==L)
        b=d.copy();w=H;active=H in L;actual=[];joined=False
        for q in range(40128):
            z=w;j=b[idx(w)];s=u+q
            if outer(w):actual.append((s,*w,j))
            w=step(b,w,True)
            if j in (0,4):
                after=Z in ring(b)
                if after!=active:
                    traces.append(dict(home=u,clock=s,pose=z,connected=int(after)))
                    joined|=after;active=after
            if w==H:break
        check(actual==part)
        row.update(first=p,clock=v,close=u+q+1,completed=k-base,lower=bounds.get(p,''),connected=int(joined),reconnected_at_home=int(active))
        summary.append(row)
        t=u+q+1;state=b;base=k+1
        g,L,cand,bounds=candidates(t,state);row=enter()
    summary.append(row)
    print('Guard changes',len(summary)-1,'candidate-site visits',len(visits),'affected eastern transitions',len(traces),'last',summary[-1])
    return summary,reg,visits,traces,needed
def run(live):
    if live:
        raw=[];ranks={}
        for j in range(1,101):
            p=Path('work/ordinal',str(A+j*gap))
            if not (p/'check').exists()or not (Path('work/capture',p.name)/'check').exists():break
            with (p/'events').open()as f:
                for line in csv.reader(f):
                    t,x,y,h,c,stamp,u,k=map(int,line)
                    raw.append((u,(t,x,y,h,c)));ranks[u]=k
        trips=[(u,[v for k,v in a])for u,a in groupby(raw,key=lambda z:z[0])]
        if trips:trips=trips[:-1]
        summary,reg,visits,traces,needed=series(trips,{},None,ranks,True)
        for z in visits[-4:]:print(z)
        return
    path=P/'witness/guard47.gz'
    boards={}if '--write'in sys.argv else {u:bytearray(b)for u,b in iter_unpack('<Q20064s',decompress(path.read_bytes()))}
    ranks={int(q['home']):int(q['rank'])for q in parse(out/'outer-ranks.csv')}
    z=series(ledger(P/'raw/walk.outer'),boards,None,ranks,'--write'in sys.argv)
    if '--write'in sys.argv:path.write_bytes(gzip.compress(b''.join(struct.pack('<Q20064s',u,boards[u])for u in sorted(boards)),mtime=0))
    check(z[-1]==boards.keys())
    for key,a in zip(('guardSeries','guardCalls','guardVisits','guardEast'),z[:4]):
        if a:save(key,list(a[0]),a)
if __name__=='__main__':run('--live'in sys.argv)
