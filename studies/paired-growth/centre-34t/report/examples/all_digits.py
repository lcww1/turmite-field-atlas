"""Enumerate all 10^6 six-site assignments on each of the two backgrounds.
Branches partition the allowed starting digits at a cell by the turn they
would make on the current visit. The program never merges states."""
from collections import Counter
from check import site,prod,step,C,W,certify,key,check,poses,make
H=(0,0,0)
def enumerate_fields(d,base):
    selectors={key(i):i for i in range(6)}
    masks={tuple(make(base,m)):m for m in range(64)}
    results=Counter()
    def fork(d,p,options,w):
        while True:
            if p==W or p==H or len(w)==4096:
                state='west' if p==W else 'home' if p==H else 'cap'
                m=masks.get(tuple(w),-1)
                results[state,len(w),m]+=prod(map(len,options))
                return
            k=site(p)
            if k in selectors:
                j=selectors[k]
                for turn in (-1,1):
                    # Options are current digits, advanced only on this branch.
                    ok=tuple((v+1)%10 for v in options[j] if (1<=v<=4)==(turn==-1))
                    if not ok:continue
                    new=options.copy();new[j]=ok
                    h=(p[2]+turn)%4
                    fork(d.copy(),step(p,h),new,w+[h])
                return
            v=d[k];d[k]=(v+1)%10
            h=(p[2]+(3 if 1<=v<=4 else 1))%4
            p=step(p,h);w.append(h)
    fork(d.copy(),C,[tuple(range(10))]*6,[])
    check(sum(results.values())==10**6)
    return results

def all_results():
    ds,paths,base,patterns=certify()
    for d in ds:
        r=enumerate_fields(d,base)
        check(all(r['west',n,m]==v for m,n,v in patterns))
        check(sum(v for (state,n,m),v in r.items()if m!=-1)==9**6)
        yield r

if __name__=='__main__':
    for r in all_results():
        by=Counter();counts=Counter()
        for (s,n,m),v in r.items():
            counts[s,m!=-1]+=v
            if s=='west':by[n]+=v
        print(counts,sorted(by.items())[:8], max(by),by[301],r['west',301,-1])
