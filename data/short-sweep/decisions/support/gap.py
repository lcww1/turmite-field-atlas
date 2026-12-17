import csv,sys
from collections import defaultdict,Counter
def gaps(n,right,a,b,c):
    m=n-2
    if right==21:
        return [0,5,1,1,4*m,4*a,4*a,1,2,8,4,4*(m-1),4*(m-1),2,4*m+1,6,0,4*(b+1),4*b,4*(c+1)+2,4*c]
    assert right==29
    return [0,0,1,2,8,4,4*(m-1),4*(m-1),2,4*(a+2),4*a+2,2,8,4*(b+1),4*b,4*(m-1),1,8,2,1,4*m,4*c,4*c,1,4*(m-1)+2,4*(m-1),0,1,4*m]

def calc(n,right,a,b,c,A,B,C):
    turns=gaps(n,right,a,b,c)+gaps(n,right,A,B,C)
    p=sum(turns)+len(turns)
    x=y=h=t=0
    lines=defaultdict(list)
    for i,l in enumerate(turns):
        for j in range(l+1):
            lines[x+y,x%2].append((x,t,i,j))
            h=(h+(1 if not j else -1))%4
            x+=(0,1,0,-1)[h];y+=(1,0,-1,0)[h]
            t+=1
    assert abs(x)==abs(y)==2 and x==-y,(x,y)
    best=(-1,)
    for diag,cols in lines.items():
        cols.sort(key=lambda v:(-v[0]//x,v[1]))
        for ix,(u,v) in enumerate(zip(cols,cols[1:]),1):
            if ix%n:
                age=(u[0]-v[0])//x*p+v[1]-u[1]
                best=max(best,(age,(u[2],v[2]),ix,diag,u[:2],v[:2]))
    return best
def ex(n,a,b,c):
    return calc(n,21,a,b,c,n-2-a,n-4-b,n-6-c)

