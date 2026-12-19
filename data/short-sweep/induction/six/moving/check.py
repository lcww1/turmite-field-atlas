"""Verify all local inequalities in the moving-square argument by rational arithmetic."""
from fractions import Fraction
from itertools import product
import argparse


DIRECTIONS=((1,0),(0,1),(-1,0),(0,-1))


def plus(p,q):
    return p[0]+q[0],p[1]+q[1]


def dot(p,q):
    return p[0]*q[0]+p[1]*q[1]


def offset(p,q):
    return p[0]-q[0],p[1]-q[1]


def rotate(p):
    return -p[1],p[0]


def opposite(p):
    return -p[0],-p[1]


def horizontal_incoming(p):
    return sum(p)%2==1


class Square:
    def __init__(self,centre):
        self.centre=centre
        self.charges={}
        self.lam={}
        local={}
        for x in range(-3,4):
            local[x,0]=(0,1,0)
        for y in range(-3,4):
            b=(-1)**abs(y)
            local[0,y]=(1-b,b,0)
        for i,j in product(range(1,4),repeat=2):
            for u,v in product((-1,1),repeat=2):
                x,y=i*u,j*v
                a=local[x-u,y][0]
                b=local[x,y-v][1]
                s=u*v*(-1)**(i+j)
                d=Fraction(1+a+b,1 if s==1 else 2)
                local[x,y]=(3*d-a,3*d-b,s*d)
        for p,(a,b,c) in local.items():
            if horizontal_incoming(centre):
                p=rotate(p)
                a,b=b,a
            z=plus(centre,p)
            self.charges[z]=a,b
            self.lam[z]=c

    def edge(self,p,d):
        axis=0 if d[0] else 1
        if dot(offset(p,self.centre),d)>=0:
            return self.charges[p][axis]
        return -self.charges[plus(p,d)][axis]

    def verify(self):
        incoming=[]
        outgoing=[]
        for p in self.lam:
            for d in DIRECTIONS:
                q=plus(p,d)
                if q not in self.lam:
                    continue
                charge=self.edge(p,d)
                if charge+self.edge(q,opposite(d))!=0:
                    raise ValueError("edge imbalance")
                if horizontal_incoming(p)!=bool(d[0]):
                    outgoing.append(charge)
                    continue
                incoming.append(charge)
                for f in (rotate(d),opposite(rotate(d))):
                    if plus(p,f) not in self.lam:
                        continue
                    left=rotate(opposite(d))==f
                    score=charge+self.edge(p,f)+self.lam[p]*(1 if left else -2)
                    if score<1:
                        raise ValueError("corner undercharged")
        values=(max(incoming),max(outgoing),sum(map(abs,self.lam.values())),
                max(map(abs,self.lam.values())))
        if values!=(158,157,1644,304):
            raise ValueError(values)

    def move(self,d):
        new=Square(plus(self.centre,d))
        new.verify()
        overlap=self.lam.keys() & new.lam.keys()
        variation=sum(abs(self.lam[p]-new.lam[p]) for p in overlap)
        if variation!=1200:
            raise ValueError(variation)
        costs=[]
        for p in overlap:
            if plus(p,d) in self.lam:
                continue
            if horizontal_incoming(p)==bool(d[0]):
                continue
            for step_back in (rotate(d),opposite(rotate(d))):
                predecessor=plus(p,step_back)
                if predecessor not in self.lam:
                    continue
                if predecessor not in overlap:
                    raise ValueError("lost predecessor")
                costs.append(new.edge(p,step_back)-self.edge(p,step_back))
        return max(costs)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--diameter",type=int,default=22)
    parser.add_argument("--shifts",type=int,default=2640)
    args=parser.parse_args()
    if min(args.diameter,args.shifts)<0:
        parser.error("the two input bounds must be nonnegative")
    edge_cost=[]
    for centre in ((0,0),(1,0)):
        box=Square(centre)
        box.verify()
        edge_cost.extend(box.move(d) for d in DIRECTIONS)
    if max(edge_cost)!=115:
        raise ValueError(edge_cost)
    base=1+158+157+2*1644
    step=max(edge_cost)+1200
    bound=base+step*args.shifts+304*(args.diameter+1)**2
    print("Maximum mismatch by centre parity and shift",*edge_cost)
    print("Base",base,"per shift",step,"maximum discarded charge",304)
    print("Diameter",args.diameter,"shift bound",args.shifts)
    print("Maximum quiet duration",bound,"forcing window",bound+1)


if __name__=="__main__":
    main()
