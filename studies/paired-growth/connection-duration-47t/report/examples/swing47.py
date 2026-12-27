"""Independent replay of selected one-cell controls and full factorial contrasts.
Requires Python 3.10+ and the accompanying CSVs. No dependency on the C++ implementation.
"""
from hybrids47 import *
from strictPrefix47 import duration
from collections import defaultdict
ROOT=Path(__file__).parent
def table(name,rows):
    p=ROOT/(name+'47.csv')
    if '--write'in sys.argv:
        with p.open('w',newline='')as dest:
            w=csv.DictWriter(dest,list(rows[0]),lineterminator='\n')
            w.writeheader();w.writerows(rows)
    with p.open()as f:check(list(csv.DictReader(f))==[{k:str(v)for k,v in r.items()}for r in rows])
def experiment():
    f,g=two();js=[j for j in range(len(f))if f[j]!=g[j]]
    check(len(js)==13)
    with (ROOT/'hybrids47.csv').open()as f0:allrows=list(csv.DictReader(f0))
    cuts=[int(r['cut'])for r in allrows]
    check(len(cuts)==8192 and [int(r['mask']) for r in allrows]==list(range(8192)))
    bit=sum(1<<i for i,j in enumerate(js)if turn(f[j])!=turn(g[j]))
    groups=defaultdict(list)
    for m in range(8192):groups[m&bit].append(m)
    check(len(groups)==32 and all(len(v)==256 for v in groups.values()))
    # None of the 13 altered sites is visited before the opening.
    b=f.copy();p=H;head=[]
    for _ in range(JOIN-U):
        head.append(p);check(idx(p)not in js);p=step(b,p,True)
    check(p==O and b[idx(O)]==0 and idx(O)not in js and H not in head[1:])
    def hybrid(m):
        w=b.copy()
        for i,j in enumerate(js):
            if m>>i&1:w[j]=g[j]
        return w
    loops=ring(f,Z)
    check(len(loops)==32 and not set(map(idx,loops))&set(map(idx,head)))
    check(not set(js)&set(map(idx,loops)))
    classes=[];supported=correct=0
    for m,ids in sorted(groups.items()):
        d=hybrid(m)
        L=ring(d);i=L.index(O);Q=ring(d,opposite(O))
        check(Z in Q and len(Q)==32 and ring(d,Z)==loops and H not in Q)
        step(d,O,True)
        post=ring(d)
        check(post==L[:i+1]+Q[1:]+Q[:1]+L[i+1:] and post.index(Z)==395)
        k=post.index(Z)-i-1
        vals=[cuts[t] for t in ids];tested=0
        for t in ids:
            plan=duration(hybrid(t),L,i,Q)
            if not plan['supported']:continue
            tested+=1;supported+=1
            tick=next(z[1] for z in reversed(plan['breaks'])if z[0]<=k)
            correct+=int(tick==cuts[t])
        classes.append(dict(turn_mask=m,home=len(L),target_offset=k,durations=len(set(vals)),
                            minimum=min(vals),maximum=max(vals),supported=tested))
    print('Strict suffix supported and correct',supported,correct)
    print('Turn classes constant',sum(r['durations']==1 for r in classes),'of',len(classes))
    audit=[]
    for i,j in enumerate(js):
        pairs=[(u,u^(1<<i))for u in range(8192)if u&(1<<i)==0]
        ch=[(x,y)for x,y in pairs if cuts[x]!=cuts[y]]
        diff,x,y=max((abs(cuts[x]-cuts[y]),x,y) for x,y in ch)
        audit.append(dict(bit=i,site=key(j),base=f[j],edited=g[j],same_turn=int(turn(f[j])==turn(g[j])),
                          pairs=len(pairs),affected=len(ch),largest=diff,mask0=x,mask1=y,cut0=cuts[x],cut1=cuts[y]))
    table('effects',audit);table('classes',classes)
    # Independently inspect the two strongest single-site contrasts.
    chosen=[max((r for r in audit if r['same_turn']==n),key=lambda r:r['largest'])for n in (1,0)]
    details=[];witness=[];compare=[]
    for row in chosen:
        x,y=row['mask0'],row['mask1']
        states=[hybrid(m)for m in(x,y)]
        check(sum(a!=b for a,b in zip(*states))==1)
        traces=[]
        for m,d in zip([x,y],states):
            p=step(d,O,True);path=[];before=ring(d)
            check(Z in before)
            for k in range(1,40129):
                check(p!=H and p!=Z)
                v=p;c=d[idx(v)];path.append((v,c))
                p=step(d,v,True);after=ring(d)
                details.append(dict(mask=m,offset=k,x=v[0],y=v[1],heading='NESW'[v[2]],read=c,turn='L'if turn(c)else'R',
                                    linked_after=int(Z in after),length=len(after)))
                if Z not in after:break
            r=allrows[m];check([k,*v,c]==[int(r[j])for j in ['cut','x','y','h','digit']])
            small,removed=detours([v for v,c in path])
            witness.append(dict(mask=m,cut=k,site=v,digit=c,simple=len(small),erased=sum(removed)))
            traces.append(path)
        u,v=traces
        at=lambda f:next(i for i,(p,q)in enumerate(zip(u,v),1) if f(p)!=f(q))
        first,turns,site=at(lambda v:v[1]),at(lambda v:turn(v[1])),at(lambda v:v[0][:2])
        check(site==turns+1)
        compare.append(dict(mask0=x,mask1=y,first=first,pose=u[first-1][0],opposite=turns,
                             revisit=u[turns-1][0],diverge=site))
    table('sensitivity',compare);table('examples',witness);table('paths',details)
    print(*chosen,*compare,*witness,sep='\n')
if __name__=='__main__':experiment()
