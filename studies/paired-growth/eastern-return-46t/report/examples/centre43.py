"""Actual centre connections. Include the time of the following read separately."""
from routes43 import *
C=(44,0,2)
STARTS=[42632966894240,42699116084944,42741737212188]
def boards():
    return [bytearray(v[0]) for v in iter_unpack('<20064s',decompress(Path(__file__).with_suffix('.gz').read_bytes()))]
def inspect(t,d):
    P,f,sw=trip(d)
    need(same_field(d) and same_field(f) and cycle(d)==P)
    tags={P[j][:2]:j for j in sw if P[j][1]>=0}
    need(len(tags)*2==len(sw) and len(set(P[j][:2]for j in sw))==len(sw))
    need({(x,-1-y) for x,y in tags}=={P[j][:2] for j in sw if P[j][1]<0})
    log=[];on=C in P;g=d.copy()
    for j,v in enumerate(P):
        c=g[idx(v)]
        if v==C:log.append((t+j,'read',v,c))
        step(g,v,True)
        if j not in sw:continue
        L=cycle(g)
        if (C in L)!=on:
            on=not on
            log.append((t+j,'join' if on else 'cut',v,c))
    need(g==f and on==(C in cycle(f)))
    start,end=(d,f)if on else (f,d)
    # If the actual trip ended connected, apply a subset of its changes.
    # Otherwise restore a subset on the final board.
    res=from_tags(P,end,start,tags,C)
    trial=None
    if res is not None:
        trial=cycle(apply(P,end,start,res['solution']))
        need(C in trial)
    return P,f,log,res,trial

def check():
    a,b,c=boards()
    v,w,z=STARTS
    P,f,one,r,A=inspect(v,a)
    need(len(P)==492 and len(cycle(a,C))==4 and len(cycle(f))==516)
    need(one==[(v+242,'join',(43,1,2),0),(v+243,'cut',(42,1,3),4)])
    need(r['solution']==(243,) and r['critical']=={243} and len(A)==532 and A.index(C)==260)
    Q=cycle(f,C)
    need(len(Q)==8 and Q==cycle(b,C) and C not in cycle(b))
    P,g,two,r,B=inspect(w,b)
    need(len(P)==388 and r['solution']==(172,) and r['critical']=={172})
    need(len(B)==404 and two==[(w+172,'join',(42,2,2),0),(w+178,'cut',(39,3,0),4),(w+180,'join',(38,2,2),0)])
    R,j,three,q,_=inspect(w+388,g)
    need(len(R)==452 and three==[(42699116085528,'read',C,6),(42699116085543,'cut',(38,3,1),4)])
    need(q['distance']==14 and q['ways']==4 and len(q['critical'])==11)
    X,k,four,m,_=inspect(z,c)
    need(len(X)==4 and four==[(z+1,'join',(1,0,1),0)])
    a0,b0=opposite(X[1]),opposite(X[2])
    J=cycle(c,a0)
    need([c[idx(p)] for p in X]==[7,0,0,7])
    need(len(J)==396 and J.index(b0)==393 and C in J and len(cycle(k,a0))==4)
    T,y,five,q,_=inspect(z+4,k)
    need(len(cycle(y,C))==12 and q['distance']==6 and q['ways']==1 and len(q['critical'])==6)
    need(len(T)==396 and five==[(42741737212364,'read',C,7),(42741737212366,'cut',(43,1,0),4)])
    return one+two+three+four+five,Q

if __name__=='__main__':
    events,loop=check()
    print("Detached loop",loop)
    for e in events:print(*e)
    print("First repair needs 243. The later connection needs 172 on the new trip.")
