"""Start-board-only RLLLLRRRRR forecasts, pre-departure clocks. No observation inputs."""
from pathlib import Path
from collections import Counter
from hashlib import sha256
from struct import iter_unpack
from span44 import *
from long33 import undo
import subprocess,os,time,json,sys
R=Path('report')
START=55*10**12
END=60*10**12
GAP=10**10
MID=76*132
MARKS={'probe':(46,6,2),'entry':(45,4,1),'gate':(46,5,1),'east':(48,7,1),'north':(-6,46,0)}
def digest(s):return sha256(s).hexdigest()
def whole(s):
    check(len(s)==MID)
    return bytearray(b''.join(s[k:k+132]for k in range(MID-132,-1,-132))+s)
def start():
    buf=(R/'input/fifty-five-trillion.bin').read_bytes()
    counts=[i for i,t in iter_unpack('<QQ',buf)]
    check(len(counts)==20064 and sum(counts)==START)
    d=bytearray(a%10 for a in counts);initial=d[:]
    p=(4,2,2)
    for n in range(88):
        x,y,h=p;u,v=D[h];j=idx((x-u,y-v,h))
        d[j]=(d[j]-1)%10;counts[j]-=1
        p=(x-u,y-v,(h+(1 if 1<=d[j]<=4 else -1))%4)
        check(p!=H or n==87)
    check(p==H and whole(d[MID:])==d and all(counts[i]==counts[(151-i//132)*132+i%132] for i in range(MID)))
    b=d[:]
    for _ in range(88):
        check(not outer(p));p=step(b,p,True)
    check(b==initial and p==(4,2,2))
    return d
def radius(L):return min(max(abs(x),y,-1-y)for x,y,h in L)
def orbit(d,p,flips):
    q=p;result=[]
    while True:
        result.append(q)
        q=step(d,opposite(q)if idx(q)in flips else q)
        if q==p:return result
        check(len(result)<=40128)
def schedules(d,L):
    count=Counter();switch={}
    for i,p in enumerate(L):
        j=idx(p);check(j not in switch)
        if (d[j]+count[j])%10 in (0,4):switch[j]=i
        count[j]+=1
    return switch
def assess(d,p,L,q,clock,home):
    # Every quantity comes from the board immediately before this join.
    i=L.index(p);new=q[1:]+q[:1];before=L[:i+1];S=L[i+1:]
    due=schedules(d,S);switches=set(due)|{idx(p)}
    closing=orbit(d,H,switches)
    zlist=[('band',new[(len(new)-1)//4])]if eligible(p)else []
    for tag,z in MARKS.items():
        if z in q:zlist.append((tag,z))
    for name,z in zlist:
        pref=before+new[:new.index(z)]
        sites={idx(v)for v in pref}
        clash=sum(idx(v)in sites for v in S)
        js=[a for j,a in due.items() if j in sites]
        first=min(js)+1 if js else 0
        arrival=closing.index(z)if z in closing else 0
        if not first:check(arrival==len(pref))
        yield [name,clock,list(p),list(z),len(new),len(pref),len(S),clash,first,
               list(S[first-1]) if first else [],arrival,len(closing)]
def trips(t,d,v):
    # Forecast end radii from the home field and frozen trip, before the trip's writes.
    path=ring(d);check(len(path)==v-t)
    flips=set(schedules(d,path));migration=[]
    for name,z in MARKS.items():
        loop=ring(d,z)
        if H not in loop and not any(idx(w)in flips for w in loop):continue
        nxt=orbit(d,z,flips)
        migration.append([name,len(loop),radius(loop),int(H in loop),len(nxt),radius(nxt),int(H in nxt)])
    a=d[:];joins=[]
    for j,p in enumerate(path):
        if a[idx(p)]in(0,4) and (eligible(p)or migration):
            q=ring(a,opposite(p))
            if H not in q and (eligible(p) or any(z in q for z in MARKS.values())):
                joins.extend(assess(a,p,ring(a),q,t+j,t))
        check(step(a,p,True)==path[(j+1)%len(path)])
    return [t,v,joins,migration],a
def mask(d):
    flags=bytearray(ports)
    for z in MARKS.values():
        for x,y,h in ring(d,z):
            j=max(y,-1-y)*132+x+55;flags[j]=max(flags[j],1)
            if (x,y,h)==H:flags[55]=2
    return flags
ports=bytes(int(max(abs(k%132-55),k//132)>=35)for k in range(MID))
def forecast(end=END):
    d=start();u=START-88;rank=0
    for cap in range(START+GAP,end+GAP,GAP):
        cap=min(cap,end);rows=[]
        while u<cap:
            out=subprocess.check_output(['work/extra47',str(cap-u)],input=d[MID:]+mask(d))
            head,buf=out.split(b'\n',1)
            hit,moves,n,_,span=map(int,head.split())
            check(moves>0 and n>0)
            e=whole(buf);v=u+moves;rank+=n
            if hit:
                b,steps=undo(e);check(steps==span)
                row,final=trips(v-span,b,v)
                check(final==e)
                if row[2]or row[3]:rows.append(row)
            d=e;u=v
        t=u;b=d;i=rank
        while t>cap:
            b,j=undo(b);t-=j;i-=1
        yield dict(cap=cap,home=t,rank=i,board=digest(b),events=rows)
if __name__=='__main__':
    for block in forecast():
        name=str(block['cap'])+'.json'
        raw=(json.dumps(block,separators=(',',':'))+'\n').encode()
        files=[R/'forecasts/growth'/name,R/'raw/predictions'/name]
        if '--check'in sys.argv:check(files[0].read_bytes()==raw);continue
        for f in files:
            check(not f.exists());tmp=f.with_suffix('.part')
            with tmp.open('xb')as h:h.write(raw);h.flush();os.fsync(h.fileno())
            check(tmp.read_bytes()==raw)
            if f==files[1]:
                with (R/'forecasts/deposited.txt').open('a')as h:
                    print(block['cap'],digest(raw),time.time_ns(),file=h,flush=True);os.fsync(h.fileno())
            tmp.rename(f)
        print(block['cap'],len(block['events']),sum(len(r[2])for r in block['events']),flush=True)
