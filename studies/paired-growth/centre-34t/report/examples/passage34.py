"""Counterfactuals on copies of the two centre boards. Standard library only."""
from west33 import Path, json, replay, C, W, H, check
from collections import Counter,defaultdict
D=((0,1),(1,0),(0,-1),(-1,0))
def site(p):
    x,y,h=p
    check(-55<=x<=76 and -76<=y<=75)
    return 132*(y+76)+x+55
def step(p,h):
    x,y,_=p
    dx,dy=D[h]
    return x+dx,y+dy,h
def boards():
    trips,(a,b),_,end=replay()
    f=json.loads(Path(__file__).with_name("west33.json").read_text())
    d=bytearray(map(int,"".join(f["board"])))
    got=[]
    for tr in trips:
        for p,c,t in tr:
            k=site(p)
            check(d[k]==c)
            if p==C:got.append(d.copy())
            d[k]=(c+1)%10
    check(d==end and len(got)==2)
    return got,[a[:302],b[:302]]
def left(c):return 1<=c<=4
def words(paths):return [[p[2] for p,_,_ in v[1:]]for v in paths]
def pairs(a,b):
    todo=None
    pairs=[]
    for i,(h,k) in enumerate(zip(a,b,strict=True)):
        if k==h:continue
        check(h==k^2)
        if todo is None:todo=i
        else:
            check(a[todo]==k and b[todo]==h)
            pairs.append((todo,i))
            todo=None
    check(todo is None)
    return pairs
def constraints(word):
    # Intersect allowed initial colours for all departures at a given site.
    seen=Counter();allowed={};p=C
    for h in word:
        check(p not in (W,H) and (h-p[2])%2==1)
        k=site(p);want=(h-p[2])%4==3
        allowed.setdefault(k,set(range(10))).intersection_update(
            c for c in range(10) if left((c+seen[k])%10)==want)
        seen[k]+=1;p=step(p,h)
    check(p==W)
    return allowed
def family(paths,ds):
    a,b=words(paths)
    moves=pairs(a,b)
    check(moves==[(7,17),(106,266),(267,269),(273,275),(276,294),(295,297)])
    for m in range(1<<len(moves)):
        w=a.copy()
        for j,(s,t) in enumerate(moves):
            if (m>>j)&1:w[s],w[t]=w[t],w[s]
        check(Counter(w)==Counter(b)=={0:98,1:31,2:52,3:120})
        g=constraints(w)
        yield m,len(g),sum(not v for v in g.values()),[sum(d[k] not in v for k,v in g.items())for d in ds]
def changed(d,k,c,cap=4096):
    board=d.copy();board[k]=c;x,y,h=C;east=0
    for i in range(1,cap+1):
        j=132*(y+76)+x+55
        v=board[j];board[j]=(v+1)%10
        h=(h+(3 if 1<=v<=4 else 1))%4
        x+=(h==1)-(h==3);y+=(h==0)-(h==2)
        east+=h==1
        if (x,y,h)==W:
            check(i==177+4*east)
            return i
        if (x,y,h)==H:return "home"
        if not(-55<=x<=76 and -76<=y<=75):return "exit"
    return "cap"
def edits(d,path):
    for k in sorted({site(p)for p,_,_ in path[:-1]}):
        for c in range(10):
            if c!=d[k]:yield (k%132-55,k//132-76,d[k],c,changed(d,k,c))
if __name__=="__main__":
    ds,paths=boards()
    z=list(family(paths,ds))
    print("Swaps",pairs(*words(paths)),Counter(s[2] for s in z))
    for i,(d,a) in enumerate(zip(ds,paths)):
        trials=list(edits(d,a))
        print(i,len(trials),Counter(q[-1]for q in trials),[q for q in trials if isinstance(q[-1],int) and abs(q[-1]-301)==4][:5])
        print(sorted(z,key=lambda u:u[-1][i])[:6])
