"""From a four-pose loop back to a physical visit. Python 3.10+.
Two short windows, with the intervening moves omitted and explicitly timed.
"""
from seam41 import H,step,cycle,idx,need,Path,decompress
Z=(41,0,3)
L=41443403396872
R=41443602555444
LOOP=[Z,(41,-1,2),(42,-1,1),(42,0,0)]

def boards():
    raw=decompress(Path(__file__).with_suffix('.gz').read_bytes())
    need(len(raw)==40128 and max(raw)<10)
    return bytearray(raw[:20064]),bytearray(raw[20064:])

def trip(t,d):
    path=cycle(d);p=H;join=Z in path
    reads=[];changes=[];switches=[]
    for j,v in enumerate(path):
        need(p==v)
        c=d[idx(p)]
        reads.append((p,c))
        p=step(d,p,True)
        if c in (0,4):
            switches.append(j)
            home=cycle(d);now=Z in home
            if join!=now:
                changes.append((j,now,len(home),len(cycle(d,Z))))
                join=now
    need(p==H)
    return t+len(path),reads,switches,changes

def check():
    d,e=boards()
    need(cycle(d,Z)==LOOP)
    first,r0,_,c0=trip(L,d)
    need(first==L+372 and not c0 and cycle(d,Z)==LOOP)
    need((r0[176],r0[185])==(((42,0,2),3),((45,0,1),0)))
    end,r1,_,c1=trip(first,d)
    need(end==first+372)
    need(r1[172]==((42,0,2),4) and r1[181:186]==[
        ((45,0,1),1),((45,1,0),7),((46,1,1),8),((46,0,2),6),((45,0,3),2)])
    need(c1==[(172,True,460,460),(175,False,452,12),(180,True,464,464),
              (248,False,300,156),(255,True,444,444),(258,False,284,172)])
    need(len(cycle(d))==4 and len(cycle(d,Z))==172)
    # A second measured board, after a gap with no physical visit to Z.
    before=e.copy()
    need(len(cycle(e))==12 and len(cycle(e,Z))==332)
    t,r2,sw,c2=trip(R,e)
    need(t==R+12 and sw==[0,4,7,11] and c2==[(4,True,348,348)])
    need([r2[j]for j in sw]==[((0,0,0),0),((2,0,2),0),((2,-1,1),0),((0,-1,3),0)])
    tests=[]
    for mask in range(16):
        f=before.copy()
        for bit,j in enumerate(sw):
            pos=idx(r2[j][0])
            if mask>>bit&1:f[pos]=e[pos]
        path=cycle(f)
        need((Z in path)==bool(mask&6))
        tests.append((mask,len(path),Z in path))
    need(len(cycle(e))==348)
    t2,r3,_,c3=trip(t,e)
    need(t2==t+348 and not c3 and r3[172:176]==[
        ((42,0,2),5),(Z,1),((41,-1,2),1),((42,-1,1),5)])
    need(Z in cycle(e) and len(cycle(e))==284)
    t3,r4,_,c4=trip(t2,e)
    need(t3==t2+284 and r4[141]==(Z,2) and c4==[(149,False,372,12)])
    need(len(cycle(e))==4 and len(cycle(e,Z))==12)
    return first+172,first+183,R+4,t+173,t2+141,tests
if __name__=='__main__':
    a,b,c,d,e,m=check()
    print('Four-loop opened',a,'column 46 reached',b)
    print('Later switch near home',c,'visits',d,e)
    print('Gap from release to first read',d-a,'from final reconnection',d-c)
    print('Switch subsets',len(m),'connected',sum(int(q[2])for q in m))
