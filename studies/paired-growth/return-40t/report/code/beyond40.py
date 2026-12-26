"""Continue all unaligned edits from their own last exact home, in whole trips.
The work files are restartable. A shared interval is used only when every
site touched by that interval has exactly the same initial count."""
from rescue40 import *
from time import monotonic
import os
halfwords=struct.Struct('<10032Q')
def full(a):
    raw=halfwords.pack(*a)
    return whole(raw)
def literal(a,n):
    return subprocess.check_output(['work/peel38'],input=struct.pack('<QQ',sum(a)*2,n)+full(a)).decode().strip().split(',')
def back(a,n):
    d=subprocess.check_output(['work/halfback40',str(n)],input=halfwords.pack(*a))
    moves,trips=struct.unpack_from('<QQ',d)
    b=halfwords.unpack_from(d,16)
    need((sum(a)-sum(b))*2==moves and moves>=n and all(i>=j for i,j in zip(a,b)))
    return moves,trips,b
def start(i):
    raw=(OUT/f'{i}.home').read_bytes()
    a=halfwords.unpack_from(raw,SZ//2)
    need(raw==full(a))
    return a
def compare(i):
    a=start(i)
    moves,trips,b=back(a,10**7)
    r=literal(a,moves)
    need(r[0]=='open' and r[3:6]==['0','0','0'])
    raw=subprocess.check_output(['work/rewind39'],input=struct.pack('<4Q',sum(a)*2,sum(b)*2,origin,0)+full(a))
    need(raw==struct.pack('<2Q',origin,0)+full(b))
    print(i,'literal checks',moves,trips,flush=True)
def run(group,stop):
    cases=sorted(int(r['index'])for r in read(B/'recovery40.csv')if int(r['reference'])==group)
    vals={i:start(i)for i in cases}
    for i in cases:compare(i)
    rows=[];begin=monotonic()
    for block in range(1,stop+1):
        left=set(vals)
        if not left:break
        while left:
            k=min(left);a=vals[k]
            cache=OUT/f'{block}.{k}.cache'
            if cache.exists() and '--check' not in sys.argv:
                d=cache.read_bytes();need(d[:32]==sha256(full(a)).digest())
                moves,trips=struct.unpack_from('<QQ',d,32);b=halfwords.unpack_from(d,48)
            else:
                moves,trips,b=back(a,10**10)
                tmp=cache.with_suffix('.tmp')
                tmp.write_bytes(sha256(full(a)).digest()+struct.pack('<QQ',moves,trips)+halfwords.pack(*b))
                tmp.replace(cache)
            used=[j for j in range(len(a))if a[j]!=b[j]]
            cohort=[i for i in sorted(left) if all(vals[i][j]==a[j] for j in used)]
            need(k in cohort)
            for i in cohort:
                current=vals[i]
                result=list(current)
                for j in used:result[j]=b[j]
                need(sum(result)*2==sum(current)*2-moves)
                v=literal(result,0)
                if v[0]!='open':
                    print('defect',i,block,v,flush=True)
                    v=literal(current,moves)
                    need(v[0]!='open')
                    del vals[i]
                else:vals[i]=result
                rows.append(dict(index=i,block=block,shared_with=k,start=2*sum(current),end=2*sum(result),
                       moves=moves,trips=trips,sites=len(used),verdict=v[0],steps=int(v[1]),
                       clock=v[2],x=v[3],y=v[4],h=v[5],colour=v[6],budget=v[7],digest=sha256(full(result)).hexdigest()))
                left.remove(i)
            print(block,cohort,moves,trips,len(used),round(monotonic()-begin,1),flush=True)
        if '--check' not in sys.argv:dump(B,'beyond'+str(group),rows)
    if '--check' in sys.argv:dump(B,'beyond'+str(group),rows)
if __name__=='__main__':
    with ThreadPoolExecutor(max_workers=2)as pool:
        jobs=[pool.submit(run,g,int(sys.argv[1]))for g in (33234579148228,33615939207516)]
        for j in jobs:j.result()
