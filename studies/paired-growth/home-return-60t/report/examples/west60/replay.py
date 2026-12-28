"""Two actual western passages and controlled repeat entries."""
import csv,gzip
from pathlib import Path
base=Path(__file__).resolve().parent
H=(0,0,0);start=57868857053916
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

def passage(board,y):
    v=(-39,y,3);path=[]
    while -42<v[0]<=-39:
        path.append((*v,board[idx(v)]));v=step(board,v,True)
        check(len(path)<200)
    return path,v

def replay():
    d=bytearray(gzip.decompress((base/'home.gz').read_bytes()))
    old=bytearray(gzip.decompress((base/'seed.gz').read_bytes()))
    check(len(d)==len(old)==20064 and max(d+old)<10)
    route=ring(d);check(len(route)==988)
    actual=[];v=H;physical=[]
    for i,z in enumerate(route):
        check(v==z)
        x,y,h=v;c=d[idx(v)]
        physical.append((*v,c))
        if max(abs(x),y,~y)>=27:actual.append((start+i,x,y,h,c))
        v=step(d,v,True)
    check(v==H)
    with (base/'outer.csv').open()as f:
        next(f);rows=[tuple(map(int,q))for q in csv.reader(f)]
    check([q[:5]for q in rows]==actual and all(q[6]==start for q in rows))
    check([i for i,(x,*_)in enumerate(physical)if x<=-39]==[*range(201,227),*range(761,787)])
    cases=[]
    for offset,y in [(201,4),(761,-8)]:
        prior={}
        for t,x,r,h,c,prev,u in rows:
            if start+offset<=t<start+offset+26:
                if (x,r)in prior:check(prior[x,r]==prev)
                else:check(prev<55000000000000)
                prior[x,r]=t
        a,end=passage(old[:],y)
        check(len(prior)==20 and len(a)==26 and a==physical[offset:offset+26])
        check(end==physical[offset+26][:3]==(-38,y+3,1))
        b,repeat=passage(d[:],y)
        check(len(b)==14 and repeat==end and min(r[0]for r in a+b)==-41)
        guards=[(r,c)for x,r,h,c in a if x==-41 and h==0]
        check(guards==([(7,9),(9,8),(11,8)]if y==4 else [(-11,8),(-9,9),(-7,9)]))
        print(start+offset,'at y',y,'observed',len(a),'forced repeat',len(b),'exit',end,'northbound at x = -41',guards)
        cases.append((a,b))
    print('988 moves,',len(actual),'physical outer departures matched')
    return cases
if __name__=='__main__':replay()
