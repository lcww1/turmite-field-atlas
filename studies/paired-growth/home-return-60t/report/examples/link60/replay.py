"""A 14-move link used while the path behind the ant closes. No network or external packages needed."""
import csv,gzip
from pathlib import Path
base=Path(__file__).resolve().parent
H=(0,0,0);a=(46,5,1);b=(45,4,1);start=56515251402312;read=56515251402903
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
def run():
    d=bytearray(gzip.decompress((base/'home.gz').read_bytes()))
    check(len(d)==20064 and max(d)<10)
    v=ring(d,a);path=v[:v.index(b)]
    check(len(path)==14 and H not in v)
    p=H;t=start;outer=[];dist=[];visits=[];trace=[];status=[]
    for i in range(2):
        old=ring(d)
        check(len(old)==[332,724][i])
        if i:check(old[259:274]==path+[b])
        for q in old:
            check(q==p);c=d[idx(q)]
            if max(abs(p[0]),p[1],-1-p[1])>=27:outer.append([t,*p,c])
            if p in (a,b):visits.append((t,p,c))
            if read<=t<=read+14:trace.append(p)
            p=step(d,p,True)
            if i==0:
                h=ring(d)
                state=(h.index(a),h.index(b))if a in h and b in h else None
                if (not status and state)or(status and state!=status[-1][1]):status.append((t,state))
                check((a in h)==(b in h))
            if read<=t<=read+14:
                loop=ring(d,a)
                dist.append(loop.index(b)if b in loop else 0)
            t+=1
        check(p==H)
    check(status==[(start+123,(247,261)),(start+155,None),(start+163,(259,273))])
    check(trace==path+[b]and dist==[14]*9+[6]*2+[0]*4)
    check(visits==[(read,a,7),(read+14,b,8)])
    with (base/'outer.csv').open()as f:
        it=csv.reader(f);next(it);check(outer==[list(map(int,v))for v in it])
    print('Departures changing access',status)
    print('Distances after writes, zero for absent',dist)
    print('Actual reads',visits,'matched outer departures',len(outer))
if __name__=='__main__':run()
