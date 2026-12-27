"""Prospective test. Each answer comes from an opening board before its write.
No physical ledger or subsequent field is opened. The digit map stays read-only.
"""
from span44 import H,D,idx,step,ring,opposite,check
from links32 import compress,initial
from hashlib import sha256
LIMIT=4096
N=8

def variants(d,opening,t,tail):
    # Each copy preserves every initial turn and the opening digit.
    keys=list(dict.fromkeys(idx(z)for z in tail if z[:2]!=opening[:2]))[:16]
    yield 0,d
    for k in range(1,N+1):
        patch=bytearray(d)
        choices=sha256(('50T/'+str(t)+'/'+str(k)).encode()).digest()
        for j,b in zip(keys,choices):
            v=d[j]
            patch[j]=1+b%4 if 1<=v<=4 else (5+b%6)%10
        yield k,patch

def advice(d,L,i,Q):
    # Static bound, using only the pre-opening cycles. The first switch on
    # a prefix cell cuts if the actual departure still lies on a fixed
    # route to home. Here we record the weaker pre-contact revisit screen.
    extra=Q[1:]+Q[:1]
    Z=extra[(len(Q)-1)//4]
    pre=L[:i+1]+extra[:extra.index(Z)]
    prefix=set(pre)
    opening=L[i];tail=L[i+1:]
    def case(a):
        visits={opening[:2]:1};odd={opening[:2]:opening}
        p=tail[0];divergence=0;revisit=0;switched={opening[:2]}
        for n in range(1,LIMIT+1):
            if p==H:return ['home',n,divergence,revisit]
            if p==Z:return ['arrival',n,divergence,revisit]
            if abs(p[0])>90 or abs(p[1])>90:return ['outside',n,divergence,revisit]
            if not divergence and (n>len(tail) or p!=tail[n-1]):divergence=n
            x,y,h=p;cell=x,y;count=visits.get(cell,0)
            if not revisit and cell in switched:revisit=n
            digit=(initial(a,p)+count)%10
            visits[cell]=count+1
            if digit in (0,4):
                q=opposite(p)
                if p in prefix or q in prefix:
                    if p in prefix and q in prefix:action='shorten'
                    else:
                        other=q if p in prefix else p
                        # Collapse unchanged arcs of the ORIGINAL pre-opening
                        # field. Each previously reversed exit pair survives
                        # precisely when its site changed an odd number of times.
                        keep={H,Z,p,q}
                        for z in odd.values():keep.update((z,opposite(z)))
                        jump=compress(a,keep)
                        for z in odd.values():
                            w=opposite(z);jump[z],jump[w]=jump[w],jump[z]
                        v=H;linked=False;found=False
                        for _ in range(len(jump)):
                            v=jump[v][0]
                            if v==Z:linked=True
                            if v==other:found=True
                            if v==H:break
                        check(v==H and linked)
                        action='cut' if found else 'insert'
                    return [action,n,divergence,revisit,x,y,h,digit]
                switched.add(cell)
                if cell in odd:del odd[cell]
                else:odd[cell]=p
            nh=(h+(-1 if 1<=digit<=4 else 1))&3
            p=x+D[nh][0],y+D[nh][1],nh
        return ['limit',LIMIT,divergence,revisit]
    return Z,case
def plan(d,p,t):
    L=ring(d);Q=ring(d,opposite(p));i=L.index(p)
    check(H not in Q and i+1<len(L))
    z,case=advice(d,L,i,Q)
    return dict(z=list(z),calls=[case(a)for k,a in variants(d,p,t,L[i+1:])])
