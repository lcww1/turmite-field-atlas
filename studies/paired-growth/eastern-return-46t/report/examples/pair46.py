"""The two trips that first opened the eastern loop. Python 3.10+.
Explore only the fixed 912 moves following the earlier home. Control edits
are local tests, without any claim that the edited boards arise naturally.
"""
from eastern46 import *
from hashlib import sha256
T=45218309932144
U=45218309932580
JOIN=45218309932811
STOP=45218309933056
A=(45,1);B=(45,-2);C=(44,1)
def cell(xy):return idx((*xy,0))
def recovered():
    # The inverse step first backs up along the heading, then undoes
    # the digit change and the turn. The physical capture provides a check.
    u,k,d=next(iter_unpack('<QQ20064s',decompress(Path(__file__).with_name('eastern46.gz').read_bytes())))
    check(u==U)
    p=H;f=bytearray(d)
    for t in reversed(range(T,u)):
        x,y,h=p;x-=D[h][0];y-=D[h][1];i=idx((x,y,h))
        f[i]=c=(f[i]-1)%10;p=(x,y,(h+(1 if 1<=c<=4 else -1))%4)
        check((p==H)==(t==T))
    check(sha256(f).hexdigest()=='f243a4c1bfdbfc561dc31e36b43679055c5b407baa000a2113ed4102377d9e54')
    check(f[cell(A)]==f[cell(B)]==1)
    return f,d

def trace_window(f,t=T,one=False):
    d=bytearray(f);p=H;events=[];visits=[];moves=[]
    cycle=ring(d,Z);check(H not in cycle)
    cells=set(map(idx,cycle));linked=False
    while t<STOP:
        i=idx(p);c=d[i];v=p
        p=step(d,p,True);moves.append(p)
        if v[:2]in (A,B,C,(44,3)) or v==Z:visits.append((t,v,c))
        if c in (0,4)and i in cells:
            cycle=ring(d,Z);cells=set(map(idx,cycle))
            active=H in cycle
            if linked!=active:events.append((t,v,c,active))
            linked=active
        t+=1
        if one and p==H:break
    return t,d,events,visits,moves

def historical():
    source=Path(__file__).with_name('pair46.csv')
    with source.open()as f:
        for r in csv.DictReader(f):
            offsets={}
            for s in r['upper_changes'].split():
                x,y,m=map(int,s.split('/'))
                for k in (y,-1-y):offsets[x,k]=m
            check(offsets[A]==offsets[B]==-2)
            yield int(r['index']),offsets

def compact(events):
    check(len(events)in (0,2))
    if not events:return ()
    a,b=events
    check(a[3]and not b[3]and a[1:3]==((44,3,1),0))
    return a[0],b[0]-a[0]
def main():
    f,d=recovered()
    # Optional comparison in the full bundle against independent captured
    # home boards and the original 103 offset rows.
    if '--archive' in __import__('sys').argv:
        data=Path(__file__).resolve().parents[1]
        archive=data/'witness/boards46.gz'
        records=iter_unpack('<QQ20064s',decompress(archive.read_bytes()))
        check([(t,b) for t,k,b in records if t in (T,U)]==[(T,f),(U,d)])
        with (data/'reference/inverse38.csv').open()as inp:
            rows=[(r['index'],r['upper_changes'])for r in csv.DictReader(inp)if r['test']=='open']
        with Path(__file__).with_name('pair46.csv').open()as inp:
            check(rows==[(r['index'],r['upper_changes'])for r in csv.DictReader(inp)])
    _,_,ev,vs,ref=trace_window(f)
    check(compact(ev)==(JOIN,34))
    check(not any(p==Z for t,p,c in vs))
    check(trace_window(f,one=True)[:2]==(U,d))
    # Compare all controls up to the same physical clock.
    indices=set()
    for j,edits in historical():
        check(j not in indices);indices.add(j)
        b=f.copy()
        for xy,m in edits.items():b[cell(xy)]=(b[cell(xy)]+m)%10
        _,_,events,reads,moves=trace_window(b)
        check(not events and not any(p==Z for t,p,c in reads))
        first=next(i for i,(p,q) in enumerate(zip(ref,moves))if p!=q)
        check(first+T==45218309932358)
        check((T+first,(45,1,2),9) in reads and (T+first,(45,1,2),1) in vs)
        b[cell(A)]=f[cell(A)];b[cell(B)]=f[cell(B)]
        _,_,after,_,path=trace_window(b)
        check(path==ref and after==ev)
    check(len(indices)==103)
    print('103 controls, no join. Restoring just the pair recovers 103 paths and both membership changes.')
    print('upper lower / next home / guard digit / natural opening in trial / after resetting guard to 4 / single-cell repairs')
    for a,b,delay,west,expected in [(1,1,0,0,34),(1,9,12,45218309932371,58),(9,1,12,45218309932359,74),(9,9,0,45218309932359,70)]:
        h=f.copy();h[cell(A)]=a;h[cell(B)]=b
        t,g,prior,visits,path=trace_window(h,one=True)
        check(t==U+delay and not prior)
        check([s for s,p,c in visits if p==(44,1,3)and c==4]==([west]if west else []))
        check(g[cell(C)]==(5 if west else 4))
        _,_,e,vs,_=trace_window(g,t)
        check((t+227,(44,1,1),g[cell(C)])in vs)
        check(compact(e)==(() if west else (JOIN,34)))
        r=g.copy();r[cell(C)]=4
        _,_,restored,_,steps=trace_window(r,t)
        check(compact(restored)==(JOIN+delay,expected))
        check(steps[226:231]==[(44,1,1),(44,2,0),(43,2,3),(43,3,0),(44,3,1)])
        repairs={}
        for i in range(len(g)):
            if g[i]==d[i]:continue
            q=g.copy();q[i]=d[i]
            _,_,test,_,_=trace_window(q,t)
            if test:repairs[i%132-55,i//132-76]=compact(test)
        goal={C:(JOIN+delay,expected)}if west else {}
        if delay:goal[45,0]=(JOIN+16,86 if a==1 else 90)
        check(repairs==goal)
        print(a,b,t,g[cell(C)],compact(e),compact(restored),repairs)
    q=bytearray(d);q[cell(C)]=5
    check(compact(trace_window(q,U)[2])==(JOIN+12,46))
    print('Changing 4 to 5 on the natural home board alone delays the connection by 12.')
if __name__=='__main__':main()
