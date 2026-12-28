"""Count60 diagnostic. Score once per distinct observed starting home.
The one-write-per-site approximation is a deliberately weaker control.
"""
from score60 import *
def predict(d,U,once=False):
    counts=Counter(idx(q) for q in U)
    v=H;poses=[];digits=[]
    for _ in range(40128):
        j=idx(v);n=counts[j]
        c=(d[j]+(min(1,n)if once else n))%10
        poses.append(v);digits.append(c)
        x,y,h=v
        h=(h+(-1 if 1<=c<=4 else 1))%4
        v=(x+(h==1)-(h==3),y+(h==0)-(h==2),h)
        if v==H:return poses,digits
    raise ValueError('nonreturning route')
def run(cap=500):
    data={};live='--through'in sys.argv
    def accept(u,d,n):
        if u not in data:data[u]=(d,[])
        check(data[u][0]==d);data[u][1].append(n)
    for tag,loc in [('panel',P/'witness/panel60.gz'),('band',STORE)]:
        if live:
            for j in range(1,cap+1):
                b=decompress(Path(f'work/panel/{j}.gz').read_bytes())if tag=='panel'else Path(f'work/span/{A+j*gap}').read_bytes()
                for u,k,d in iter_unpack('<QQ20064s',b):accept(u,d,tag)
        else:
            for u,k,d in iter_unpack('<QQ20064s',decompress(loc.read_bytes())):accept(u,d,tag)
    if live:
        for j in range(1,cap+1):
            for u,k,d in five(A+j*gap):accept(u,d,'five')
    else:
        for u,v,k,m,d in iter_unpack('<QQQI20064s',decompress((P/'witness/five60.gz').read_bytes())):accept(u,d,'five')
    stop=A+cap*gap
    seen=defaultdict(list);queries=set(data)
    for u,(d,tags)in data.items():queries.add(u+len(ring(d)))
    with (P/'raw/walk.outer').open()as f:
        next(f)
        for line in f:
            if not line.endswith('\n'):break
            t,x,y,h,c,prev,u=map(int,line.split(','))
            if t>=stop:break
            if u in queries:seen[u].append((t,x,y,h,c))
    result=[]
    for u,(d,tags)in sorted(data.items()):
        U=ring(d);forecast,after=predict(d,U)
        repeated=len(U)-len({idx(x)for x in U})
        control=predict(d,U,True)[0]if repeated else forecast
        v=u+len(U)
        b=bytearray(d);p=H
        for path,t in [(U,u),(forecast,v)]:
            obs=[]
            for j,z in enumerate(path):
                check(p==z)
                if j:check(p!=H)
                if outer(z)and t+j<stop:obs.append((t+j,*z,b[idx(z)]))
                p=step(b,z,True)
            check(p==H and obs==seen[t])
            if t==u:
                check(all(b[idx(q)]==c for q,c in zip(forecast,after)))
        differing=next((j for j,(a,e)in enumerate(zip(control,forecast))if a!=e),min(len(control),len(forecast)) if control!=forecast else '')
        result.append(dict(home=u,source=' '.join(tags),steps=len(U),repeated=repeated,close=v,
            next_steps=len(forecast),once_steps=len(control),mismatch=int(forecast!=control),first_offset=differing,
            physical_outer=len(seen[v]),next_complete=int(v+len(forecast)<=stop),exact=1))
    if not live:save('counts',list(result[0]),result)
    repeats=[r for r in result if r['repeated']]
    misses=[r for r in result if r['mismatch']]
    print('Count rule',len(result),'distinct starts, repeated sites',len(repeats),'one-write errors',len(misses),'of which equal length',sum(r['next_steps']==r['once_steps']for r in misses))
    print('Incomplete by stop',sum(not r['next_complete']for r in result),'12-move controls',Counter((int(r['repeated']>0),r['mismatch'])for r in result if r['steps']==12))
    if misses:print('Shortest control failure',min(misses,key=lambda r:r['steps']))
if __name__=='__main__':run(int(sys.argv[sys.argv.index('--through')+1])if '--through'in sys.argv else 500)
