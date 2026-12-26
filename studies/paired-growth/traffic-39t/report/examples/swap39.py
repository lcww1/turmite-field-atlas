"""Two literal 388-move circuit exchanges. Standard library only."""
from gzip import decompress
from pathlib import Path
from struct import iter_unpack
D=((0,1),(1,0),(0,-1),(-1,0))
H=(0,0,0)
def need(b):
    if not b:raise ValueError("invalid exchange")
def follow(z,d,write=False):
    p=z;out=[]
    while True:
        x,y,h=p;out.append(p);need(len(out)<=40128)
        a=d[x,y]
        if write:d[x,y]=(a+1)%10
        h=(h+(-1 if 1<=a<=4 else 1))%4
        p=x+D[h][0],y+D[h][1],h
        if p==z:return out
def test(t,s,top):
    need(s in (-1,1))
    d={(j%132-55,y):c for j,c in enumerate(top)for y in (j//132,-1-j//132)}
    e,w=(1,3)if s==1 else(3,1)
    E,B,L=(s,0,e),(s,-1,2),(0,-1,w)
    Q,X,Y,Z=(s,-1,0),(2*s,-1,e),(2*s,0,0),(s,0,w)
    S=(s,1,0)
    old=follow(S,d)
    need(len(old)==388 and old[-4:]==[Q,X,Y,Z])
    expected=[H,E,B,L];digits=[d[p[:2]]for p in expected]
    need(follow(H,d)==expected and follow(H,d,True)==expected)
    now=follow(H,d)
    need(now==[H,E]+old[:-4]+[Q,L] and follow(B,d)==[B,X,Y,Z])
    need(follow(H,d,True)==now and len(set(old)&set(now))==385)
    return t,s,digits,len(old),len(now),len(set(old)&set(now))
def main():
    path=Path(__file__).resolve().with_name('swap39.gz')
    samples=list(iter_unpack('<Qb10032s',decompress(path.read_bytes())))
    need([s for t,s,g in samples]==[-1,1,1])
    for v in samples:print(test(*v))
    need(test(*samples[-1])[2]==[8,0,0,8])
if __name__=='__main__':main()
