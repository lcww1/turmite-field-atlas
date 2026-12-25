"""Two independent tests of the 804-pose separator. The first ignores all
digits after identifying the starting circuit. The second prices a route
through the initial frozen circuits. Neither gives a deadline.
"""
from collections import defaultdict,Counter,deque
from heapq import heappop,heappush
from functools import lru_cache
from itertools import groupby
from pathlib import Path
import csv,sys,json
from links32 import H,initial,cycle,opposite,cost,check

C=(44,0,2)
W=(-45,46,3)
K=(48,10,0)
def inside(p):
    return -55<=p[0]<=76 and -76<=p[1]<=75

def turns(p):
    x,y,h=p
    for j in ((h+3)%4,(h+1)%4):
        yield x+(0,1,0,-1)[j],y+(1,0,-1,0)[j],j

def reach(start,cut):
    # No rectangular clipping. Escaping the represented box fails the test.
    seen={start};todo=[start];front=set()
    while todo:
        p=todo.pop()
        check(inside(p))
        for q in turns(p):
            if q in cut:front.add(q)
            elif q not in seen:
                seen.add(q)
                todo.append(q)
    return seen,front

def perimeter(d,rev):
    ring=cycle(d,C)
    cut=set(ring)
    check(W in cut and len(cut)==len(ring)==804)
    fromHome,first=reach(H,cut)
    check((fromHome,first)==reach((2,-2,2),cut))
    region={p[:2] for p in fromHome}
    check(not region.intersection(p[:2] for p in rev))
    exits={q for p in fromHome for q in turns(p) if q[:2] not in region}
    check(exits<=cut and all(q[:2] not in region for q in exits))
    # Derive the region bound afresh using only the allowed axis at a cell.
    possible=set()
    rows=[]
    for y in sorted({y for x,y in region}):
        xs=sorted(x for x,v in region if v==y)
        check(xs==list(range(xs[0],xs[-1]+1)))
        rows.append((y,xs[0],xs[-1]))
        for x in xs:
            for q in turns((x,y,(x+y)%2)):
                if q[:2] not in region:possible.add(q)
    check(possible==exits and reach(H,exits)[0].issuperset(fromHome))
    shell,_=reach(H,exits)
    check({p[:2] for p in shell}==region)
    check((len(region),len(fromHome),len(first),len(exits))==(9284,18184,384,203))
    print("poses, region, first, exits",len(fromHome),len(region),len(first),len(exits))
    print("Exit headings",Counter(z[2] for z in exits),"tracked exits",C in exits,W in exits,K in exits)
    return ring,region,first,exits,rows

class Graph:
    def __init__(self,d,rev):
        self.d=d
        self.label={}
        self.g=defaultdict(list)
        for y in range(-76,76):
            for x in range(-55,77):
                p=(x,y,(x+y)%2)
                a,b=self.vertex(p),self.vertex(opposite(p))
                if a!=b:
                    self.g[a].append((b,p))
                    self.g[b].append((a,p))
        self.home=self.vertex(H)
        self.middle=self.vertex(W)
        self.centre=self.vertex(C)
        self.out={self.vertex(p) for p in list(self.label) if not inside(p)}
        self.goals={self.vertex(q) for p in rev for q in (p,opposite(p))}
        self.sites={p[:2] for p in rev}
    def vertex(self,p):
        if p not in self.label:
            ring=cycle(self.d,p)
            rep=min(ring)
            for q in ring:self.label[q]=rep
        return self.label[p]
    def solve(self,start,weight,omit=None):
        dist={start:0};todo=[(0,start)];path={}
        while todo:
            n,p=heappop(todo)
            if n!=dist[p]:continue
            for v,q in self.g[p]:
                if v==omit:continue
                val=n+weight(initial(self.d,q))
                if val<dist.get(v,10**9):
                    dist[v]=val;path[v]=(p,q)
                    heappush(todo,(val,v))
        return dist,path
    def best(self,source,targets,weight):
        dist,path=self.solve(source,weight)
        v=min((dist[p],p) for p in targets if p in dist)[1]
        w=dist[v]
        cells=[];vertices=[v]
        while v in path:
            v,p=path[v];cells.append(p);vertices.append(v)
        check(len(set(q[:2] for q in cells))==len(cells) and vertices[-1]==source)
        check(sum(weight(initial(self.d,p)) for p in cells)==w)
        return w,cells[::-1],vertices[::-1]
    def direct(self,start,targets,weight):
        # Independent directed shortest paths on individual heading poses.
        dist={start:0};todo=[(0,start)]
        while todo:
            n,p=heappop(todo)
            if n!=dist[p]:continue
            if targets(p):return n
            if not inside(p):continue
            c=initial(self.d,p)
            for left,q in zip((True,False),turns(p)):
                val=n+(0 if left==(1<=c<=4) else weight(c))
                if val<dist.get(q,10**9):
                    dist[q]=val;heappush(todo,(val,q))
        raise ValueError("no route")
    def tests(self):
        rows=[]
        h,w=self.home,self.middle
        check(w==self.centre)
        one=lambda c:1
        dist,_=self.solve(h,one,w)
        check(not (dist.keys() & (self.goals|self.out)))
        # Every unavoidable intermediate component must be on any one path.
        # Cross-check by deleting each candidate on a shortest path.
        path=self.best(h,self.goals,one)[2]
        necessary=[p for p in path[1:-1] if not
                   (self.solve(h,one,p)[0].keys() & (self.goals|self.out))]
        check(necessary==[w])
        for label,weight in [('distinct',one),('prior',cost),('physical',lambda d:cost(d)+1)]:
            values=[]
            for s,t,src,goals,accept in [
              ('home','shared',H,{w},lambda p:self.vertex(p)==w),
              ('shared','reverse',W,self.goals,lambda p:p[:2] in self.sites),
              ('home','reverse',H,self.goals,lambda p:p[:2] in self.sites),
              ('shared','outside',W,self.out,lambda p:not inside(p)),
              ('home','outside',H,self.out,lambda p:not inside(p))]:
                a,b,v=self.best(self.vertex(src),goals,weight)
                direct=self.direct(src,accept,weight)
                check(a==direct)
                values.append(a)
                rows.append(dict(measure=label,source=s,goal=t,cost=a,distinct=len(b),
                         sites=[(x,y,initial(self.d,(x,y,h))) for x,y,h in b]))
            check(values[0]+values[1]==values[2] and values[0]+values[3]==values[4])
            print(label,values)
        return rows

def seeddata():
    from guards import seed,cuts,R,digitfield,reverse_arc,sprout
    clock,f=cuts(R,seed())
    check(clock==31999999999992)
    d=digitfield(f)
    arc=reverse_arc(R,sprout(152),f)
    check(len(arc)==570)
    return d,arc

def main():
    from race29 import dump
    d,arc=seeddata()
    ring,region,first,exits,rows=perimeter(d,arc)
    g=Graph(d,arc)
    a=g.tests()
    P=Path("report/data")
    dump(P,"barrier33",a)
    dump(P,"rim33",[dict(offset=j,x=x,y=y,h=h,first=int((x,y,h) in first),
            exit=int((x,y,h) in exits),digit=initial(d,(x,y,h))) for j,(x,y,h) in enumerate(ring)])
    dump(P,"inside33",[dict(y=y,left=x,right=v) for y,x,v in rows])
    return a

if __name__=="__main__":main()
