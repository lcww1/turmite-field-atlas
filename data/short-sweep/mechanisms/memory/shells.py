"""Enumerate ALL sufficiently late site histories, grouped by physical shell.
Usage: python3 -B shells.py /path/to/decisions [1/12 or 1/4].
"""
from collections import defaultdict,Counter
from fractions import Fraction as Q
from pathlib import Path
import sys,csv,json
if not __debug__: raise RuntimeError("Assertions required")
BASE=Path(sys.argv[1])/'expansion'
sys.path.insert(0,str(BASE/'source'))
from polygon import prepare

def run(e):
    name=e['source']
    short=e['shortest']
    ex=json.loads((BASE/'inputs/forks'/(name+'.json')).read_text())
    assert name==ex['word'] and len(name)==21
    _,pieces,F,J=prepare(ex)
    q=abs(ex['delta'][0])
    B=max(max(abs(x),abs(y)) for r,s,P in pieces for x,y,old in P)
    K=(B+q-1)//q
    L=K+1
    N=10*L+20
    assert q*N > max(ex['radius'],int(e['radius']))
    # Shell n consists of sites with max norm in [qn, q(n+1)).
    # Cover open sides by c=(axis,sign,normal remainder,tangential remainder)
    # and L <= h < n-L. The complement consists of fixed-distance corner rays.
    sides=defaultdict(list)
    corners=defaultdict(list)
    def offset(k):
        return k*F+J*k*(k-1)//2
    def corner(r,x,y,A,I,col):
        # Site m*r+(x,y). Choose n so max norm has quotient n on division by q.
        sx,sy=r[0]//q,r[1]//q
        k=-(max(sx*x,sy*y)//q)
        u,v=x+k*r[0],y+k*r[1]
        assert abs(k)<=K and max(abs(u),abs(v))<N*q
        corners[sx,sy,u,v].append((A+k*J,I+A*k+offset(k),col))
    a=f=0
    for r,s,steps in pieces:
        P=len(steps)
        assert abs(r[0])==abs(r[1])==q
        if s is None:
            for j,(x,y,old) in enumerate(steps):
                corner(r,x,y,a,f+j,old)
            f+=P
            continue
        assert abs(s[0])==abs(s[1])==q and sum(i==j for i,j in zip(r,s))==1
        axis=0 if r[0]==s[0] else 1
        sign=r[axis]//q
        forward=r[1-axis]==-q
        dx,dy=s[0]-r[0],s[1]-r[1]
        for j,(x,y,old) in enumerate(steps):
            b=(x,y)
            w,d=divmod(sign*b[axis],q)
            k=-w
            # In the central strip use m=n+k, tangent=-qn+2qh+rem.
            o,rem=divmod(b[1-axis]+k*r[1-axis],2*q)
            if forward: # copy = h-o
                first,last=L-o,L+k+o
                extra,coeff,const=0,P,-P*o
            else:       # copy = n-h+o
                first,last=L+1+o,L+k-o-1
                extra,coeff,const=P,-P,P*o
            assert min(first,last)>=0 and first+last==k+2*L and abs(k)<=K
            sides[axis,sign,d,rem].append((k*J+a+extra,coeff,offset(k)+f+a*k+j+const,old))
            for i in range(first):
                corner(r,x+i*dx,y+i*dy,a,f+j+i*P,old)
            for i in range(1,last+1):
                corner(s,x-i*dx,y-i*dy,a+P,f+j-i*P,old)
        a+=P
    assert (f,a)==(F,J)
    assert sum(map(len,sides.values()))==J
    # Each nonzero gap for a site is A*n+H*h+I. Its final time is
    # T_n + a*n + c*h + i. Track both the short and original alphabets.
    words=[short,name]
    best={w:{'interior':(-1,), 'corner':(-1,)} for w in words}
    hist={w:Counter() for w in words}
    # Coefficients of the sum of lags ending on sites in a single shell.
    load={w:[0,0,0] for w in words}
    dist=Counter()
    atoms=[]
    def record(key,line,side):
        if side:
            line.sort(key=lambda p: p[0]*N+p[1]*L+p[2])
        else:
            line.sort()
        for rank,event in enumerate(line):
            if side: A,C,I,old=event
            else: A,I,old=event; C=0
            assert old==rank%len(name) and short[rank%len(short)]==name[old]
            if rank==0:
                if side:dist[0,0]+=1
                prev=(A,C,I)
                continue
            a,c,i=A-prev[0],C-prev[1],I-prev[2]
            prev=A,C,I
            # Minimum over this whole cone is at one of the two end strips at N.
            assert a>=0 and a+c>=0
            assert min(a*N+c*L+i,a*N+c*(N-L-1)+i)>0
            if side:
                assert old and rank<len(short)
                dist[min(a,a+c),max(a,a+c)]+=1
                if a>0 and c==0:
                    atoms.append((a,i,A,C,I))
            for w in words:
                if rank%len(w)==0:continue
                # Evaluate the larger endpoint at a fixed distance from the corner.
                m,b=(a,i+c*L) if c<=0 else (a+c,i-c*(L+1))
                group='interior' if side else 'corner'
                if (m,b)>best[w][group][:2]:
                    best[w][group]=(m,b,key,rank,(A,C,I),(a,c,i))
                if side:
                    # Twice sum_{h=L}^{n-L-1}(a*n+c*h+i).
                    load[w][0]+=2*a+c
                    load[w][1]+=2*i-c-2*L*(2*a+c)
                    load[w][2]-=2*L*(2*i-c)
                else:
                    hist[w][m]+=1
                    load[w][1]+=2*m
                    load[w][2]+=2*b
    for key,line in sides.items(): record(key,line,True)
    for key,line in corners.items():
        sx,sy,u,v=key
        assert 0<=max(sx*u,sy*v)<q
        # Exclude aliasing with any side. Tangential coordinates on a side
        # belong to [-qn+2qL, qn-2qL). Each ray's signs persist for n>=N.
        assert not (0<=sx*u<q and (sy*v<=-2*q*L if sy<0 else sy*v< -2*q*L))
        assert not (0<=sy*v<q and (sx*u<=-2*q*L if sx<0 else sx*u< -2*q*L))
        record(key,line,False)
    assert sum(dist.values())==J and Q(len(sides),J)==Q(e['rate'])
    # Threshold z = a / sqrt(J/2) at the nonzero atom. Compare J*lag^2
    # to 2*a^2*t, using a rational fraction of the interval for each family.
    def fraction(b,c,d):
        if c==0: return Q(int(b>0 or (b==0 and d>0)))
        if c<0:return fraction(b+c,-c,d)
        return min(Q(1),max(Q(0),Q(b+c,c)))
    assert len({u[0] for u in atoms})==1
    atom=atoms[0][0]
    assert max(t for l,t in dist)==atom
    print(short,'F J q B K L N', F,J,q,B,K,L,N,'sides',len(sides),'corners',len(corners),flush=True)
    print('interior',sorted(dist.items()),'corner contacts',sum(map(len,corners.values())))
    summary=dict(short=short,original=name,F=F,J=J,q=q,B=B,K=K,L=L,N=N,sides=len(sides),corners=len(corners),
                 distribution=[(*k,v) for k,v in sorted(dist.items())],atom=atom,results={})
    def positive_count(b,c,d,n):
        # Integral h in L..n-L-1. Reflect an interval with negative slope.
        if c<0: return positive_count(b+c,-c,d-c,n)
        if c==0:return (n-2*L)*int(b*n+d>0)
        first=(-b*n-d)//c+1
        return max(0,n-L-max(L,first))
    for w in words:
        T0=0 if w==short else ex['first'][0]
        at=sum(fraction(2*J*a*i-a*a*(2*F-J+2*A),-2*a*a*C,J*i*i-2*a*a*(I+T0))
               for a,i,A,C,I in atoms)/J
        assert load[w][0]==sum((x+y)*v for (x,y),v in dist.items())
        print('rule',w,'maximum',best[w], 'atom strict',at,'twice load', load[w])
        print('nonzero slopes',sorted(hist[w].items())[-8:])
        audit={}
        for n in (500,1024,10**5,10**9,10**14):
            k=sum(positive_count(2*J*a*i-a*a*(2*F-J+2*A),-2*a*a*C,J*i*i-2*a*a*(I+T0),n)
                  for a,i,A,C,I in atoms)
            audit[n]=str(Q(k,J*(n-2*L)))
        assert abs(Q(audit[10**14])-at)<Q(1,10**7)
        summary['results'][w]=dict(best=best[w],strict=str(at),atom_part_at_shell=audit,twice_load=load[w],corner_slopes=sorted(hist[w].items()))
    Path('shell-'+str(len(short))+'.json').write_text(json.dumps(summary,indent=2)+'\n')
for e in csv.DictReader((BASE/'output/forks.csv').open()):
    if e['rate'] in ('1/12','1/4') and (len(sys.argv)<3 or e['rate']==sys.argv[2]):run(e)
