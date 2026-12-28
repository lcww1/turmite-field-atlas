"""A run of 167 missed squares and one delivery, RLLLLRRRRR."""
import csv,gzip
from pathlib import Path
base=Path(__file__).resolve().parent
H=(0,0,0);target=(-36,7,3);start=57859800081812;stop=57860529984495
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

from collections import Counter
import tempfile,subprocess,sys,os

def data(name):
    return gzip.decompress((base/name).read_bytes())

def follow(d):
    order=ring(d)
    check(len(order)==4)
    changes=[j for j,z in enumerate(order)if d[idx(z)]in (0,4)]
    ports=[(x,y,h^2)for j,(x,y,h)in enumerate(order)if j in changes]
    check(len(changes) in (2,4))
    arms=[];end=[]
    for p in ports:
        q=step(d,p);a=[]
        while q not in ports:
            a.append(q);q=step(d,q);check(len(a)<40128)
        arms.append(a+[q]);end.append(ports.index(q))
    check(sorted(end)==list(range(len(changes))))
    k=0;expected=[];kept=[]
    while True:
        expected.append(order[k])
        if k in changes:
            j=changes.index(k);check(j not in kept)
            kept.append(j);expected.extend(arms[j]);k=changes[end[j]]
        k=(k+1)%4
        if k==0:break
    hits=[i for i,a in enumerate(arms)if target in a]
    check(len(hits)==1 and (hits[0]in kept)==(target in expected))
    b=bytearray(d);seen=[];p=H
    for v in order:
        check(p==v)
        p=step(b,v,True);seen.append(target in ring(b))
    check(any(seen) and seen[-1]==(target in expected) and p==H)
    for i,v in enumerate(expected):
        check(p==v and (i==0 or p!=H));p=step(b,v,True)
    check(p==H)
    return tuple(end),hits[0],list(map(len,arms)),expected

def replay():
    with (base/'affected.csv').open()as f:rows=[tuple(map(int,q))for q in csv.reader(f)]
    squares=[r for r in rows if r[1]-r[0]==4]
    check(len(rows)==592 and len(squares)==168 and sum(r[-1]for r in rows)==1)
    boards=data('squares.gz')
    check(len(boards)==20064*len(squares) and data('start.gz')==boards[:20064])
    outcomes=Counter()
    for j,(u,v,n,k,win)in enumerate(squares):
        end,i,arms,order=follow(boards[20064*j:20064*(j+1)])
        check(win==int(target in order)==int(j==167) and k==1)
        if win:
            check(end==(0,1) and arms==[312,312] and i==0 and order.index(target)==111)
            check(v+111==stop and len(order)==628)
        else:outcomes[len(end)]+=1
    check(outcomes=={2:124,4:43})
    print('167 failures (124 two-switch and 43 four-switch), then 312 + 312 on separate circuits')
    print('First delivery at closing home + 111 =',stop)
    if '--walk'in sys.argv:
        with tempfile.TemporaryDirectory()as dest:
            w=Path(dest)
            (w/'first.bin').write_bytes(data('start.gz'))
            subprocess.run([os.environ.get('CXX','c++'),'-std=c++17','-O3',str(base/'walk.cpp'),'-o',str(w/'walk')],check=True)
            subprocess.run([str(w/'walk')],check=True,cwd=w)
            check((w/'squares.bin').read_bytes()==boards)
            for name in ['affected.csv','outer.csv']:check((base/name).read_bytes()==(w/name).read_bytes())
            print('All 592 affected trips, 168 square starts and 727 outer reads matched')
if __name__=='__main__':replay()
