"""Evaluate the non-middle switches first on the frozen successor map.
The physical reads are always evaluated in their original order.
Requires seam41.py, prepare41.gz and the 40T example exchange40.gz.
"""
from seam41 import *
from struct import iter_unpack
def evaluate(d,t):
    P=cycle(d);n=len(P);i=n//2-1
    final=d.copy();p=H;sw=[]
    for j,v in enumerate(P):
        need(v==p)
        if final[idx(v)] in (0,4):sw.append(j)
        p=step(final,p,True)
    need(p==H and i in sw and i+1 in sw and len(sw)>2)
    A,B=P[i:i+2];a,b=opposite(A),opposite(B)
    Q=cycle(d,b);m=len(Q)
    need(a in Q and not set(P)&set(Q))
    base=set(P)|set(Q)
    need(len({idx(P[j])for j in sw})==len(sw))
    need(all(opposite(P[j]) in base for j in sw))
    tmp=final.copy()
    for v in (A,B):tmp[idx(v)]=d[idx(v)]
    S=cycle(tmp);T=cycle(tmp,b)
    need(A in S and B in S and a in T)
    need(set(S)|set(T)==base and not set(S)&set(T))
    pos=S.index(A);need(S[pos+1]==B)
    y=T.index(a)
    exp=S[:pos+1]+T[y+1:]+[b]+S[pos+2:]
    piece=[B]+T[1:y+1]
    need(cycle(final)==exp and cycle(final,B)==piece)
    need(set(exp)|set(piece)==base and not set(exp)&set(piece))
    need((len(exp)==m)==(1+y==n)==(len(piece)==n))
    return (t,n,m,len(sw),len(S),len(T),y,len(exp),len(piece),int(T[:y+1]==Q[:Q.index(a)+1]))
def cases():
    path=Path(__file__)
    (t,_,g),=iter_unpack('<QQ20064s',decompress(path.with_name('exchange40.gz').read_bytes()))
    yield evaluate(bytearray(g),t)
    for t,d in iter_unpack('<Q20064s',decompress(path.with_suffix('.gz').read_bytes())):
        yield evaluate(bytearray(d),t)
if __name__=='__main__':
    print('home n m switches intermediate_home intermediate_second arc final_home detached identical_arc')
    for row in cases():print(*row)
