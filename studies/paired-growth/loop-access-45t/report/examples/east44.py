"""Two eastward openings, the intervening preparation and an exact delay.
Python 3.10+. Needs east44.gz, corner44.py and span44.py only."""
from corner44 import *
from itertools import product
W=43130053068580
U=43168028516216
V=U+444
Z=(48,7,1)
Y=(46,3,1)
E=(45,4,1)
K=[H,(40,1,1),(40,1,3),(40,-2,2),(40,-2,0),(43,0,1),(43,0,3),
   (43,-1,2),(43,-1,0),Y,(46,-4,2)]
J=[(1,179),(5,6),(3,13),(2,7),(0,180),(9,6),(7,1),(10,6),(4,6),(6,6),(8,6)]

def boards():
    return dict(iter_unpack('<Q20064s',decompress(Path(__file__).with_suffix('.gz').read_bytes())))

def switches(d):
    # Contract from each marked pose to its next marked pose, counting moves.
    for p,(i,n) in zip(K,J,strict=True):
        z=p
        for j in range(n):
            z=step(d,z)
            check((z in K)==(j==n-1))
        check(z==K[i])
    check([d[idx(K[i])]for i in (1,3,5,7)]==[2,2,1,1])
    rows=[]
    for a,b,c,e in product((False,True),repeat=4):
        f=d.copy();arc=J.copy()
        for keep,j in zip((a,b,c,e),(1,3,5,7)):
            if not keep:
                f[idx(K[j])]=0
                arc[j],arc[j+1]=arc[j+1],arc[j]
        path=ring(f)
        r=i=0
        order=[]
        while True:
            check(r<len(path) and path[r]==K[i])
            order.append((i,r))
            i,n=arc[i];r+=n
            if i==0:break
        check(r==len(path) and [K[j]for j,_ in order]==[z for z in path if z in K])
        # Four independent edits are frozen controls, not four independent
        # choices allowed on a reflected physical home board.
        eta=(191 if a else 211) if (a or b) and c else None
        check((path.index(Y)if Y in path else None)==eta)
        check((K[10] in path)==((a or b)and e))
        check((K[5]in path)==(a or b))
        rows.append(dict(upper40=int(a),lower40=int(b),upper43=int(c),lower43=int(e),
            arrival=''if eta is None else eta,home_length=r,route=' '.join('%d@%d'%q for q in order)))
    return rows

def episode(u,d,clock,incoming,n,lengths):
    sw,rows,physical,f,close=replay(u,d)
    rec=next(r for r in trace(u,d,rows)if r['opening']==clock)
    check(rec['square']==1 and rec['two_plus_four']==1 and rec['n']==n)
    check(tuple(rec[x] for x in ('prior','joined','cut'))==lengths)
    check(rec['physical_prefix']==int(n==28))
    check(physical[clock-u]==incoming and Z not in physical)
    # Follow the actual walk one write at a time, re-enumerating frozen access.
    b=d.copy();pc=H;route=[];opens=[]
    for i,v in enumerate(physical):
        check(pc==v)
        c=b[idx(v)]
        pc=step(b,v,True)
        if c in (0,4):
            R=ring(b)
            if Z in R:
                opens.append(u+i)
                route=R[R.index(v):R.index(Z)+1]
            if u+i==clock+2:
                check(len(ring(b,Z))==n+4 and Z not in R)
    check(opens==[clock] and len(route)==(7 if n==24 else 13))
    check(b==f and pc==H and len(ring(f,Z))==n+4 and Z not in close)
    print('Departure',clock,'at',incoming,'connects',n,'poses. Cut at',clock+2,
          'at',physical[clock-u+2],'. New loop size',n+4)
    print('Frozen path to column 48',route)
    return f,physical,route,rec

def verify():
    src=boards()
    a=42384074790152
    _,_,P,b,_=replay(a,src[a])
    check(len(P)==788)
    g,L,short,old=episode(a+788,b,42384074791213,E,24,(600,624,596))
    d=bytearray(src[W])
    check(ring(d,Z)==ring(g,Z))
    sw,rows,P,f,C=replay(W,d)
    r=next(q for q in rows if q['opening']==W+215)
    check((r['size'],r['unbroken'],r['at_home'],r['first'],r['last'])==(20,0,0,5,15))
    check(len(P)==436 and P[215]==K[1] and P[220]==K[3])
    h=bytearray(src[U])
    check([d[idx(v)]for v in K[1:9:2]]==[0,0,0,0])
    check([h[idx(v)]for v in K[1:9:2]]==[1,1,0,0])
    check(ring(h,Z)==ring(d,Z) and ring(h,K[6])==ring(d,K[6]))
    sw,rows,P,f,C=replay(U,h)
    r=next(q for q in rows if q['opening']==U+221)
    check((r['size'],r['unbroken'],r['at_home'])==(12,12,12))
    check(len(P)==444 and P[215]==K[1] and P[221]==K[5])
    check(len(C)==396 and C[185]==K[5] and C[191]==Y and C[196]==(44,0,2))
    print('The preparatory circuit opens at',U+221,'and all twelve poses survive to home.')
    controls=switches(f)
    print('Checked',len(controls),'turn settings against the uncompressed frozen board.')
    b,L,long,new=episode(V,f,V+191,Y,28,(444,472,440))
    check(long[-7:]==short and L==C and len(ring(b))==4)
    print('The final six moves of the two frozen routes coincide. Neither delivered a physical visit.')
    return controls,old,new
if __name__=='__main__':verify()
