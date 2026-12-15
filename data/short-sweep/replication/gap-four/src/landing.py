"""Restart from exact old fields. Recheck the new cell and forced five-move exit."""
from pathlib import Path
from returns import states,at,D,write,word
from centrecheck import canonical
from collections import deque
from tempfile import TemporaryDirectory
import subprocess
import sys

ARRIVAL=5422266453993
SOURCE=471000000000

def run(base,exe,dest):
    dest.mkdir()
    for q,cap,name in ((152,1759499995959,'known'),(179,2069999996442,'old'),
                       (471,ARRIVAL-1000000,'clip'),(471,8*10**12,'discovery')):
        pt,g=at(base/'centre',23,q*10**9)
        with TemporaryDirectory(dir=dest) as directory:
            start=Path(directory)/'restart.state'
            with start.open('w') as f:
                print(*pt,len(g),file=f)
                for (x,y),v in g.items():print(x,y,v,file=f)
            subprocess.run([exe,start,str(cap),dest/(name+'.state')],check=True)

def check(base,dest):
    rows=[]
    source=base/'centre'
    for q,name in ((152,'known'),(179,'old'),(471,'clip'),(471,'discovery')):
        start,stop=list(states(base/'overlap'/(name+'.state')))
        assert start==at(source,23,q*10**9)
        (r,t,x,y,h),g=stop
        a=len(g)+int((x,y)not in g)
        rows.append([name,q*10**9,r,t,x,y,h,a,canonical(g)])
        if name=='known':
            assert (r,t,x,y,h,a)==(152050374519,1748579302707,-20,1,3,1855)
        elif name=='old':
            assert stop==at(source,23,180*10**9)
        elif name=='clip':
            assert t==ARRIVAL-1000000 and a==1858
            clip=stop
        else:
            assert stop==at(source,23,471501430994)
            assert stop[0]==(471501430994,ARRIVAL,-21,-2,3)
            assert (x,y)not in g and a==1859
    (r,t,x,y,h),field=clip
    trace=deque(maxlen=128)
    loop=((-20,-2),(-19,-2),(-19,-1),(-20,-1))
    at_start={}
    for i in range(1000000):
        if t==ARRIVAL-5:
            assert (x,y,h)==(-20,-2,2)
            assert tuple(field[p]%23 for p in loop)==(20,2,22,20)
            assert (-21,-2)not in field
            at_start=field.copy()
        c=field[x,y]
        right=c%23 in (1,21)
        trace.append((t,x,y,h,c,c%23,'R' if right else 'L'))
        field[x,y]=c+1
        h=(h+(1 if right else -1))%4
        x+=D[h][0]
        y+=D[h][1]
        t+=1
        r+=right
    assert ((r,t,x,y,h),field)==stop
    assert [(u[1],u[2]) for u in list(trace)[-5:]]==[*loop,loop[0]]
    assert ''.join(u[-1]for u in list(trace)[-5:])=='LLLLR'
    write(dest/'landing-overlaps.csv','control start_rights rights t x y h visited sha256',rows)
    write(dest/'landing-trace.csv','t x y h previous_departures residue turn',trace)
    write(dest/'landing-local.csv','x y visited count residue',
          ((x,y,int((x,y) in at_start),at_start.get((x,y),0),at_start.get((x,y),0)%23)
           for y in range(-4,2) for x in range(-22,-15)))
    print('Final one million literal moves and all raw counts match')

if __name__=='__main__':
    run(Path(sys.argv[1]),Path(sys.argv[2]),Path(sys.argv[1])/'overlap')
