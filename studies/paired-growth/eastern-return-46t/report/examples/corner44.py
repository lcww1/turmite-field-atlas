"""Local two-move test. Only the board just before the opening is used."""
from span44 import *

def square(d,p):
    x,y,h=p
    c=d[idx(p)]
    check(c in (0,4))
    r=1 if c==0 else -1
    fx,fy=D[h];sx,sy=D[(h+r)%4]
    first=x-fx,y-fy,(h-r)%4
    near=(x+sx,y+sy,(h+r)%4)
    b=(x+sx-fx,y+sy-fy,h)
    C=[d[idx(v)]for v in (b,first,p,near)]
    turn=lambda c:-1 if 1<=c<=4 else 1
    return (C[0]==4-c and turn(C[1])==r and turn(C[3])==r and C[3] not in (0,4)),[b,first,p,near,opposite(b)],C

def trace(t,d,jobs):
    """Compare the local prediction with orbit enumeration three writes later."""
    d=bytearray(d);p=H;results=[];history=[]
    for job in sorted(jobs,key=lambda r:r['opening']):
        u=job['opening']
        while t<u:
            history.append(p);p=step(d,p,True);t+=1
            check(p!=H)
        check(p==job['pose'])
        qualifies,key,col=square(d,p)
        R=ring(d);Q=ring(d,opposite(p));n=len(Q)
        check(n==job['size'] and H not in Q and p in R)
        g=d.copy();a=step(g,p,True)
        after=ring(g);check(len(after)==len(R)+n)
        v=step(g,a,True)
        if v==H or a==H:
            raise ValueError("Opening at trip boundary")
        second=ring(g)
        step(g,v,True)
        final=ring(g);new=ring(g,opposite(p))
        gains=len(new)-n if H not in new else ''
        lost=not set(Q).intersection(final)
        intact=set(Q)<=set(second)
        exact=lost and intact and gains==4 and set(Q)<=set(new)
        if qualifies:
            b,x,_,y,z=key
            j=R.index(b)
            check((a,v)==(y,z) and R[j:j+5]==key)
            check(after==R[:j+3]+Q[1:]+Q[:1]+R[j+3:] and after==second)
            check(final==R[:j+1]+R[j+5:])
            check(new==Q[:1]+[y,z,x,p]+Q[1:] and exact)
            check(job['first']==job['last']==2 and job['unbroken']==0)
        results.append(dict(opening=u,pose=p,n=n,colour=''.join(map(str,col)),
            square=int(qualifies),two=int(lost and intact),gain=gains,
            two_plus_four=int(exact),prior=len(R),joined=len(after),cut=len(final),
            physical_prefix=int(history[-2:]==key[:2])))
    return results
