"""Run 'python3 -I natural50.py' with the files next to this one."""
from pathlib import Path
import runpy,itertools,hashlib
r=runpy.run_path(str(Path(__file__).with_name("detour50.py")))
r['main']()
step,site,initial,ring,check,O,Z,H,A,B,opening=(r[k]for k in 'step site initial ring check O Z H A B opening'.split())
board=initial();L=ring(board);rem=L[L.index(O)+1:]
keys=list(dict.fromkeys(site(v) for v in rem if site(v)!=site(O)))[:16]
def after(d):
    p=step(d,O,True);order=ring(d);start=order.index(p);i=order.index(Z)
    check(len(order)==len(set(order))and order[start:]==rem and i<start)
    check(set(rem).isdisjoint(order[:i+1])and H not in rem)
    return order[:i],p
def disprove(d):
    prefix,p=after(d)
    seen=set();bad=[]
    for q in rem:
        if site(q)in seen and d[site(q)]%2==0:bad.append((q[0],q[1],d[site(q)]))
        seen.add(site(q))
    return bad
for x,y in [(4,9),(4,0),(3,9),(3,0)]:
    d=board.copy();d[site(A)]=x;d[site(B)]=y
    bad=disprove(d)
    print(x,y,'doubled sites with even digits',bad)
    check((not bad)if y==9 else bad==[(-33,12,0)])
def inserted(m):
    d=board.copy()
    for j in m:d[j]=change[j]
    pref,p=after(d)
    switched={site(O)}
    for _ in range(4096):
        if p==H or p==Z or site(p) in switched:return False
        flip=d[site(p)]in(0,4)
        if flip:switched.add(site(p))
        p=step(d,p,True)
        if flip:
            new=ring(d)
            if Z not in new:return False
            if new[:new.index(Z)]!=pref:return new.index(Z)>len(pref)
    raise ValueError('horizon')
change={}
for j,c in zip(keys,hashlib.sha256(f'50T/{opening}/5'.encode()).digest()):
    v=1+c%4 if board[j]in range(1,5)else (5+c%6)%10
    if v!=board[j]:change[j]=v
check(len(change)==14 and inserted(change))
for n in (1,2):
    wins=[set(q)for q in itertools.combinations(change,n)if inserted(q)]
    print(len(wins),'successful subsets of size',n)
    check(wins==([]if n==1 else[{site(A),site(B)}]))
check((change[site(A)],change[site(B)])==(3,0))
print('Sole successful pair checked. Passing the odd-digit test alone cannot establish reachability.')

