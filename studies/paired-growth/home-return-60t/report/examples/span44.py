"""First loss of every pose on a newly connected loop, from a single board.
Run with Python 3.10+ and span44.gz. For timestamps, a departure at t
changes the board at t+1. Headings N,E,S,W have codes 0,1,2,3.
"""
from pathlib import Path
from struct import iter_unpack
from gzip import decompress
from collections import Counter
D=((0,1),(1,0),(0,-1),(-1,0))
H=(0,0,0)
def check(ok,*v):
    if not ok:raise ValueError(v or 'span comparison')
def idx(p):
    x,y,h=p
    check(-55<=x<=76 and -76<=y<=75)
    return (y+76)*132+x+55
def step(d,p,write=False):
    x,y,h=p;j=idx(p);c=d[j]
    h=(h+(-1 if 1<=c<=4 else 1))%4
    if write:d[j]=(c+1)%10
    return x+D[h][0],y+D[h][1],h
def ring(d,p=H):
    s=p;out=[]
    while True:
        out.append(p);p=step(d,p)
        if p==s:return out
        check(len(out)<=80256)
def opposite(p):return p[0],p[1],p[2]^2
def outer(p):return max(abs(p[0]),p[1],-1-p[1])>=27
def eligible(p):return p[1]>=0 and max(abs(p[0]),p[1])>=35

def predict(d,ant,k):
    """Only the board immediately after the opening and the actual next pose.
    No future snapshots, write simulation or observed trip lengths."""
    C=ring(d)
    a=C.index(ant) if ant!=H else len(C)
    check(k==a)
    # Compute the first future turn change at each site from frozen suffix.
    # Fail closed unless each such change is the final visit in the suffix.
    due={};n=Counter()
    for j,p in enumerate(C[a:],1):
        x=idx(p)
        check(x not in due)
        if (d[x]+n[x])%10 in (0,4):due[x]=j
        n[x]+=1
    running=0
    ans=[]
    for p in C[:k]:
        ans.append(running)
        if idx(p) in due:
            delay=due[idx(p)]
            running=min(delay,running or delay)
    return C[:k],ans,len(C)-a

def replay(t,d,select=eligible):
    """Writing walk. At every later turn change enumerate the new home orbit.
    A repeated connection counts at closing but cannot undo a past loss."""
    d=bytearray(d);p=H;seen=[];sw=[];active=[];path=[]
    while True:
        i=len(path);path.append(p);c=d[idx(p)]
        if c in (0,4):
            take=select(p)
            if take:
                old=ring(d)
                check(p in old)
                q=opposite(p)
                take=q not in old
                if take:
                    B=ring(d,q)
                    loop=B[1:]+B[:1]
                    stem=old[:old.index(p)+1]
            sw.append((i,p,c,take))
        ant=step(d,p,True)
        if c in (0,4) and (active or take):
            reach=set(ring(d))
            for job in active:
                lost=job['live']-reach
                for v in lost:job['actual'][v]=i-job['i']
                job['live']-=lost
            if take:
                prefix,plan,remaining=predict(d,ant,len(stem)+len(loop))
                check(prefix==stem+loop and set(loop)<=reach)
                active.append(dict(i=i,p=p,c=c,stem=len(stem),loop=loop,plan=plan[len(stem):],
                    remaining=remaining,live=set(loop),actual={}))
        p=ant
        if p==H:break
        check(len(path)<40128)
    end=t+len(path)
    if not active:return sw,[],path,d,[]
    close=ring(d)
    f=d.copy();p=H
    for v in close:
        check(p==v);p=step(f,p,True)
    check(p==H)
    where={v:end+i for i,v in enumerate(close)}
    for a in active:
        i=a['i'];loop=a['loop'];n=len(loop)
        got=[a['actual'].get(x,0)for x in loop]
        keep=len(a['live'])
        check(len(path)-i-1==a['remaining'])
        check(got==a['plan'] and set(loop[:keep])==a['live'],t,i,got,a['plan'])
        check(all((x or 10**9)>=(y or 10**9)for x,y in zip(got,got[1:])))
        check(not set(loop).intersection(path[i+1:]))
        linked=[x in where for x in loop]
        restored=sum(linked)-keep
        check(restored>=0)
        seen.append(dict(home=t,end=end,opening=t+i,pose=a['p'],read=a['c'],entry=loop[0],
            stem=a['stem'],size=n,unbroken=keep,back=restored,at_home=sum(linked),
            losses=len(set(got)-{0}),first=min((z for z in got if z),default=0),
            last=max(got),profile=' '.join(map(str,got)),close=''.join(str(int(z))for z in linked),
            outer=sum(outer(v) for v in loop),outer_live=sum(outer(v)for v in loop[:keep]),
            outer_close=sum(outer(v)and v in where for v in loop),
            outer_back=sum(outer(v)and v in where for v in loop[keep:])))
    return sw,seen,path,d,close

def main():
    data=decompress(Path(__file__).with_suffix('.gz').read_bytes())
    for t,d in iter_unpack('<Q20064s',data):
        sw,rows,path,f,close=replay(t,d)
        print('Home',t,'moves',len(path))
        for r in rows:
            print(' ',r['opening'],r['pose'],'size',r['size'],'unbroken',r['unbroken'],
                'regained',r['back'],'at home',r['at_home'],'first loss after',r['first'])
    print("Every forecast matched the direct per-write replay.")
if __name__=='__main__':main()
