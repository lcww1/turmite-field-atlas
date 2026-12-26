"""Check the parity argument for the eight multi-switch examples.
An undirected edge is identified by its endpoints in increasing order.
Only ordinary right-angle turns are used outside the cut.
"""
from prepare41 import *
from collections import Counter
def edges(path):
    return [tuple(sorted((u[:2],v[:2]))) for u,v in zip(path,path[1:])]
def check(d,t):
    P=cycle(d)
    i=len(P)//2-1;A,B=P[i:i+2]
    a,b=opposite(A),opposite(B)
    Q=cycle(d,b);y=Q.index(a)
    need(not set(P)&set(Q))
    need(A[0]==B[0]and A[1]==0 and B[1]==-1 and B[2]==2)
    # Close the complementary arc with the A-B edge.
    C=edges(Q[y:]+[b,a])
    left=edges(P[i+1:]+P[:i+1])
    right=edges(Q[:y+1])
    need(len(set(C+left+right))==len(P)+len(Q)==len(C+left+right))
    degree=Counter(z for k in C for z in k)
    need(all(v%2==0 for v in degree.values()))
    cut=set(C);vert={(x,y)for (x,y),(w,v)in cut if x==w}
    def face(x,y):return sum(j==y and w<=x for w,j in vert)%2
    def label(e):
        (x,y),(w,v)=e
        need(abs(w-x)+abs(v-y)==1 and e not in cut)
        need(face(x,y)==(face(x-1,y)if w==x else face(x,y-1)))
        return face(x,y)
    def shade(chain):
        for e,f in zip(chain,chain[1:]):
            need((e[0][0]==e[1][0])!=(f[0][0]==f[1][0]))
        value,=set(map(label,chain))
        return value
    h=shade(left);k=shade(right);need(h!=k)
    inside=set(p[:2]for p in Q[1:y])
    need(not inside.intersection(p[:2]for p in P))
    v=evaluate(d,t);need(v[6]==y and v[-1])
    return t,len(C),len(left),len(right),h,k
def boards():
    path=Path(__file__)
    (t,_,g),=iter_unpack('<QQ20064s',decompress(path.with_name('exchange40.gz').read_bytes()))
    yield t,g
    yield from iter_unpack('<Q20064s',decompress(path.with_name('prepare41.gz').read_bytes()))
if __name__=='__main__':
    print('clock cut home_edges arc_edges home_parity arc_parity')
    for t,g in boards():print(*check(bytearray(g),t))
