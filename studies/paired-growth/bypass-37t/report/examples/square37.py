"""A second one-edge insertion, during the trip just after the western read."""
from bypass37 import *
seeds=((47,10,3),(47,9,0),(47,10,1),(47,11,2))
def merger():
    w=load()[1]
    _,e=literal(w)
    tr,f=literal(e)
    def rings(a):return [loop(a,p)for p in seeds]
    before,first,last=map(rings,[w,e,f])
    need([list(map(len,v))for v in (before,first,last)]==[[4,12,4,20],[4,1228,4,20],[4,16,16,20]])
    need(before[0]==first[0]==last[0] and before[3]==first[3]==last[3])
    need(before[2]==first[2] and H not in last[2] and set(last[1])==set(last[2]))
    b=first[2];a=last[2]
    need(set(b)<=set(a) and len(set(before[1])&set(a))==8)
    need([p for p in b if goto(e,p)!=goto(f,p)]==[(47,9,2)])
    ports=[ix(47,9),ix(47,-10)]
    need([(j,t)for j,t in enumerate(tr)if cells(t[:3])in ports]==[(174,(47,9,0,0)),(1053,(47,-10,3,0))])
    v=e.copy();events=[];z=b
    for j,r in enumerate(tr):
        x,y,h,c=r;k=ix(x,y)
        need(v[k]==c)
        v[k]=(c+1)%10
        if c not in (0,4) or (x,y)not in {p[:2] for p in z}:continue
        z=loop(v,seeds[2])
        events.append((j,x,y,h,c,len(z),int(H in z)))
    need(v==f and [t[0]for t in events]==[174,179,182,185])
    need([t[5:]for t in events]==[(1348,1),(1352,1),(1344,1),(16,0)])
    d=e.copy()
    for k in ports:need(d[k]==0);d[k]=9
    alt,g=literal(d)
    need([z[:3]for z in tr]==[z[:3]for z in alt])
    need([j for j in range(SIZE)if g[j]!=f[j]]==sorted(ports))
    need(list(map(len,rings(g)))==[4,12,4,20]and loop(g,seeds[2])==b)
    return events
if __name__=='__main__':
    print('Trip starts at',westClock+1252)
    print('Offset, x, y, heading, read, new square circuit size, linked to home')
    for row in merger():print(*row)
    print('Same 1,228 moves. Suppressing the mirrored switch leaves the square separate.')
