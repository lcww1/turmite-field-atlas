"""Two matched contrasts and a preserving example, replayed from 41 trillion.
Requires only Python 3.10+, seam41.py and order42.gz in this directory.
"""
from seam41 import H,idx,cycle,opposite,step,need,Path,decompress
from itertools import product
START=41*10**12
CASES={
41000000092036:(12,28,11,2,False),
41000000155476:(28,12,3,6,False),
41000000205036:(20,108,3,4,True),
41000000388156:(28,12,3,2,False),
41000001166244:(20,108,3,2,False)}
def initial():
    return bytearray(decompress(Path(__file__).with_suffix('.gz').read_bytes()))
def samples():
    d=initial();p=(2,-2,2);now=START
    for time in CASES:
        while now<time:
            p=step(d,p,True);now+=1
        need(p==H)
        yield time,d.copy()
def mark(P,Q,switches):
    # List upper departure positions belonging to each secondary pair.
    locations=[]
    for j in switches:
        a=P[j];z=opposite(a)
        locations.append(((0,j),(0,P.index(z))if z in P else (1,Q.index(z))))
    return locations
def matrix(pairs):
    def row(i):
        return [int(i==j)^sum(1 for a,x in pair for b,y in pairs[i]if a==b and x<y)%2
                for j,pair in enumerate(pairs)]
    return [row(i)for i in range(len(pairs))]
def solutions(mat):
    return [d for d in product((0,1),repeat=len(mat))
        if all(sum(x*y for x,y in zip(row,d))%2==0 for row in mat)]
def split(P,d):
    # Resolve reads on a copy before evaluating any intermediate cycle.
    f=d.copy();p=H;flips=[]
    for j,v in enumerate(P):
        need(v==p)
        if f[idx(v)] in (0,4):flips.append(j)
        p=step(f,v,True)
    need(p==H)
    return f,flips
def analyse(t,d):
    P=cycle(d);n=len(P);i=n//2-1;A,B=P[i:i+2]
    a,b=opposite(A),opposite(B);Q=cycle(d,b);m=len(Q);y=Q.index(a)
    need(not set(P)&set(Q))
    final,sw=split(P,d)
    need(i in sw and i+1 in sw and len(sw)==6 and len({idx(P[j])for j in sw})==6)
    need(all(opposite(P[j])in set(P)|set(Q)for j in sw))
    start=next(j for j,q in enumerate(Q)if q[1:]==(0,0))
    upper=Q[start:start+m//2];need(a in upper and y==2*upper.index(a)+1)
    where=mark(P,upper,[j for j in sw if j<i]);need(len(where)==2)
    need(all(x<len(P)//2 if l==0 else x<len(upper)for pair in where for l,x in pair))
    # The reduced test uses only home positions after the membership check.
    # For two upper pairs the matrix is at most one by one if balanced.
    def same_turn(x):
        return (d[idx(P[x])] in (0,5,6,7,8,9))==(d[idx(A)] in (0,5,6,7,8,9))
    same=[pair for pair in where if same_turn(pair[0][1])]
    opp=[pair for pair in where if not same_turn(pair[0][1])]
    need(all(q[1][0]==0 for q in opp))
    balanced=len(same)==len(opp)
    bit=None
    if balanced:
        left,right=sorted(x for h,x in opp[0])
        bit=sum(left<x<right for h,x in same[0]if h==0)%2
    mat=matrix(where);sol=solutions(mat)
    p=len(sol).bit_length()-1;need(1<<p==len(sol))
    count=2+2*p;away=bool((p+len(where))%2)
    ready=count==2 and not away
    need(ready==(balanced and bit==1))
    # Direct check using the actual intermediate board, after prediction.
    tmp=final.copy()
    for v in (A,B):tmp[idx(v)]=d[idx(v)]
    remaining=set(P)|set(Q);pieces=[]
    while remaining:
        q=cycle(tmp,min(remaining));need(set(q)<=remaining)
        remaining.difference_update(q);pieces.append(q)
    home=cycle(tmp);other=cycle(tmp,b)
    need(len(pieces)==count and (A not in home)==away and a in other and H not in other)
    need(other[:y+1]==Q[:y+1])
    need((n,m,y,count,away)==CASES[t])
    sizes=sorted(map(len,pieces))
    if ready:
        need(len(cycle(final))==n+m-y-1 and len(cycle(final,B))==y+1)
    return dict(t=t,n=n,m=m,y=y,pairs=where,matrix=mat,upper_loops=p,
        balanced=balanced,bit=bit,home_with_A=not away,intermediate=sizes,ready=ready,preserved=ready and y+1==n)
if __name__=='__main__':
    for time,d in samples():print(analyse(time,d))
