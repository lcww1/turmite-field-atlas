"""Fit the two empirical first-arrival laws to the initial edge files."""
from pathlib import Path
from csv import DictReader,writer
import sys

cases=[("LLRLRRLLLRLLLLLLLLLRL",1,4700),("LLRLRRLLLRLLLLRRLLLRR",0,3400)]
def get(path,frame):
    a=[]
    for r in DictReader(open(path)):
        i,x,y,t,s=map(int,r.values())
        if i==frame:
            assert x==len(a)+1
            a.append((y,t,s))
    return [None]+a

def fit():
    with open('output/laws.csv','w') as f:
        z=writer(f,lineterminator='\n');z.writerow(['word','frame','period','slope','residue','level_plus_x','gain_minus_slope_x'])
        for w,h,L in cases:
            a=get(Path('output/edges',w+'.csv'),h)
            assert len(a)>2200
            # g[x] is the increase between arrivals at x and x+1.
            g={x:a[x+1][2]-a[x][2] for x in range(400,len(a)-1)}
            q=next(q for q in range(1,301) if len({g[x+q]-g[x] for x in range(400,len(a)-1-q)})==1)
            m,r=divmod(g[400+q]-g[400],q)
            assert r==0
            v=a[400][0]+400
            assert all(a[x][0]+x==v for x in range(400,len(a)))
            for x in range(400,400+q):
                z.writerow([w,h,q,m,x%q,v,g[x]-m*x])
            print(w,h,q,m,v,a[400],len(a)-1,L)

if __name__=='__main__':
    assert __debug__
    fit()
