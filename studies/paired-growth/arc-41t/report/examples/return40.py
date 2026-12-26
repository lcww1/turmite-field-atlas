"""Compare two near-identical approaches to the two 43-column targets.
Python 3.10+, no dependencies. Run next to return40.gz. Pre-read clocks.
The intervention table tests frozen connectivity after the measured trip.
The next physical visit is checked separately on unedited boards.
"""
from pathlib import Path
from struct import iter_unpack
from itertools import product
from gzip import decompress
import csv, sys

H=(0,0,0)
U=(43,1,2)
L=(43,-2,1)
D=((0,1),(1,0),(0,-1),(-1,0))
T0=38941871821064
T1=39014883416000
T2=39389627636360
THIRD=(4,14,20,15,5,8,6,1,10,3,12,9,13,26,7,21,0,17,16,18,25,23,19,11,22,2,24)
EARLY=(13,7,16,1,6,4,8,3,10,5,12,24,14,9,26,17,20,21,15,18,2,25,19,22,11,0,23)
LATE=(5,14,16,1,6,4,8,3,10,21,12,9,13,26,7,17,20,0,15,18,25,23,19,11,22,2,24)

def need(ok):
    if not ok:raise ValueError('inconsistent replay')
def index(p):
    x,y=p[:2]
    need(-55<=x<=76 and -76<=y<=75)
    return (y+76)*132+x+55
def readcases():
    return {t:(r+1,d) for t,r,d in iter_unpack('<QQ20064s',decompress(Path(__file__).with_suffix('.gz').read_bytes()))}
def right(c):return c==0 or c>=5
def jump(p,c):
    x,y,h=p
    h=(h+(1 if right(c) else -1))%4
    return x+D[h][0],y+D[h][1],h
def trip(d,start=H,write=False):
    z=start;path=[]
    while True:
        need(len(path)<40128)
        path.append(z);j=index(z);v=d[j]
        if write:d[j]=(v+1)%10
        z=jump(z,v)
        if z==start:return path
def table(d,sites,upper=U,lower=L):
    # Suppress only the changes of the six upper sites and their reflections.
    # List each legal pair of headings in parity order. Skip all other nodes.
    nodes=[H,upper,lower]
    for lower in [False,True]:
        for x,y in sites:
            if lower:y=-1-y
            h=(x+y)%2
            nodes.extend([(x,y,h),(x,y,h+2)])
    need(len(set(nodes))==27)
    nxt=[]
    for z in nodes:
        p=next(p for p in trip(d,z)[1:]+[z] if p in nodes)
        nxt.append(nodes.index(p))
    need(sorted(nxt)==list(range(27)))
    return nodes,tuple(nxt)
def compressed(nxt,bits):
    j=0;seen=[]
    while not seen or j:
        need(j not in seen)
        seen.append(j)
        if j>=3 and bits[((j-3)//2)%6]:j+=1 if j%2 else -1
        j=nxt[j]
    return seen
def law(t,bits):
    a,b,c,d,e,f=bits
    if t==T2:return bool(not a and (c or (not d and not e and f)))
    gate=c or (a and not b)
    return bool(gate and not d and not f if t==T0 else gate or (not d and not e and f))
def controls(t,src,upper=U,lower=L):
    end=bytearray(src);path=trip(end,write=True)
    n=len(path)//2
    sites=[z[:2] for z in path[n-6:n]]
    need(len(set(sites))==6)
    baseline=end.copy()
    observed=[];choices=[]
    for x,y in sites:
        j=index((x,y));k=index((x,-1-y))
        count=sum(z[:2]==(x,y) for z in path)
        need(count in (1,2) and src[j]==src[k] and end[j]==end[k]==(src[j]+count)%10)
        baseline[j]=baseline[k]=src[j]
        observed.append(int(right(src[j])!=right(end[j])))
        # Keep every turn of this trip fixed. Change the turn available at its end.
        options=[[],[]]
        for c in range(10):
            if all(right((c+i)%10)==right((src[j]+i)%10) for i in range(count)):
                options[int(right(c)!=right((c+count)%10))].append(c)
        need(all(options))
        choices.append(options)
    need(observed==([1,1,1,0,0,1] if t==T0 else [1,1,1,0,0,0] if t==T1 else [0,0,0,0,0,1]))
    nodes,nxt=table(baseline,sites,upper,lower)
    need(nxt=={T0:EARLY,T1:LATE,T2:THIRD}[t])
    rows=[]
    for bits in product((0,1),repeat=6):
        f=bytearray(src);weight=1
        for bit,(x,y),opt in zip(bits,sites,choices):
            j=index((x,y));k=index((x,-1-y))
            f[j]=f[k]=min(opt[bit],key=lambda c:min((c-src[j])%10,(src[j]-c)%10))
            weight*=len(opt[bit])
        need(trip(f,write=True)==path)
        if list(bits)==observed:need(f==end)
        full=trip(f)
        route=compressed(nxt,bits)
        need([nodes.index(z) for z in full if z in nodes]==route)
        need((upper in full)==(lower in full)==law(t,bits))
        rows.append(dict(home=t,setting=''.join(map(str,bits)),observed=int(list(bits)==observed),
            assignments=weight,linked=int(upper in full),length=len(full),route=' '.join(map(str,route))))
    print(t,sites,'linked',sum(r['linked'] for r in rows),'of 64. Digit assignments',sum(r['assignments'] for r in rows))
    return rows

def visits(t,src):
    grid=bytearray(src);z=H;reads=[];spans=[]
    linked=[H in trip(grid,u) for u in (U,L)]
    for i in range(40128):
        j=index(z);c=grid[j]
        if z in (U,L):reads.append((t+i,z,c))
        grid[j]=(c+1)%10
        z=jump(z,c)
        if c in (0,4):
            now=[q in trip(grid) for q in (U,L)]
            for arm in range(2):
                if now[arm]!=linked[arm]:spans.append((i,arm,int(now[arm])))
            linked=now
        if z==H:return i+1,grid,reads,spans
    raise ValueError('no return')
def main():
    cases=readcases()
    results=[]
    for t in (T0,T1):results.extend(controls(t,cases[t][1]))
    if '--csv' in sys.argv:
        with open(sys.argv[sys.argv.index('--csv')+1],'w',newline='')as f:
            out=csv.DictWriter(f,results[0].keys(),lineterminator='\n');out.writeheader();out.writerows(results)
    for t in (38860736695064,38941274601000,T0,T1):
        r,g=cases[t];length,end,reads,edges=visits(t,g)
        before,after=[tuple(len(trip(q,u))for u in (U,L)) for q in (g,end)]
        need(not reads and (H in trip(end,U))==(H in trip(end,L))==(t==T1))
        print(t,'trip',r,'length',length,before,'to',after,'changes (offset, arm, connected)',edges)
    need(edges==[(160,0,1),(161,0,0),(162,0,1),(169,1,1)])
    need(length==332 and cases[T1+length]==(r+1,end))
    n,final,reads,changes=visits(T1+length,end)
    need(n==332 and reads==[(39014883416478,U,0),(39014883416517,L,0)])
    need(changes==[(155,0,0),(196,1,0)] and all(len(trip(final,z))==20 for z in (U,L)))
    print('Next physical reads',reads,'then separate 20-pose circuits.')
if __name__=='__main__':main()
