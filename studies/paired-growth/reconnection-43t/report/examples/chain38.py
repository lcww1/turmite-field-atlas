"""Replay all fourteen trips that rewired the path to the gates.
For the exhaustiveness check over the long gaps see code/bridge38.cpp.
"""
from resolve38 import *
from collections import defaultdict
import csv
U0=(45,1,2);L0=(45,-2,3)
BEGIN=37034201190776
READY=37036964576520
def digits(g):return bytearray(x%10 for x in g)
def blocks():
    return [(u,g)for u,*g in iter_unpack('<20065Q',decompress((R/'chain38.gz').read_bytes()))]
def score(d):
    p=loop(d,U0);need(L0 in p)
    return len(p),int(H in p),set(p)
def marked():
    with (R/'switches38.csv').open()as stream:
        a=list(csv.reader(stream));return [tuple(map(int,r))for r in a[1:]]
def audit():
    b=blocks();log=marked();rank={a[1]:a[2]for a in log}
    need(len(b)==14 and len(log)==112)
    need([u for u,_ in b]==sorted(rank)and rank[b[-1][0]]==202425974)
    g=at37();init=field(BEGIN)
    start=loop(digits(g),U0);need(len(start)==44 and len(set(s[:2]for s in start))==38)
    need(all(init[cells(s)]==g[cells(s)]for s in start))
    previous,z=trip(BEGIN,init);need(len(z)==372 and previous==b[0][1])
    touched=[];segments=[];summary=[]
    for i,(u,a) in enumerate(b):
        need(sum(a)==u and all(c>=d for c,d in zip(a,previous)))
        # Compare integer departures at every site of the old circuit.
        # If a turn can change in a gap, a lost-and-restored circuit
        # could be hidden. Here even that possibility is absent.
        prev=loop(digits(previous),U0)
        for j in set(map(cells,prev)):
            n=a[j]-previous[j];need(n<6)
            need(all(RIGHT[(previous[j]+k)%10]==RIGHT[previous[j]%10]for k in range(1,n+1)))
        d=digits(a);m,home,group=score(d);need(not home and set(prev)==group)
        history=set(s[:2]for s in group)
        g,z=trip(u,a);clock=None
        need(not any(p[:2]in gates for t,p,c,v in z))
        record=dict(home=u,rank=rank[u],moves=len(z),before=m,first_x=0,first_y=0)
        initial=len(touched);joins=0;losses=0
        for t,p,c,v in z:
            j=cells(p);need(d[j]==c);d[j]=(c+1)%10
            if c not in (0,4) or p[:2]not in history:continue
            if initial==len(touched):record.update(first_x=p[0],first_y=p[1])
            m,new,group=score(d)
            history=set(s[:2]for s in group)
            touched.append((t,u,rank[u],*p,c,m,m,new,new,1))
            if new!=home:
                if new:
                    clock=t+1;joins+=1;opening=p
                else:
                    need(clock is not None)
                    segments.append(dict(home=u,join=clock,loss=t+1,duration=t+1-clock,
                                   opener=opening,closer=p))
                    clock=None;losses+=1
            home=new
        need(home==int(i==len(b)-1))
        record.update(changes=len(touched)-initial,joins=joins,losses=losses,after=m,
                      connected=home,kept=len(group.intersection(start)))
        summary.append(record);previous=g
    need(touched==log and len(segments)==26 and g==field(READY))
    need(segments[0]['duration']==71 and segments[0]['closer']==(34,-3,3))
    need(max(v['duration']for v in segments)==71 and clock==READY-2)
    return summary,segments
def final():
    u,a=blocks()[-1];old=digits(a);before=set(loop(old,U0))
    end,z=trip(u,a)
    need(u+4==READY and len(z)==4 and [j[2] for j in z]==[8,0,0,8])
    result=[]
    for k in range(4):
        f=old.copy()
        for y in (0,-1):
            if k&(1<<-y):need(f[ix(1,y)]==0);f[ix(1,y)]=1
        hc=set(loop(f,H));n,connected,gate=score(f)
        need(connected==int(k!=0) and len(hc)==[4,392,392,388][k])
        result.append(dict(upper=k&1,lower=k>>1,home=len(hc),gate=n,connected=connected,
                     retained=len(before.intersection(hc))))
    new=digits(end)
    need(set(loop(new,U0))==gate)
    # Check the hypotheses of Relay38 at the final four-move trip.
    E,D,L=(1,0,1),(1,-1,2),(0,-1,3)
    Q,X,Y,Z=(1,-1,0),(2,-1,1),(2,0,0),(1,0,3)
    S=(1,1,0)
    need(loop(old,H)==[H,E,D,L] and all(old[ix(1,y)]==0 and new[ix(1,y)]==1 for y in (0,-1)))
    route=loop(old,S);arc=route[:-4]
    need(len(arc)==384 and route[-4:]==[Q,X,Y,Z] and H not in arc)
    need(all(step(p,old[cells(p)])==step(p,new[cells(p)]) for p in arc))
    need(loop(new,H)==[H,E]+arc+[Q,L])
    need(set(loop(new,D))=={D,X,Y,Z})
    need([p for _,p,_,_ in trip(READY,end)[1]]==loop(new,H))
    return result
if __name__=='__main__':
    s,l=audit()
    print('Switches',sum(z['changes']for z in s),'trips',len(s),'brief connections',len(l))
    print('First',l[0]);print('Last',s[-1]);print('Two switches',final())
