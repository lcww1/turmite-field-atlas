"""Generate linear queries from the ordinary and exceptional split words.
Requires only Python 3 plus the z3 command line for checking."""
from collections import defaultdict,Counter
from pathlib import Path
import subprocess,sys,hashlib,csv,itertools
from gap import gaps
class F(tuple):
    def __new__(self,*args):return tuple.__new__(self,args)
    def __add__(self,u):return F(*(x+y for x,y in zip(self,asf(u))))
    __radd__=__add__
    def __sub__(self,u):return self+(-asf(u))
    def __rsub__(self,u):return asf(u)-self
    def __mul__(self,x):return F(*(v*x for v in self))
    __rmul__=__mul__
    def __neg__(self):return self*(-1)
    def text(self):
        terms=[]
        for n,k in zip(self,['1','n','a','b','c']):
            if not n:continue
            s=str(abs(n)) if k=='1' else k if abs(n)==1 else f'(* {abs(n)} {k})'
            terms.append('(- '+s+')' if n<0 else s)
        return '0' if not terms else (terms[0] if len(terms)==1 else '(+ '+' '.join(terms)+')')
    def at(self,row):return sum(x*y for x,y in zip(self,(1,*row)))
def asf(v):return v if isinstance(v,F) else F(v,0,0,0,0)
N,A,B,C=(F(*(int(i==j) for i in range(5))) for j in range(1,5))
def template(mode):
    totals=(N-2,N-4,N-6) if mode==21 else (N-5,N-4,N-2)
    allg=gaps(N,mode,A,B,C)+gaps(N,mode,*(z-v for z,v in zip(totals,[A,B,C])))
    p=sum(allg)+len(allg)
    assert p==(56*N-52 if mode==21 else 80*N-68)
    x=y=h=0
    t=asf(0);data=defaultdict(list)
    for i,l in enumerate(map(asf,allg)):
        assert all(z%4==0 for z in l[1:])
        r=l[0]%4
        q=F(*(z//4 for z in l))
        data[x+y,x%2].append((x,t,asf(1),i,0))
        h=(h+1)%4
        x+=(0,1,0,-1)[h];y+=(1,0,-1,0)[h]
        t+=1
        xx,yy,hh=x,y,h
        for j in range(4):
            size=q+int(j<r)
            if size!=asf(0):data[xx+yy,xx%2].append((xx,t+j,size,i,j+1))
            hh=(hh-1)%4
            xx+=(0,1,0,-1)[hh];yy+=(1,0,-1,0)[hh]
            if j+1==r:x,y,h=xx,yy,hh
        t+=l
    assert t==p and h==0 and abs(x)==2 and x==-y
    out=[]
    for diag,row in sorted(data.items()):
        line=sorted(row,key=lambda u:-u[0]//x) if x<0 else sorted(row,key=lambda u:-u[0]//x)
        preceding=asf(0)
        for j,(z,t,c,i,r) in enumerate(line):
            if j:
                for j0 in range(j-1,-1,-1):
                    zz,tt,cc,ii,rr=line[j0]
                    middle=sum([a[2] for a in line[j0+1:j]],asf(0))
                    if any(a[2]==asf(1) for a in line[j0+1:j]):break
                    gap=p*((zz-z)//x)+t-tt-4*(cc-1)
                    out.append((diag,(ii,rr),(i,r),cc,c,middle,preceding,gap))
            preceding+=c
    return totals,out
def active(z):
    diag,src,dst,c,d,middle,rank,gap=z
    # All emitted later-group ranks lie in [0, 8n)
    # (also checked independently below). First member of the later group.
    return '(and (> '+c.text()+' 0) (> '+d.text()+' 0) (= '+middle.text()+' 0) (distinct '+rank.text()+' 0 n '+' '.join(f'(* {j} n)' for j in range(2,8))+'))'
def query(mode,kind,target,witness=()):
    limits,items=template(mode)
    q=['(set-logic QF_LIA)']+['(declare-const '+v+' Int)' for v in 'nabc']
    q+=['(assert (>= n 7))']+['(assert (and (>= '+v+' 0) (<= '+v+' '+lim.text()+')))' for v,lim in zip('abc',limits)]
    q+=['(assert (= '+v+' '+expr.text()+'))' for v,expr in zip('abc',witness)]
    if kind=='range':
        terms=set()
        for z in items:
            for cnt in z[3:6]:terms.add('(< '+cnt.text()+' 0)')
            rank=z[-2].text()
            terms.update(['(< '+rank+' 0)','(>= '+rank+' (* 8 n))'])
        q+=['(assert (or '+' '.join(sorted(terms))+'))']
    else:
        comp='>' if kind=='max' else '>='
        test='(or '+' '.join('(and '+active(z)+' ('+comp+' '+z[-1].text()+' '+target.text()+'))' for z in items)+')'
        q+=['(assert '+(test if kind=='max' else '(not '+test+')')+')']
    return '\n'.join(q+['(check-sat)'])+'\n'
def launch(i,text):
    p=Path('queries')/(i+'.smt2')
    p.write_text(text)
    a=subprocess.check_output(['z3',p],text=True,timeout=90).strip()
    print(i,a,flush=True)
    if a=='sat':
        m=subprocess.check_output(['z3','-in'],text=True,input=text+'(get-value (n a b c))\n')
        print(m.strip())
    return a
if __name__=='__main__':
    Path('queries').mkdir(exist_ok=True)
    for m,low,high in [(21,32*N-28,48*N-60),(29,44*N-32,52*N-72)]:
        for kind,z in [('range',asf(0)),('min',low),('max',high)]:
            launch(str(m)+kind,query(m,kind,z))

