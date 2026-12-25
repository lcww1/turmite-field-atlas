"""Three traversals of the same junction. One 700-move trip and two adjacent trips."""
from chain import *
from itertools import pairwise
C0=25166847099732
C1=25571919124424
C2=25571919124884
POI=(42,1,1)
def test(verbose=True):
    a=(P/'approach.bin').read_bytes()
    require(len(a)==3*20064)
    boards=[bytearray(a[j:j+20064]) for j in range(0,len(a),20064)]
    results=[]
    for i,(t,r,f) in enumerate(zip((C0,C1,C2),(346,226,198),boards,strict=True)):
        d=f.copy()
        tr=home(d)
        require(len(tr)==[700,460,404][i])
        require([p[:3]for p in tr]==ring(f,HOME))
        if i==1:require(t+len(tr)==C2 and d==boards[2])
        trip=tr[r:r+4]
        require(trip[0][:3]==(41,1,2)and tr[r+4][:3]==(41,-1,2))
        require([q[3]for q in trip]==[[9,4,4,9],[0,2,1,0],[1,0,6,1]][i])
        require([p[:3] for p in trip[1:]]==([(40,1,3),(40,0,2),(41,0,1)] if i<2 else [(42,1,1),(42,0,2),(41,0,3)]))
        states=[]
        e=f.copy()
        for j,(x,y,h,c) in enumerate(tr):
            require(e[ix(x,y)]==c)
            if j==r:window=[[e[ix(xx,yy)] for xx in (40,41,42)]for yy in (1,0)]
            if c in (0,4):
                was=[HOME in ring(e,z)for z in (POI,CENTRE)]
            e[ix(x,y)]=(c+1)%10
            if c in (0,4):
                for z,old in zip((POI,CENTRE),was):
                    now=HOME in ring(e,z)
                    if old!=now:states.append((t+j,z,int(now)))
        require(d==e)
        if i==1:require(states==[(25571919124650,POI,1)])
        if i==2:require(states==[(25571919125083,CENTRE,1),(25571919125105,POI,0),(25571919125105,CENTRE,0)])
        before=ring(f,CENTRE);after=ring(d,CENTRE)
        require((min(map(dist,before)),min(map(dist,after)))==[(42,41),(41,41),(41,39)][i])
        require((CENTRE in [p[:3] for p in tr])==False)
        if verbose:print(t,'length',len(tr),'offset',r,'reads',[q[3]for q in trip],'changes',states)
        results.append(dict(t=t,at=t+r,offset=r,length=len(tr),digits=window,route=tr[r:r+5],events=states,old=min(map(dist,before)),new=min(map(dist,after))))
    return results
if __name__=='__main__':test()
