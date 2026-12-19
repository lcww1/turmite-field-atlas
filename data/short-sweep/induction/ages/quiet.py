"""Exact checks of the open LRL square charges and the quiet-duration arithmetic."""
from fractions import Fraction as Q
from itertools import product


def square(r):
    sites=list(product(range(-r,r+1),repeat=2))
    out={}
    for x in range(-r,r+1):
        out[x,0]=(0,1,0)
    for y in range(-r,r+1):
        v=(-1)**abs(y)
        out[0,y]=(1-v,v,0)
    for x,y in sorted(sites,key=lambda p: abs(p[0])+abs(p[1])):
        if x*y==0:
            continue
        u=1 if x>0 else -1
        v=1 if y>0 else -1
        a=out[x-u,y][0]
        b=out[x,y-v][1]
        s=u*v*(-1)**abs(x+y)
        d=Q(1+a+b,1 if s==1 else 2)
        out[x,y]=(3*d-a,3*d-b,s*d)

    def charge(x,y,u,v):
        axis=0 if u else 1
        if u*x+v*y>=0:
            return out[x,y][axis]
        return -out[x+u,y+v][axis]

    largest=0
    for x,y in sites:
        for u,v in ((1,0),(-1,0),(0,1),(0,-1)):
            if (x+u,y+v) not in out:
                continue
            c=charge(x,y,u,v)
            if c+charge(x+u,y+v,-u,-v):
                raise ValueError("edge imbalance")
            largest=max(largest,abs(c))
        for u,v in product((-1,1),repeat=2):
            horizontal=(u,0)
            vertical=(0,v)
            first,second=(horizontal,vertical) if (x+y)%2 else (vertical,horizontal)
            turn=first[1]*second[0]-first[0]*second[1]
            c=charge(x,y,u,0)+charge(x,y,0,v)+out[x,y][2]*(1 if turn==1 else -2)
            if c<1:
                raise ValueError("invalid corner charge")
    mass=sum(abs(p[2]) for p in out.values())
    return mass,largest,1+2*mass+2*largest


def main():
    mass,edge,total=square(3)
    if (mass,edge,total)!=(1644,158,3605):
        raise ValueError("base case")
    print("7 by 7 square",mass,edge,total)
    print("15 by 15 square",*square(7))
    # The duration input is supplied by the exhaustive r=5 LRL check.
    for d in range(7,15):
        m=(d+1)//2
        count=(3*m*m+3)//4
        total+=1+(536+2)*count+2
        print("diameter",d,"pairs",count,"total",total)
    if total!=105849:
        raise ValueError("induction sum")


if __name__=="__main__":
    main()
