"""Run with Python 3.9+. No dependencies. Each clock is BEFORE the read."""
import json
from pathlib import Path

H = (0,0,0)
U,V = (37,4,1),(37,3,2)
A,B = (37,4,3),(37,3,0)
D,C = (43,1,2),(44,0,2)

def require(ok):
    if not ok:
        raise ValueError("fixture disagreement")

def step(p,v):
    x,y,h = p
    h = (h + (1 if "RLLLLRRRRR"[v]=="R" else -1)) % 4
    return (x+(0,1,0,-1)[h], y+(1,0,-1,0)[h], h)

def ring(d,start):
    p,s = start,set()
    while p not in s:
        s.add(p)
        p = step(p,d[p[:2]])
    require(p==start)
    return s

def trip(r):
    p = H
    d = {(x-55,y-76):int(c) for y,row in enumerate(r["board"]) for x,c in enumerate(row)}
    z = d.copy()
    trace = []
    states = {}
    for k in range(r["end"]-r["start"]):
        require(k==0 or p!=H)
        v = d[p[:2]]
        trace.append((p,v))
        d[p[:2]] = (v+1)%10
        p = step(p,v)
        if 144<=k<=147 or k in (169,170,171,176,181,182) or 203<=k<=214:
            states[k] = d.copy()
    require(p==H)
    print(r["start"],len(trace),"moves",[(i,p,v) for i,(p,v) in enumerate(trace) if p in (U,V,C,D)])
    return z,trace,states,d

if __name__ == "__main__":
    rows = json.loads(Path(__file__).with_name("approaches.json").read_text())
    require([(r["start"],r["end"]-r["start"]) for r in rows]==[
        (30009426791136,428),(30010160977628,372),(30046536955304,348),
        (30046536955652,364),(30409573239392,420),(30409573239812,436),(30434217077716,292)])
    a,b,c,e,f,g,h = map(trip,rows)
    for z,t,states,end in (a,b):
        require(len(ring(z,A))==84 and B in ring(z,A) and H not in ring(z,A))
    require(a[1][181:183]==[(U,9),(V,9)])
    require(b[1][169:172]==[(U,0),(V,0),((36,3,3),4)])
    r = ring(b[2][169],H)
    require(len(r)==640 and {A,B}<=r)
    r = ring(b[2][170],H)
    require(len(r)==636 and B in r and A not in r)
    require(ring(b[2][170],A)=={A,V,(38,3,1),(38,4,0)})
    require({A,B}.isdisjoint(ring(b[2][171],H)))
    require(c[3]==e[0])
    require(len(ring(c[0],C))==4 and H not in ring(c[0],C))
    require(c[1][170]==(D,0) and C in ring(c[2][170],H))
    require(len(ring(e[0],H))==364 and C in ring(e[0],H))
    require(e[1][176]==(C,8))
    require(len(ring(e[3],C))==20 and H not in ring(e[3],C))
    require(f[3]==g[0] and len(ring(f[0],C))==20 and H not in ring(f[0],C))
    require(f[1][195]==((42,1,1),3) and f[1][198]==(D,3))
    require(H not in ring(g[0],C) and len(ring(g[0],C))==20)
    require(all(p!=C for p,v in f[1]+g[1]))
    require([(k,p,v) for k,(p,v) in enumerate(g[1]) if 203<=k<=214 and v in (0,4)]
            ==[(203,(42,1,1),4),(206,D,4),(213,(45,2,3),4),(214,(45,1,2),4)])
    for k in range(203,214):
        r=ring(g[2][k],C)
        require(H in r and len(r)==(664 if k<206 else 660 if k<213 else 656))
        partner=ring(g[2][k],(42,1,3))
        if k<206:
            require(partner==r)
        else:
            require(partner=={(42,1,3),(42,2,0),(43,2,1),(43,1,2)})
    box={C,(43,0,3),(43,1,0),(44,1,1),(44,2,0),(45,2,1),(45,1,2),(44,1,3)}
    require(ring(g[2][214],C)==ring(g[3],C)==box)
    require(h[1][145:148]==[((43,0,1),0),((43,-1,2),0),((42,-1,3),4)])
    require(all(p!=C for p,v in h[1]))
    require(ring(h[0],C)==box and H not in ring(h[3],C) and len(ring(h[3],C))==20)
    for i,n in enumerate((8,408,416,20),144):
        r=ring(h[2][i],C)
        require(len(r)==n and (H in r)==(i in (145,146)))
    print("Verified all four examples.")
