"""Finite arithmetic checks for the paper argument. No orbit inputs."""
from collections import Counter
from audit import W, turns

D = [(1,0),(0,-1),(-1,0),(0,1)] # east, south, west, north
endword = '115511541125422352666306221044202231334223524300320021'
def route(s):
    x,y,h = 0,0,0
    for c,b in zip(s,turns(s)):
        yield x,y,int(c)
        h = (h + (1 if b=='R' else -1))%4
        x,y = x+D[h][0],y+D[h][1]

def K(x,y):
    if x>=0: return 0
    if x==-1: return 0 if y<0 else 2 if y==1 else 1
    if y<0: return 1 if x==-2 else 2
    return 1 if x+y==-2 else 3 if x+y==0 else 2

def contact(p,r):
    g = {}
    def go(x,y,h,num):
        s = []
        for j in range(num):
            c = g.get((x,y),K(x,y))
            s.append(str(c))
            h = (h+(1 if c in (1,2,3,6) else -1))%4
            g[x,y] = (c+1)%7
            x,y = x+D[h][0],y+D[h][1]
        return (x,y,h),''.join(s)
    exitPose,_ = go(0,0,0,2*r+1)
    assert exitPose==(-(r%2),r+1,3)
    # Place only the required exterior core. The first layer is all 2.
    for x,y,c in reversed(list(route(W))):
        if x<0:
            g[x-r,r-2*p+y]=c
    end,s = go(-r,r-2*p,0,42*(r-2))
    assert end==(-2,2-2*p,0) and s==W*(r-2)
    landing,tail = go(*end,4*p+50)
    assert landing==(1,-1,0) and tail==endword+'0011'*(p-2)+'0110'
    radius = max(2,p-1)
    for x in range(-radius,radius+1):
        for y in range(-radius,radius+1):
            assert g.get((x+1,y-1),K(x+1,y-1))==K(x,y)
    assert g[1-p,-1-p]==3 if p>=3 else g[-2,-4]==4

if __name__=='__main__':
    assert Counter(-x-y for x,y,c in route(W))==dict(enumerate([1,2,4,7,10,10,5,2,1]))
    for p in range(2,81):
        for r in (2*p+4,2*p+5):
            contact(p,r)
    print('158 interior contact examples passed')
