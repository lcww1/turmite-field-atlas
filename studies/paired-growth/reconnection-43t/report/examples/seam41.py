"""Physical two-switch exchanges. Python 3.10+, no third-party packages.
Stand-alone with seam41.gz. Replay the 40T starting field without reflection.
"""
from pathlib import Path
from gzip import decompress
from struct import iter_unpack
H=(0,0,0)
D=((0,1),(1,0),(0,-1),(-1,0))
START=40*10**12
def need(v):
    if not v:raise ValueError("seam comparison")
def idx(p):
    x,y,_=p
    need(-55<=x<=76 and -76<=y<=75)
    return (y+76)*132+x+55
def step(d,p,write=False):
    x,y,h=p;j=idx(p);c=d[j]
    h=(h+(-1 if 1<=c<=4 else 1))%4
    if write:d[j]=(c+1)%10
    a,b=D[h]
    return x+a,y+b,h
def cycle(d,p=H,write=False):
    v=p;out=[]
    while True:
        out.append(v);v=step(d,v,write)
        if v==p:break
        need(len(out)<80256)
    need(len(set(out))==len(out))
    return out
def opposite(p):return p[0],p[1],p[2]^2
def compare(d,t):
    P=cycle(d);n=len(P);i=n//2-1
    f=d.copy();v=H;sw=[]
    for j,p in enumerate(P):
        need(v==p)
        if f[idx(v)]in (0,4):sw.append(j)
        v=step(f,v,True)
    need(v==H and sw==[i,i+1])
    A,B=P[i:i+2];a,b=opposite(A),opposite(B)
    Q=cycle(d,b);m=len(Q)
    need(a in Q and not set(P)&set(Q))
    y=Q.index(a)
    # Arcs exclude their first pose and include their last.
    Y=Q[1:y+1];X=Q[y+1:]+[b]
    new=P[:i+1]+X+P[i+2:]
    rest=[B]+Y
    need(cycle(f)==new and cycle(f,B)==rest)
    need(set(new)|set(rest)==set(P)|set(Q)and not set(new)&set(rest))
    need(len(new)==n-1+m-y and len(rest)==1+y)
    need((len(new)==m)==(y==n-1)==(len(rest)==n))
    return t,n,m,y,len(new),len(rest),A[0]
def main():
    raw=decompress(Path(__file__).with_suffix('.gz').read_bytes())
    d=bytearray(raw)
    need(len(d)==20064 and max(d)<=9)
    p=(2,0,2);now=START
    for t in [40000000000236,40000000002756,40000000006404,40000000022644,40000000065348,40000000188804,40000000294492]:
        while now<t:p=step(d,p,True);now+=1
        need(p==H)
        row=compare(d,now)
        expected={40000000000236:(4,12,3,12,4,1),40000000002756:(4,36,19,20,20,-1),
            40000000006404:(12,20,3,28,4,3),40000000022644:(12,36,11,36,12,-3),
            40000000065348:(12,52,19,44,20,-3),40000000188804:(20,108,19,108,20,1),
            40000000294492:(20,52,3,68,4,1)}
        need(row[1:]==expected[t])
        print(*row)
    data=decompress(Path(__file__).with_name('long41.gz').read_bytes())
    rows=[compare(bytearray(g),t)for t,g in iter_unpack('<Q20064s',data)]
    need(rows==[(40744088938828,60,116,59,116,60,1),
                (40892333917548,60,236,59,236,60,7),
                (40984354321828,52,124,51,124,52,1)])
    for row in rows:print(*row)
if __name__=='__main__':main()
