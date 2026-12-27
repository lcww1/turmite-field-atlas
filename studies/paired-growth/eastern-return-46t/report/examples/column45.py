"""Two home boards show how the walk reached column 45.
The full ledger in the main report checks the intervening reads separately.
"""
from span44 import *
import csv
FIRST=44461426133072
LAST=44841265011704
TARGET=(45,8,1)
def trip(t,start,group):
    f=bytearray(start);p=H;i=0;prior=0;events=[];path=[];walk=[]
    while True:
        v=p;c=f[idx(v)]
        path.append(v);walk.append((t+i,*v,c))
        p=step(f,p,True)
        if c in (0,4):
            reach=ring(f);now=len(set(group)&set(reach))
            if now!=prior:
                orbit=ring(f,TARGET)
                check(set(group)<=set(orbit))
                events.append((t+i,*v,c,now,len(orbit)))
                prior=now
        i+=1
        if p==H:break
        check(i<40128)
    return events,path,f,walk
def examine(d,b,gap):
    initial=ring(d,TARGET);check(len(initial)==8 and H not in initial)
    a,x,f,w1=trip(FIRST,d,initial)
    check(a==[(FIRST+161,43,8,1,0,8,420),(FIRST+165,41,8,3,4,0,28),
              (FIRST+167,42,7,1,0,8,420),(FIRST+169,41,6,3,4,0,36)])
    grown=ring(f,TARGET)
    check(len(grown)==36 and set(initial)<=set(grown) and not set(x)&set(initial))
    # Only five displayed departures touch any of the 25 sites before
    # the next selected trip. No turn changes until the 0 read at (39,8).
    sites={v[:2]for v in grown};check(len(sites)==25 and all(outer(v)for v in grown))
    check(len(gap)==5 and [r[4] for r in gap if r[1:3]==(39,8)]==[8,9])
    for t,x0,y,h,c in gap:
        j=idx((x0,y,h))
        check(FIRST+len(x)<=t<LAST and (x0,y) in sites and c==f[j] and c not in (0,4))
        f[j]=(c+1)%10
    check(all(f[idx(v)]==b[idx(v)]for v in grown) and ring(b,TARGET)==grown)
    a2,y,g,w2=trip(LAST,b,grown)
    check(a2==[(LAST+213,39,8,1,0,36,496),(LAST+225,37,4,3,4,0,60),
               (LAST+227,38,3,1,0,36,500)])
    check(not set(y)&set(grown) and len(y)==476)
    follow=ring(g);check(set(grown)<=set(follow))
    t=LAST+len(y);u=bytearray(g);p=H;w3=[]
    for i,v in enumerate(follow):
        check(v==p)
        w3.append((t+i,*v,u[idx(v)]));p=step(u,p,True)
    check(p==H and len(w3)==524 and w3[221]==(44841265012401,45,8,1,5))
    check(w3[222]==(44841265012402,45,7,2,8))
    return a+a2,w1,w2,w3,sites
def main():
    p=Path(__file__);q=iter_unpack('<Q20064s',decompress(p.with_suffix('.gz').read_bytes()))
    (u,d),(v,b)=q;check((u,v)==(FIRST,LAST))
    with p.with_suffix('.csv').open()as inp:
        rows=csv.reader(inp);next(rows)
        gap=[tuple(map(int,r))for r in rows]
    events,w1,w2,w3,sites=examine(d,b,gap)
    print('clock x y heading digit linked_original_poses target_orbit_size')
    for r in events:print(*r)
    print('First next-trip visit to (45,8,E)',w3[221][0], 'read',w3[221][-1])
if __name__=='__main__':main()
