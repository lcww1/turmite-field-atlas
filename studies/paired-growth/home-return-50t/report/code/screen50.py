"""Two interval checks on the opening board, no writing replay or updated circuits."""
from span44 import *
from branch50 import variants
def static(d,p,z,L,loop):
    i=L.index(p)
    # Prefix and untravelled part of the original joined orbit.
    P=L[:i+1]+loop[:loop.index(z)]
    S=L[i+1:];before={idx(v)for v in P}
    # The opening swapped two exits which are both in the joined section.
    check(all(idx(v)!=idx(p)for v in S))
    age=Counter();sw={}
    for j,v in enumerate(S):
        site=idx(v)
        if site in sw:return 'revisit',j+1,-1
        c=(d[site]+age[site])%10
        age[site]+=1
        if c not in (0,4):continue
        if site not in before:
            sw[site]=j;continue
        check(opposite(v)in P)
        # Up to this step the physical route equals S, by the visit quotas.
        # The first changed departure on the rest of S either does not
        # exist, or routes back to the successor of an earlier switch.
        for k in range(j+1,len(S)):
            x=idx(S[k])
            if x not in sw:continue
            i0=sw[x]
            check(S[i0]==opposite(S[k]))
            if all(idx(e)not in sw for e in S[i0+1:j]):
                return 'insert',j+1,k-i0
            return 'intervening',j+1,-1
        return 'cut',j+1,0
    return 'home',len(S)+1,0
def screen(t,d):
    p=H;b=bytearray(d)
    for n in range(40128):
        if eligible(p) and b[idx(p)]in(0,4):
            q=ring(b,opposite(p))
            if H not in q:
                L=ring(b);loop=q[1:]+q[:1];z=loop[(len(loop)-1)//4]
                for arm,a in variants(b,p,t+n,L[L.index(p)+1:]):
                    label,delay,added=static(a,p,z,L,loop)
                    yield dict(opening=t+n,arm=arm,screen=label,when=delay,added=added)
        p=step(b,p,True)
        if p==H:return
    raise ValueError(t)
