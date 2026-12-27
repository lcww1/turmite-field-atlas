"""A two-move connection and eight optimal ways back. Python 3.10+."""
from routes43 import *
from itertools import product
U=42384074790152
W=U+788
E=(45,4,1)
Z=(48,7,1)
ROUTE=[E,(45,5,0),(46,5,1),(46,6,0),(47,6,1),(47,7,0),Z]
LAYERS=[[7],[19],[21,26],[76],[77],[101],[107],[192],[193],[222,228],[304],[272,275]]
def board():
    d=bytearray(decompress(Path(__file__).with_suffix('.gz').read_bytes()))
    need(len(d)==20064 and same_field(d))
    return d

def diagram(P,d,f,tags):
    # Encode vertices using an ID and two integer distances in the low byte.
    # A terminal at a downward exit has ID zero. H has no switch.
    V=[H]+[v for j in tags.values()for v in (P[j],opposite(P[j]))]+[Z]
    need(len(V)==len(set(V))==140 and H[:2] not in tags)
    def go(v,g):
        p=step(g,v)
        for _ in range(40128):
            if p[1]<0:return None
            if p in V:return p
            p=step(f,p)
        raise ValueError("missing vertex")
    rows=[(q,tags.get(q[:2],0),go(q,f),go(q,d))for q in V[:-1]]
    def potential(forward):
        dist={H if forward else Z:0}
        while True:
            prev=dist.copy()
            for x,j,y,z in rows:
                for nxt,w in ((y,0),(z,1)):
                    if nxt is None:continue
                    a,b=(x,nxt) if forward else (nxt,x)
                    if dist.get(a,12)+w<dist.get(b,12):dist[b]=dist[a]+w
            if prev==dist:break
        return {None:0,**{q:(dist.get(q,12)if forward else 12-dist.get(q,12))for q in V}}
    l,r=potential(True),potential(False)
    need(l[H]==r[H]==0 and l[Z]==r[Z]==12)
    def prices(D,default):
        prices={}
        for x,j,y,z in rows:
            need(D[y]<=D[x] and D[z]<=D[x]+1)
            if D[x]<D[z]:
                need(j!=0 and prices.setdefault(j,D[z])==D[z])
        return {j:prices.get(j,default)for j in tags.values()}
    a,b=prices(l,13),prices(r,0)
    need(all(a[j]>=b[j]for j in a))
    need([sorted(j for j in a if a[j]==b[j]==k)for k in range(1,13)]==LAYERS)
    packed=lambda price:sum(v<<(4*j)for j,v in price.items())
    code={None:0,**{v:256*(i+1)+16*l[v]+r[v]for i,v in enumerate(V)}}
    graph=[(code[x],j,code[y],code[z])for x,j,y,z in rows]
    trials=[];checks=[]
    for S in product(*LAYERS):
        Q=cycle(apply(P,d,f,S))
        n=Q.index(E)
        need(Q[n:n+7]==ROUTE and Q.index(Z)==n+6)
        path=[V.index(v)for v in Q[:n+6]if v in V]
        for i,k in enumerate(path):
            x,j,y,z=graph[k]
            need((z if j in S else y)==(graph[path[i+1]][0]if i+1<len(path)else code[Z]))
        trials.append((list(S),path))
        checks.append(dict(restore=' '.join(map(str,S)),home_length=len(Q),entry=n,arrival=n+6))
    data=('-- Generated from east43.py. Low nibbles carry the two levels.\nnamespace East43\n'
          'abbrev Row := Nat × Nat × Nat × Nat\n'
          'def graph : List Row := [\n  '+',\n  '.join(map(str,graph))+']\n'
          f'def home : Nat := {code[H]}\ndef goal : Nat := {code[Z]}\n'
          f'def front : Nat := {packed(a)}\ndef back : Nat := {packed(b)}\n'
          f'def groups : List (List Nat) := {LAYERS}\n'
          'def paths : List (List Nat × List Nat) := [\n  '+',\n  '.join(map(str,trials))+']\nend East43\n')
    return data,checks

def check():
    start=board()
    initial,d,oldsw=trip(start)
    need(len(initial)==788 and cycle(start)==initial and same_field(d))
    need(initial.index(E)==365 and initial[369]==(45,2,1))
    P,f,sw=trip(d)
    need(len(P)==636 and cycle(d)==P and same_field(f))
    need(components(d,P,sw)==(46,1176))
    need(len(sw)==138 and len(set(P[j][:2]for j in sw))==138)
    tags={P[j][:2]:j for j in sw if P[j][1]>=0}
    need(len(tags)==69 and {(x,-y-1)for x,y in tags}=={P[j][:2]for j in sw if P[j][1]<0})
    need(P[273]==E and P[275]==(44,3,3)and P[272]==(44,4,2))
    need(317 in sw and 318 not in sw and 322 in sw)
    need(P[322][:2]==(P[317][0],-1-P[317][1]))
    need(len(cycle(d,Z))==24 and Z not in P)
    g=d.copy();edits=[];hit=False
    for j,v in enumerate(P):
        if j==273:need(g[idx(v)]==0)
        if j==275:need(g[idx(v)]==4)
        step(g,v,True)
        if j not in sw:continue
        L=cycle(g)
        if j==272:need(len(L)==600)
        if (Z in L)!=hit:
            hit=not hit
            edits.append((j,hit,len(L)))
    need(edits==[(273,True,624),(275,False,596)])
    Q=cycle(f,E)
    need(g==f and len(cycle(f))==12 and len(Q)==28 and Q[:7]==ROUTE)
    for v in ROUTE[:-1]:need(step(g,v,True)==step(f,v))
    need([f[idx(v)]for v in ROUTE[:-1]]==[1,8,3,9,1,5])
    for v in (E,Z):
        c=from_tags(P,d,f,tags,v)
        need(c['distance']==12 and c['ways']==8 and list(map(sorted,c['layers']))==LAYERS)
        need(c['critical']=={7,19,76,77,101,107,192,193} and c['penalties']=={304:1})
    return diagram(P,d,f,tags)

if __name__=='__main__':
    data,checks=check()
    print("Connection after write",W+273,"lost after",W+275)
    print("The 28-pose loop starts",ROUTE,"with reads 183915.")
    print("Minimum 12 reflected pairs. Pick one from each group",LAYERS)
    print("Full-board arrivals for the eight repairs",[r["arrival"]for r in checks])
