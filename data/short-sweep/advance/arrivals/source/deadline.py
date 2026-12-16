"""Integral upper bounds on waits to a new site and to a new side.

Only the known current domain and departure residues are inputs.
Every edge variable begins unbounded, except edges crossing the boundary.
No simulation-derived upper bound seeds the inequalities.
"""
from functools import lru_cache
import csv
from pathlib import Path
from itertools import product
import sys

if not __debug__:raise SystemExit("Run with assertions enabled")
D=((0,1),(1,0),(0,-1),(-1,0))
C={(0,0),(-1,0),(-1,-1),(0,-1)}
CASES=['22','23','24','23-old','23-late','23-mid','23-cap']

def neighbour(p,h):
    return p[0]+D[h%4][0],p[1]+D[h%4][1]

def states(path):
    with path.open() as source:
        while line:=source.readline():
            r,t,x,y,h,k=map(int,line.split())
            g={}
            for _ in range(k):
                i,j,c=map(int,source.readline().split())
                assert c>0 and (i,j) not in g
                g[i,j]=c
            assert len(g)==k and sum(g.values())==t and (x+y)%2==t%2
            assert h==(2*r-t)%4
            yield (r,t,x,y,h),g

def read(folder,name):
    if name=='23-mid':
        # The last arrival of the first burst, reached by 105 literal steps.
        (r,t,x,y,h),g=read(folder,'23-late')
        for _ in range(105):
            z=g.get((x,y),0)
            g[x,y]=z+1
            right=z%23 in (1,21)
            r+=right
            t+=1
            h=(h+(1 if right else -1))%4
            x,y=neighbour((x,y),h)
        assert (r,t,x,y,h)==(471501431038,5422266454098,-23,-1,2) and (x,y) not in g
        assert len(g)==1887
        return (r,t,x,y,h),g
    if name=='23-cap':return list(states(folder/'data/23-late.state'))[-1]
    return next(states(folder/'input'/f'{name}.seed'))

def rectangle(grid):
    X,Y=zip(*grid)
    return list(product(range(min(X),max(X)+1),range(min(Y),max(Y)+1)))

def output(n,phase,incoming):
    return (incoming+(1 if phase%n in (1,n-2) else -1))%4

@lru_cache(None)
def lower(n,phase,turn):
    # F(k) is the least number of required opposite-turn symbols among k visits.
    # Index base 0 in op: F(op[i])=i, F(op[i]+1)=i+1.
    profiles=[]
    for a in (range(n) if phase<0 else [phase]):
        f=[0]
        for i in range(n):
            f.append(f[-1]+(output(n,a+i,0)==turn))
        profiles.append(f)
    minst=tuple(map(min,zip(*profiles)))
    op=tuple(j for j in range(n) if minst[j+1]>minst[j])
    assert len(op)==minst[-1] and all(minst[j]==i for i,j in enumerate(op))
    return op,minst

class Domain:
    def __init__(self,n,pt,grid,side):
        self.n=n
        _,_,x,y,h=pt
        g=grid.copy();g.setdefault((x,y),0)
        self.N=sorted(rectangle(g) if side else g)
        index={z:i for i,z in enumerate(self.N)}
        count=len(index)
        self.edge=[None]*(4*count)+[0]
        self.reads=[None]*count
        self.phases=[g.get(p,0)%n for p in self.N]
        self.border={}
        self.terms=[]
        for i,p in enumerate(self.N):
            a=sum(p)%2
            outside={j for j in (a+1,(a+3)%4) if neighbour(p,j) not in index}
            for j in outside:self.edge[4*i+j]=0
            if outside:
                self.border[i]=outside
                for d in (a,a+2):
                    if neighbour(p,d+2) in index or (p==(x,y) and h==d):self.terms.append((i,d))
        self.pairs=[]
        for sx,sy in ((1,1),(-1,-1),(1,-1),(-1,1)):
            for p in sorted(self.N,key=lambda z:(sx*z[0]+sy*z[1],z)):
                a=sum(p)%2
                d=(0 if sy>0 else 2) if a==0 else (1 if sx>0 else 3)
                j=(3 if sx>0 else 1) if a==0 else (2 if sy>0 else 0)
                def incoming(direction):
                    z=neighbour(p,direction+2)
                    return 4*index[z]+direction if z in index else -1
                i=index[p]
                self.pairs.append((i,d,incoming(d),4*i+j,incoming((d+2)%4),4*i+(j+2)%4,
                    int(p==(x,y) and h==d),int(p==(x,y) and h!=d),(d-j)%4))
        assert self.terms and self.border

        self.start=x,y
        self.axes=[]
        # Each directed edge crosses one cut in each diagonal family,
        # and one among the horizontal and vertical families together.
        for fx,fy in ((1,0),(0,1),(1,1),(1,-1)):
            hub=fx*x+fy*y
            lines={}
            for i,p in enumerate(self.N):
                a=sum(p)%2
                for d in (a+1,(a+3)%4):
                    q=neighbour(p,d)
                    if q not in index:continue
                    before=fx*p[0]+fy*p[1]
                    after=fx*q[0]+fy*q[1]
                    if before==after:continue
                    low=min(before,after)
                    pair=lines.setdefault(low,([],[]))
                    pair[int(after<before)].append(4*i+d)
            self.axes.append((fx,fy,hub,lines))

    def balanced(self,pin,cert):
        edge,reads=cert
        last,_=pin
        x,y=self.N[last]
        # Every departure switches the checkerboard colour.
        c=sum(self.start)%2
        same=sum(z for p,z in zip(self.N,reads) if sum(p)%2==c)
        other=sum(reads)-same
        parity=((x+y)%2)^c
        if same<parity:return 0
        upper=2*min(other,same-parity)+parity
        caps=[]
        for fx,fy,hub,lines in self.axes:
            goal=fx*x+fy*y
            answer=0
            for level,(plus,minus) in lines.items():
                diff=int(goal>level)-int(hub>level)
                forward=sum(edge[i] for i in plus)
                back=sum(edge[i] for i in minus)
                if forward<diff or back < -diff:return 0
                answer+=2*min(forward-diff,back)+diff
            caps.append(answer)
        # Vertical and horizontal moves alternate as well.
        h0=1-c
        hLast=h0*parity
        vLast=parity-hLast
        if caps[0]<hLast or caps[1]<vLast:return 0
        hh=2*min(caps[0]-hLast,caps[1]-vLast)+parity
        return 1+min(upper,hh,caps[2],caps[3])

    def prepare(self,mode):
        n=self.n
        prepared=[]
        for i,d,ia,ob,ic,oe,sa,sc,turn in self.pairs:
            use=mode=='all' or mode=='corners' and self.N[i] in C or mode=='outer' and self.N[i] not in C
            op,f=lower(n,self.phases[i] if use else -1,turn)
            prepared.append((i,d,ia,ob,ic,oe,sa,sc,op,f,int(i in self.border)))
        return prepared

    def sweep(self,pairs,seed=None,pin=None,mass=False):
        n=self.n
        if seed is None:
            edge=self.edge.copy()
            reads=self.reads.copy()
        else:
            edge,reads=map(list,seed)
        if pin is None:
            last=-1
        else:
            last,theta=pin
            allowed=[output(n,self.phases[last]+v,theta) in self.border[last] for v in range(n)]
            gap=[next(q for q in range(n) if allowed[(j-q)%n]) for j in range(n)]
        for passes in range(1,501):
            changed=False
            for i,d,ia,ob,ic,oe,sa,sc,op,f,border in pairs:
                a=edge[ia]+sa
                b=edge[ob]
                v=sc
                limit=reads[i]
                if last<0:allow=border
                else:
                    allow=0
                    if i==last:
                        if d==theta:a-=1
                        else:v-=1
                        if a<0:return None
                q,r=divmod(a+b,len(op))
                m=q*n+op[r]
                if mass:
                    if limit is not None:m=min(m,limit)
                    if edge[ic] is not None:m=min(m,a+edge[ic]+v)
                    if edge[oe] is not None:m=min(m,b+edge[oe])
                    if i==last:m-=gap[m%n]
                    if m<0:return None
                    k,z=divmod(m,n)
                    necessary=k*len(op)+f[z]
                    ci=m-max(0,necessary-b)-v+allow
                    co=m-max(0,necessary-a)
                else:
                    assert pin is None
                    ci=m-a-v+allow
                    co=m-b
                if ci<0 or co<0:return None
                if limit is None or m<limit:
                    reads[i]=m;changed=True
                if edge[ic] is None or ci<edge[ic]:
                    edge[ic]=ci;changed=True
                if edge[oe] is None or co<edge[oe]:
                    edge[oe]=co;changed=True
            if not changed:break
        else:raise RuntimeError('iteration cap')
        return 1+sum(reads),passes,(edge,reads)

    def evaluate(self,name,side,pt,pins):
        row=[name,side,*pt,len(self.N),len(self.border)]
        for mode in ('blind','corners','outer','all'):
            p=self.prepare(mode)
            value,_,base=self.sweep(p)
            row.append(value)
        blind,central,outer,allKnown=row[-4:]
        assert blind>=central>=allKnown and blind>=outer>=allKnown
        mass,_,seed=self.sweep(p,base,mass=True)
        assert mass<=allKnown
        best=best_balanced=0
        viable=0
        for i,h in self.terms:
            result=self.sweep(p,seed,(i,h),True)
            deadline=trim=0
            if result is not None:
                deadline,_,certificate=result
                trim=self.balanced((i,h),certificate)
                assert trim<=deadline
                best_balanced=max(best_balanced,trim)
                assert 1<=deadline<=mass
                best=max(best,deadline)
                viable+=1
            pins.append([name,side,*self.N[i],h,deadline,trim])
        assert best>=best_balanced>0
        return row+[mass,len(self.terms),viable,best,best_balanced,pt[1]+best_balanced]

def write(dest,header,rows):
    with dest.open('w',newline='') as f:
        w=csv.writer(f,lineterminator='\n');w.writerow(header.split());w.writerows(rows)

def study(folder,dest,names):
    rows=[];pins=[];possible=[]
    for name in names:
        pt,g=read(folder,name)
        for side in ('site','side'):
            q=Domain(int(name[:2]),pt,g,side=='side')
            start=len(pins)
            row=q.evaluate(name,side,pt,pins)
            forecasts={}
            endpoints={tuple(r[2:5]):r[-1] for r in pins[start:]}
            for i,heading in q.terms:
                key=(*q.N[i],heading)
                for d in q.border[i]:
                    y=neighbour(q.N[i],d)
                    forecasts[y]=max(forecasts.get(y,0),endpoints[key])
            for (x,y),value in sorted(forecasts.items()):
                possible.append([name,side,x,y,value])
            assert max(forecasts.values())==row[-2]
            print(*row,sep=',',flush=True)
            rows.append(row)
    write(dest/'bounds.csv','case event rights t x y heading domain boundary blind corners outer all mass headings viable pinned balanced absolute',rows)
    write(dest/'candidates.csv','case event x y extra_or_zero',possible)
    write(dest/'endpoints.csv','case event x y terminal_heading pinned_or_zero balanced_or_zero',pins)

if __name__=='__main__':
    study(Path(sys.argv[1]),Path(sys.argv[2]),sys.argv[3:] or CASES)

