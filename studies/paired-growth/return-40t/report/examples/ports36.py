"""All contact pairs induced by the measured rectangle. Python standard library.
Use the unbounded all-right exterior. The guard margin is checked, never wrapped.
All moves count from zero; N,E,S,W are 0,1,2,3."""
from collections import defaultdict,Counter
from itertools import product
from pathlib import Path
import json,hashlib,struct
RIGHT='RLLLLRRRRR'
SIZE=132*152
C=(44,0,2);W=(-45,46,3)
def need(t,*tag):
    if not t:raise ValueError(tag or 'invalid arc')
def ix(x,y):
    need(-55<=x<=76 and -76<=y<=75)
    return x+55+132*(y+76)
def loc(j):return j%132-55,j//132-76
def step(z,d):
    x,y,h=z
    k=(h+(1 if RIGHT[d]=='R' else -1))%4
    return x+(k==1)-(k==3),y+(k==0)-(k==2),k
def cost(d):return 1 if d==0 else 5-d if d<=4 else 11-d
def options(c,n):
    return [j for j in range(10) if all(RIGHT[(c+i)%10]==RIGHT[(j+i)%10]for i in range(min(n,6)))]
def choices(c,n):
    vs=options(c,n)
    return vs,[x for x in vs if RIGHT[(x+n)%10]!=RIGHT[(c+n)%10]]
def criterion(c,n):
    k=4 if 1<=c<=4 else 6
    return 10 if n==0 else k+1-n if n<=cost(c) else 1
def testDigits():
    for c,n in product(range(10),range(21)):
        z=[v for v in range(10)if all(RIGHT[(c+j)%10]==RIGHT[(v+j)%10] for j in range(n))]
        a,b=choices(c,n)
        need(a==z and len(a)==criterion(c,n) and bool(b)==(len(a)>1))
        if n and len(a)>1:need(min(len(b),len(a)-len(b))==1)
    need(all(len(options(c,6))==1 for c in range(10)))
def catalogue(d):
    need(len(d)==SIZE and max(d)<=9)
    paths=[];which={};index={};contact=defaultdict(list)
    def start(z):
        if z not in which:
            p=z;seq=[]
            while True:
                need(p not in which)
                which[p]=len(paths);index[p]=len(seq);seq.append(p)
                x,y,h=p
                need(-59<=x<=80 and -80<=y<=79 and (x+y-h)%2==0)
                p=step(p,d[ix(x,y)] if -55<=x<=76 and -76<=y<=75 else 0)
                if p==z:break
            paths.append(seq)
        return which[z]
    for k in range(SIZE):
        x,y=loc(k);h=(x+y)%2
        a=x,y,h;b=x,y,h+2
        u=start(a);v=start(b)
        if u==v:continue
        if u>v:u,v,a,b=v,u,b,a
        contact[u,v].append((k,index[a],index[b]))
    return paths,contact,which

def rotate(values,i):return values[i:]+values[:i]
def subsets(n):
    if n<=8:return range(1,1<<n)
    full=(1<<n)-1
    alt=sum(1<<j for j in range(0,n,2))
    return sorted({full,1,2,3,5,7,1<<(n-1),1<<(n//2),alt,full-alt,
                   full^1,full^3,full^5,full^7,1|(1<<(n//2)),full//7})
def section(seq,i,j):
    # strictly between distinguished positions in positive cyclic order
    return seq[i+1:j] if i<j else seq[i+1:]+seq[:j]
def checkpair(d,T,U,bridges,marks=None):
    n=len(bridges)
    need(n>0)
    a=sorted(bridges,key=lambda r:r[1]);b=sorted(bridges,key=lambda r:r[2])
    back=b[::-1];keys=[v[0]for v in a]
    need(rotate(back,back.index(a[0]))==a,'different cyclic orders',keys)
    need(len({RIGHT[d[k]] for k in keys})==1,'mixed turns',keys)
    pts={loc(k)for k in keys}
    if marks is None:
        p=next((v for v in T if v[:2]not in pts),None)
        q=next((v for v in U if v[:2]not in pts),None)
    else:p,q=marks
    test=p is not None and q is not None and p[:2]not in pts and q[:2]not in pts
    if test:
        ia=T.index(p);ib=U.index(q)
        a=sorted(a,key=lambda r:(r[1]-ia)%len(T))
        first=min(b,key=lambda r:(r[2]-ib)%len(U))
        split=a.index(first)+1
        group=(1<<split)-1
    else:split=-1
    lengths=[];together=0;iterations=0
    total=0
    for subset in subsets(n):
        chosen=[x for i,x in enumerate(a) if subset>>i&1]
        switches={loc(k)for k,i,j in chosen}
        expected=0;merged=False
        for z,(k,i,j) in enumerate(chosen):
            # B travels in reverse cyclic order from site z to site z-1.
            _,h,l=chosen[z-1]
            route=[T[i]]+section(U,j,l)+[U[l]]+section(T,h,i)
            expected+=len(route)
            # A second calculation literally follows every edited turn.
            v=route[0]
            for count,w in enumerate(route):
                need(v==w and (count==0 or v!=route[0]),'false circuit')
                x,y,_=v
                c=d[ix(x,y)] if -55<=x<=76 and -76<=y<=75 else 0
                if (x,y) in switches:c=1 if RIGHT[c]=='R' else 0
                v=step(v,c)
            need(v==route[0])
            if test and p in route and q in route:merged=True
        need(expected==len(T)+len(U))
        if test:
            need(merged==((subset&group)==subset or (subset&group)==0),'mark mismatch',n,subset)
            together+=int(merged)
        iterations+=1;total+=expected
    if test and n<=8:need(together==2**split+2**(n-split)-2)
    return split,iterations,total,together

def scan(d,allow=None):
    paths,contact,owner=catalogue(d)
    counts=Counter();band=Counter();best=None;focus=None
    for (i,j),links in contact.items():
        if allow is not None:links=[b for b in links if b[0] in allow]
        if not links:continue
        T,U=paths[i],paths[j];n=len(links)
        marks=None
        if {i,j}=={owner[C],owner[W]}:
            marks=(C,W) if owner[C]==i else (W,C)
        k,tests,steps,merged=checkpair(d,T,U,links,marks)
        if marks:focus=(len(T),len(U),n,k,tests,merged)
        band[n]+=1
        counts.update(dict(pairs=1,contacts=n,masks=tests,edges=steps,
              exhaustive=int(n<=8),marked=int(k!=-1),merged=merged,
              nonempty_marked=tests*int(k!=-1),multiple=int(n>=2),three_plus=int(n>=3)))
        if best is None or best['n']<n:
            best=dict(n=n,lengths=[len(T),len(U)],first=[T[0],U[0]],marks=k,
                      cells=sorted(loc(r[0])for r in links))
    return dict(counts=dict(counts),histogram=sorted(band.items()),longest=best,focus=focus)

def vector(d):
    return [x for x,y in struct.iter_unpack('<QQ',d)]
def freedom(a,b):
    need(len(a)==len(b)==SIZE)
    eligible=set();rows=Counter();wide=set()
    for i,(u,v) in enumerate(zip(a,b,strict=True)):
        n=v-u;need(n>=0)
        digits,alt=choices(u%10,n)
        need(len(digits)==criterion(u%10,n))
        if alt:
            wide.add(i)
            if n>0:eligible.add(i)
        rows[min(n,6),u%10,len(digits),len(alt)]+=1
    return eligible,wide,rows

def summary(item):
    c=item['counts']
    return c.get('pairs',0),c.get('masks',0),c.get('edges',0),item['longest']['n'] if item['longest'] else 0,item['focus']
if __name__=='__main__':
    testDigits()
    for r in json.loads((Path(__file__).parent/'tile35.json').read_text()):
        v=scan(bytes.fromhex(r['digits']))
        print(r['home'],summary(v),flush=True)
