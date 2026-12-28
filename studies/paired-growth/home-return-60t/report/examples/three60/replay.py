"""Three squares and a delivery. No network or external packages needed."""
import csv,gzip
from pathlib import Path
base=Path(__file__).resolve().parent
H=(0,0,0);target=(11,34,1);start=55031730760820
def check(b):
    if not b:raise ValueError('comparison failed')
def idx(v):
    x,y,h=v;check(-55<=x<=76 and -76<=y<=75)
    return (y+76)*132+x+55
def step(d,v,write=False):
    x,y,h=v;u=idx(v);c=d[u]
    h=(h+(3 if 1<=c<=4 else 1))%4
    if write:d[u]=(c+1)%10
    return (x+(h==1)-(h==3),y+(h==0)-(h==2),h)
def ring(d,z=H):
    p=z;path=[]
    while True:
        path.append(p);p=step(d,p)
        if p==z:return path
        check(len(path)<40128)
def divide(d):
    old=ring(d);digits=''.join(str(d[idx(p)])for p in old)
    ports=[i for i,c in enumerate(digits)if c in '04']
    if not ports:return digits,[],old
    i,j=ports
    a,b=[(x,y,h^2)for x,y,h in (old[i],old[j])]
    loop=ring(d,a);k=loop.index(b)
    first=loop[1:k+1];second=loop[k+1:]+[a]
    check(target in loop and len(loop)==684)
    return digits,[len(first),len(second)],old[:i+1]+first+old[j+1:]
def run():
    d=bytearray(gzip.decompress((base/'home.gz').read_bytes()))
    check(len(d)==20064 and max(d)<10)
    p=H;t=start;observed=[];trace=[];result=[];clocks=[]
    for i in range(4):
        path=ring(d)
        if i<3:
            loop=ring(d,target)
            check(len(path)==4 and len(loop)==684 and H not in loop)
            digits,arcs,called=divide(d)
            result.append((digits,arcs,len(called)))
            print('At',t,'digits',digits,'segments',arcs,'next trip',len(called))
        for q in path:
            check(q==p)
            if max(abs(q[0]),q[1],-1-q[1])>=27:observed.append([t,*q,d[idx(q)]])
            if q==target:clocks.append(t)
            p=step(d,p,True)
            if i<3:
                frozen=ring(d)
                trace.append(frozen.index(target)if target in frozen else 0)
            t+=1
        check(p==H)
        if i<3:check(ring(d)==called)
    check(result==[('0660',[3,681],4),('1331',[],4),('2442',[681,3],684)])
    check(trace==[517,517,517,0,0,0,0,0,0,173,173,173])
    check(t-start==696 and clocks==[55031730761005])
    with (base/'outer.csv').open()as f:
        it=csv.reader(f);next(it);check(observed==[list(map(int,row))for row in it])
    print('After each write, route length to target (0 = absent)',trace)
    print('Actual read',clocks[0],'at offset 173. Matched',len(observed),'outer departures in 696 moves.')
if __name__=='__main__':run()
