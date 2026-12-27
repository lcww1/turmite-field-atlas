"""The full lifetime of one local route with two deliveries. Standard library only."""
from pathlib import Path
import csv,struct,gzip,json,hashlib
base=Path(__file__).resolve().parent
H=(0,0,0);A=(45,4,1);M=(45,5,0);B=(46,5,1)
t0=52503311909077
u=52662474169525
v=53919633804313
def need(ok):
    if not ok:raise ValueError('pair comparison failed')
def ix(p):
    x,y,h=p;need(-55<=x<=76 and -76<=y<=75)
    return (y+76)*132+x+55
def step(d,p,write=False):
    x,y,h=p;i=ix(p);c=d[i]
    h=(h+(3 if 1<=c<=4 else 1))%4
    if write:d[i]=(c+1)%10
    return x+(h==1)-(h==3),y+(h==0)-(h==2),h
def orbit(d,p):
    q=p;path=[]
    while True:
        path.append(q);q=step(d,q)
        if q==p:return path
        need(len(path)<40128)
def short(a,m):return 1<=a<=4 and not 1<=m<=4
def run():
    with (base/'ledger.csv').open()as f:
        it=csv.reader(f);next(it);rows=[tuple(map(int,row))for row in it]
    # Reconcile every local read with both the previous clock column
    # and the deterministic digit increment. No state changes between reads.
    digits={A[:2]:0,M[:2]:8};prev={};events=[];observed=[]
    for t,x,y,h,c,last,home in rows:
        s=x,y
        if s not in digits:continue
        need(c==digits[s])
        if s in prev:need(last==prev[s])
        prev[s]=t;on=short(*digits.values());digits[s]=(c+1)%10
        if short(*digits.values())!=on:events.append((t,not on))
        if (x,y,h)==A and on:observed.append(t)
    need(events==[(t0,True),(v+1,False)] and observed==[u,v])
    for t in observed:
        passage=[p[1:4]for p in rows if t<=p[0]<=t+2]
        need(passage==[A,M,B])
    print('Link changes after departures',events,'lifetime',v+1-t0,'moves')
    print('Delivered pairs',[(t,t+2)for t in observed])
    scans=[];seen=[];prefixes=[]
    for j,(home,d)in enumerate(struct.iter_unpack('<Q20064s',gzip.decompress((base/'home.gz').read_bytes()))):
        block=[251,267,392][j]
        rec=(base/'receipts.txt').read_text().splitlines()[j].split(',',3)
        raw=(base/f'block{block}.json').read_bytes()
        need(int(rec[0])<home<int(rec[1]) and hashlib.sha256(raw).hexdigest()==rec[2])
        _,close,forecast,_=next(r for r in json.loads(raw)['events'] if r[0]==home)
        for name,z,t in [('entry',A,[t0,u,v][j])]+([('gate',B,[0,u,v][j]+2)]if j else []):
            calls=[q for q in forecast if q[0]==name and q[3]==list(z)]
            need(calls and all(close+q[10]==t for q in calls))
        b=bytearray(d);p=H;t=home
        for k in [1,2]:
            path=orbit(b,H)
            for q in path:
                need(q==p)
                if t0-3<=t<=v+4 and p[:2]in [A[:2],M[:2],B[:2]]:
                    seen.append((t,*p,b[ix(p)]))
                p=step(b,p,True)
                if t in [52503311908644,52503311908666,52503311908668]:
                    loop=orbit(b,H);prefixes.append(loop[:loop.index(A)]if A in loop else [])
                if t in [t0-1,t0,v,v+1,v+4]:
                    loop=orbit(b,A)
                    scans.append((t,loop.index(B)if B in loop else None))
                t+=1
            if k==1:need(t==close)
            need(p==H)
    need(seen==[r[:5]for r in rows])
    need(scans==[(t0-1,None),(t0,2),(v,2),(v+1,6),(v+4,None)])
    a,n,b=prefixes;need(len(a)==len(b)==193 and not n)
    changed=[(i,x,y)for i,(x,y)in enumerate(zip(a,b))if x!=y]
    need([i for i,x,y in changed]==[132,133,134])
    print('Frozen distances after each write',scans)
    print('Same length, new poses',changed)
if __name__=='__main__':run()
