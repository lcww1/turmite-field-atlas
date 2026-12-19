"""Exact mixed-word first-return upper bounds by signed edge charges, with local checks."""
import argparse
import csv
from fractions import Fraction
from pathlib import Path


def sign(i):
    return (i>0)-(i<0)


def make(radius,word):
    n=len(word)
    left_count=word.count("L")
    right_count=n-left_count
    vertices={}
    for x in range(-radius,radius+1):
        a=-2*((-1)**abs(x))
        vertices[x,0]=(a,1-a if x else -1,0)
    for y in range(-radius,radius+1):
        b=-((-1)**abs(y))
        vertices[0,y]=(1-b if y else -2,b,0)
    for u in (-1,1):
        for v in (-1,1):
            for i in range(1,radius+1):
                for j in range(1,radius+1):
                    x,y=u*i,v*j
                    a=vertices[x-u,y][0]
                    b=vertices[x,y-v][1]
                    s=u*v*(-1)**(i+j)
                    d=Fraction(1+a+b,right_count if s==1 else left_count)
                    if d<0:
                        raise ValueError("negative slack")
                    vertices[x,y]=(n*d-a,n*d-b,s*d)
    return vertices


def check(vertices,word):
    # Every physical step has opposite charges at its two endpoints.
    def edge(x,y,u,v):
        k=0 if u else 1
        if x*u+y*v>=0:
            return vertices[x,y][k]
        return -vertices[x+u,y+v][k]

    for (x,y),(_,_,lam) in vertices.items():
        for u,v in ((1,0),(-1,0),(0,1),(0,-1)):
            if (x+u,y+v) in vertices:
                if edge(x,y,u,v)+edge(x+u,y+v,-u,-v)!=0:
                    raise ValueError("edge imbalance")
        # H then V on odd checkerboard sites. V then H on even sites.
        for h in (-1,1):
            for v in (-1,1):
                incoming,outgoing=((0,-v),(h,0)) if (x+y)%2==0 else ((-h,0),(0,v))
                left=incoming[0]*outgoing[1]-incoming[1]*outgoing[0]==1
                total=edge(x,y,h,0)+edge(x,y,0,v)+lam*(word.count("R") if left else -word.count("L"))
                if not x and not y:
                    expected=-3
                elif h*x>0 and v*y>0:
                    expected=1+2*len(word)*abs(lam)
                else:
                    expected=1
                if total!=expected:
                    raise ValueError((x,y,h,v,total,expected))


def rows(limit,word="LRL"):
    if set(word)!={"L","R"}:
        raise ValueError("use an uppercase mixed L/R word")
    prefix=[0]
    for letter in word:
        prefix.append(prefix[-1]+(word.count("R") if letter=="L" else -word.count("L")))
    if prefix[-1]!=0:
        raise ValueError("stack discrepancy")
    diameter=max(prefix)-min(prefix)
    vertices=make(limit,word)
    check(vertices,word)
    mass=[0]*(limit+1)
    cost=[0]*(limit+1)
    for (x,y),(_,_,lam) in vertices.items():
        r=max(abs(x),abs(y))
        mass[r]+=abs(lam)
        cost[r]+=max(lam*max(prefix),lam*min(prefix))
    cumulative=blank=0
    yield ["radius","absolute_weight_sum","arbitrary_first_return_moves","blank_first_return_moves"]
    for r in range(1,limit+1):
        cumulative+=mass[r]
        blank+=cost[r]
        # A geometric return takes a multiple of four moves.
        yield [r,str(cumulative),4*((4+diameter*cumulative)//4),4*((4+blank)//4)]


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--through",type=int,help="print a new table through this positive radius")
    parser.add_argument("--word",help="mixed rule for --through (default LRL)")
    args=parser.parse_args()
    if args.word is not None and args.through is None:
        parser.error("--word requires --through")
    if args.through is not None:
        if args.through<1:
            parser.error("the radius must be positive")
        import sys
        csv.writer(sys.stdout,lineterminator="\n").writerows(rows(args.through,args.word or "LRL"))
        return
    expected=list(csv.reader(Path(__file__).with_name("bounds.csv").read_text().splitlines()))
    actual=[list(map(str,row)) for row in rows(24)]
    if expected!=actual:
        raise ValueError("table mismatch")
    print("All directed edge pairs, local corner choices and 24 bounds verified.")


if __name__=="__main__":
    main()
