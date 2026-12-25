"""Verify the two historical paths and a conditional family on each background.
Run with Python 3.10 or later. No imports outside this folder and the standard library.
"""
from passage34 import (boards,words,site,step,pairs,constraints,edits,
                       check,C,W,Counter,family,Path,json)
from math import prod,comb

# Arc numbers on the path with the six optional squares removed (zero based).
ARCS=(7,14,102,262,265,286)
CELLS=((48,1),(49,5),(49,49),(-31,49),(-33,48),(-43,47))
def key(i):return site((*CELLS[i],0))
def spine(w,mask):
    w=list(w)
    for i in reversed(range(6)):
        if (mask>>i)&1:
            j=ARCS[i]+4*(mask%2**i).bit_count()
            del w[j:j+4]
    check(len(w)==289)
    return w
def make(base,mask):
    p=C;word=[]
    for j,h in enumerate(base):
        if j in ARCS:
            i=ARCS.index(j)
            check(p[:2]==CELLS[i])
            if (mask>>i)&1:
                r=p
                # Take the opposite turn, then three turns in the other sense.
                s=(h-p[2])%4
                for k in (-s,s,s,s):
                    g=(p[2]+k)%4
                    p=step(p,g);word.append(g)
                check(p[:2]==r[:2] and p[2]==(r[2]^2))
        p=step(p,h);word.append(h)
    check(p==W and len(word)==289+4*mask.bit_count())
    return word
def certify():
    ds,paths=boards()
    a,b=words(paths)
    check(len(list(family(paths,ds)))==64)
    base=spine(a,42)
    check(base==spine(b,21) and make(base,42)==a and make(base,21)==b)
    check(Counter(base)=={0:95,1:28,2:49,3:117})
    ks={key(i)for i in range(6)}
    check(len(ks)==6)
    for d,w in ((ds[0],b),(ds[1],a)):
        check({k for k,allowed in constraints(w).items() if d[k] not in allowed}==ks)
    results=[]
    for mask in range(64):
        w=make(base,mask)
        g=constraints(w)
        # Each visit constraint uses the starting digit plus visits so far.
        # For every unedited site both backgrounds must pass. For each
        # of the six free sites compute its entire permissible digit set.
        check(all(d[k] in v for k,v in g.items() if k not in ks for d in ds))
        allowed=[]
        for i in range(6):
            loop=(mask>>i)&1
            direct=set(range(1,5))if i%2==0 else {0,5,6,7,8,9}
            extra=set(range(5,10))if i%2==0 else {1,2,3}
            check(g[key(i)]==(extra if loop else direct))
            allowed.append(len(g[key(i)]))
        results.append((mask,len(w),prod(allowed)))
    check(sum(v for _,_,v in results)==9**6)
    for i in range(7):check(sum(n==289+4*i for _,n,_ in results)==comb(6,i))
    for i,(d,a) in enumerate(zip(ds,paths)):
        check([d[key(j)]for j in range(6)]==([4,3]*3 if not i else [5,5]*3))
        check([p for p,v,t in a]==poses(make(base,(42,21)[i])))
    return ds,paths,base,results
def poses(word):
    path=[C]
    for g in word:path.append(step(path[-1],g))
    return path
def single(ds,paths):
    for d,a in zip(ds,paths):
        c=Counter(row[-1]for row in edits(d,a))
        yield len(set(site(p)for p,_,_ in a[:-1])),c
def predict(d):
    # Start at C on the field left on first arrival at W. Stop before reading W.
    p=C;tr=[]
    while p!=W:
        check(p!=(0,0,0) and len(tr)<4096)
        k=site(p);c=d[k];tr.append((p,c));d[k]=(c+1)%10
        p=step(p,(p[2]+(3 if 1<=c<=4 else 1))%4)
    return tr
def transfer(ds,paths):
    d=ds[0].copy()
    first=predict(d)
    before=d.copy()
    forecast=predict(d)
    check(first==[(p,c)for p,c,_ in paths[0][:-1]])
    check(forecast==[(p,c)for p,c,_ in paths[1][:-1]])
    sites={site(p) for p,c in forecast}
    check(len(sites)==297 and all(before[k]==ds[1][k]for k in sites))
    check(sum(i!=j for i,j in zip(before,ds[1]))==777)
    # W is the stop pose, outside the forecast footprint.
    check(before[site(W)]==4 and ds[1][site(W)]==5)
    control=predict(d)
    check(len(control)==317)
    return len(sites),len(control)
def main():
    from squares import bridge,replay,GRAPHS
    from layouts import results as catalogue,minimal
    check(len(replay())==4 and len(bridge())==32)
    graphs=list(catalogue())
    check(len(graphs)==120 and len(set(row['truth']for row in graphs))==79)
    check([minimal(graphs,g)[:2]for g in GRAPHS]==[(4,1),(24,2)])
    print("Two home squares. All 32 physical and edited states checked against nine-pose graphs.")
    ds,paths,base,results=certify()
    print("Start again at the centre after the first passage. Predicted sites and third reset on copy",transfer(ds,paths))
    print("Two physical passages",len(base),"moves plus 3 squares each. All six changes necessary and sufficient for the opposite route on each background.")
    print("64 loop patterns and",sum(r[2]for r in results),"six-digit choices certified per background.")
    for (n,c),expected in zip(single(ds,paths),[(295,4,1171,30,1139),(297,5,1179,19,816)]):
        check(sum(c.values())==n*9 and (n,c['home'],c[301],c[297],c[305])==expected)
        check(not c['exit'] and not c['cap'])
        print(n*9,"single-cell changes. Home first",c['home'],"unchanged time",c[301],"different time",n*9-c['home']-c[301])
if __name__=='__main__': main()
