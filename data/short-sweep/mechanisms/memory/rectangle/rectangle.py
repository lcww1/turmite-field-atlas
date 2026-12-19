"""Check the external LLRRRL example and derive its complete read-age spectrum.
Inputs: Lutfalla's highway.js, new scratch directory, optionally the Golly bridge root.
No JavaScript is executed. Only a named JSON literal is parsed.
"""
import csv
import hashlib
import json
import shutil
import subprocess
import sys
from collections import Counter, defaultdict
from pathlib import Path

if not __debug__:
    raise RuntimeError("Run with assertions enabled")
source = Path(sys.argv[1])
dest = Path(sys.argv[2]).resolve()
dest.mkdir()
G = Path(sys.argv[3]).resolve() if len(sys.argv)>3 else None
raw = source.read_bytes()
digest = hashlib.sha256(raw).hexdigest()
assert digest == "b0b026c8d149ef42beef616b80b8d4ec529e0b2a26ef9e53c72015fd1861cdc0",digest
seed = json.JSONDecoder().raw_decode(raw.decode().split('let llrrrl_rectangle = ',1)[1])[0]
word=seed['antword']
X,Y=seed['antposition']
assert word=='LLRRRL' and seed['antdir']=='ANTUP'
initial={(i-X,Y-j):v for i,row in enumerate(seed['grid']) for j,v in enumerate(row) if v}
assert len(initial)==103 and all(1<=v<6 for v in initial.values())
assert max(max(abs(x),abs(y)) for x,y in initial)<128
print("Input",digest,"LLRRRL, 103 painted, north at (0,0)")
F,J,q,B,M,H=600,128,2,16,64,16
def clock(n):
    return n*(64*n+536)
def turn(x,y,h,v):
    h=(h+(-1 if word[v]=='L' else 1))%4
    return x+(0,1,0,-1)[h],y+(1,0,-1,0)[h],h
def rot(z,n):
    x,y=z
    for _ in range(n%4):
        x,y=-y,x
    return x,y
def diff(x,y):
    return x[0]-y[0],x[1]-y[1]
def scale(k,z):
    return k*z[0],k*z[1]
def ratio(x,y):
    for a,b in zip(x,y):
        if b:
            k=a//b
            return k if x==scale(k,y) else None
    raise AssertionError("zero divisor")

# Extract old-colour samples at revolution zero and one. The listed offsets
# identify where to insert an 8-step link repeated n times in revolution n.
board=dict(initial)
trace=[]
x=y=h=0
for t in range(clock(2)):
    v=board.get((x,y),0)
    board[x,y]=(v+1)%6
    trace.append(v)
    x,y,h=turn(x,y,h,v)
cuts=[115,122,133,160,277,292,311,346,397,408,423,454,511,530,553,592]
parts=[]
last=0
for i,t in enumerate(cuts):
    parts.extend([trace[last:t],trace[F+t+8*i:F+t+8*(i+1)]])
    last=t
parts.append(trace[last:F])
assert sum(map(len,parts[::2]))==F and sum(map(len,parts[1::2]))==J
NE,NW=(q,q),(-q,q)
# At copy j of a repeated part the shift is (n-j)r+j*s. The local head
# heading is restored after each copy. Check the side transitions.
x=y=h=0
r=NE
blocks=[]
stats=[]
f=a=0
for ix,part in enumerate(parts):
    start=x,y,h
    pts=[]
    for v in part:
        pts.append((x,y,v))
        x,y,h=turn(x,y,h,v)
    L=0
    s=None
    if ix%2:
        assert len(part)==8 and h==start[2]
        L=len(part)
        s=(r[0]+x-start[0],r[1]+y-start[1])
        assert s==rot(r,1)
        x,y,h=start
    stats.append((f,a,L))
    if L:
        a+=L
    else:
        f+=len(part)
    assert abs(r[0])==abs(r[1])==q
    assert all(max(abs(x0),abs(y0))<=B for x0,y0,c in pts)
    blocks.append((r,s,pts))
    r=s or r
assert (x,y,h)==(2,2,0) and r==NE and (f,a)==(F,J)
print("Revolution",F,J,"bound",B,"parts",len(parts),"link offsets",cuts)

# At radius 2n+a, orient the four sides counterclockwise from NE, each
# including its first corner only. Local site is (2n+a-4h-b,2n+a).
# Thus 0<=h<n+int(b<2a). At n>=64 a visit in block n+k has |k|<=8.
assert q*9>B+1 and (M-8)*q-B>=0
def record(ix,u,k,copy_n,copy_h,l,old,vis):
    f,a,L=stats[ix]
    A=k*J+a+copy_n*L
    C=copy_h*L
    I=k*F+J*k*(k-1)//2+f+k*a+l*L+u
    vis.append((k,ix,I,A,C,old))
interior=Counter()
corners=Counter()
records=[]
checks={n:{} for n in (64,77,100)}

def census(site,vis,kind,tag):
    vis.sort()
    assert vis
    prev=None
    for rank,(k,ix,I,A,C,old) in enumerate(vis):
        assert old==rank%6,(site,vis)
        gap=intercept=0
        if prev:
            gap=A-prev[0]
            assert C==prev[1] and gap>=0
            intercept=I-prev[2]
            assert gap*M+intercept>0
        if old==0:
            gap=intercept=0
        kind[gap]+=1
        records.append((*site,tag,rank,old,k,ix,A,C,I,gap,intercept))
        prev=A,C,I
    # Save the exact predicted sites and visit clocks for three complete rings.
    side,a,b,t=site
    for n,profile in checks.items():
        hs=range(H,n-H+1) if tag=='inner' else [t if tag=='start' else n+t]
        for h in hs:
            z=rot((2*n+a-4*h-b,2*n+a),side)
            assert z not in profile
            profile[z]=[(clock(n)+A*n+C*h+I,c) for k,ix,I,A,C,c in vis]

for side in range(4):
    R=rot(NE,side)
    S=rot(NW,side)
    for a in range(2):
        for b in range(4):
            extra=int(b<2*a)
            vis=[]
            # Central sites H <= h <= n-H are too far from adjacent sides.
            assert 4*H-1-3>2*8+B
            for ix,(r,s,pts) in enumerate(blocks):
                if r!=R or s!=S:
                    continue
                for u,(x,y,old) in enumerate(pts):
                    E=rot((x,y),-side)
                    if (a-E[1])%2:
                        continue
                    k=(a-E[1])//2
                    if abs(k)>8:
                        continue
                    num=E[0]+2*k-a+b
                    if num%4:
                        continue
                    l=num//4
                    assert H+l>=0 and -H+l<k
                    record(ix,u,k,0,1,l,old,vis)
            census((side,a,b,0),vis,interior,'inner')
            # Corner sites c+n*cr. Opposite fixed points and nonincident
            # sides cannot reach the required sign in a fixed coordinate.
            assert 2*M-64>0 and 2*(M-8)-B>0
            for cr,indices,label in [(R,range(H),'start'),(S,range(-H+1,extra),'end')]:
                for t in indices:
                    d=rot((a-b-4*t,a),side)
                    assert max(abs(d[0]),abs(d[1]))<=64
                    vis=[]
                    for ix,(r,s,pts) in enumerate(blocks):
                        if cr not in (r,s):
                            continue
                        for u,(x,y,old) in enumerate(pts):
                            v=diff(d,(x,y))
                            if not s:
                                k=ratio(v,r)
                                if k is not None and -8<=k<=8:
                                    record(ix,u,k,0,0,0,old,vis)
                            else:
                                other=s if r==cr else r
                                direction=diff(other,cr)
                                k=v[0]//cr[0] if direction[0]==0 else v[1]//cr[1]
                                if abs(k)>8:
                                    continue
                                l=ratio(diff(v,scale(k,cr)),direction)
                                if l is None or l<(cr==s):
                                    continue
                                assert l<M+k
                                record(ix,u,k,int(cr==s),0,k-l if cr==s else l,old,vis)
                    census((side,a,b,t),vis,corners,label)
with (dest/'classes.csv').open('w',newline='') as output:
    writer=csv.writer(output,lineterminator='\n')
    writer.writerow('side a b h_offset region rank old k part A C I gap_slope gap_intercept'.split())
    writer.writerows(records)
print('Interior slopes',sorted(interior.items()))
print('Corner slopes',sorted(corners.items()))
print('Largest slope witness',max(records,key=lambda e:e[-2:]))
# At the normalized atom d=4 compare lag squared against 16 times
# the departure clock. Interior equality at leading order leaves a linear test.
inner=[row for row in records if row[4]=='inner']
assert Counter(row[5] for row in inner)==Counter({i:32 for i in range(4)})
strict=0
for row in inner:
    A,C,I,slope,intercept=row[-5:]
    if slope==0:
        continue
    assert slope==32 and C==8
    coeff=4*intercept-536-A
    assert coeff<0 or coeff>8
    strict+=int(coeff>8)
print('Strict threshold at 4 sqrt(t)',strict,'out of',len(inner))

assert sum(interior.values())==J
for n,profile in checks.items():
    assert len(profile)==32*n+8
    assert all(max(abs(x),abs(y))//2==n for x,y in profile)
    assert sum(map(len,profile.values()))==J*(n-2*H+1)+sum(corners.values())

# Reconstruct the actual finite start and check it with literal steps.
# For |z|_infty<128, no block m>=72 can ever touch z. The complete
# finite comparison covers far more than these 72 blocks.
assert q*72-B>=2*M
seen={n:defaultdict(list) for n in checks}
board=dict(initial)
x=y=h=0
def snapshot(t):
    return dict(format='turmite-golly-state-v1',rule=word,step=t,head=[x,y,h,1],
                cells=sorted([[i,j,c] for (i,j),c in board.items() if c],key=lambda c:(c[1],c[0])))
def canonical(obj):
    return (json.dumps(obj,sort_keys=True,separators=(',',':'))+'\n').encode()
seedfile=dest/'seed.json'
seedfile.write_bytes(canonical(snapshot(0)))
if G:
    src=dest/'bridge/src'
    src.mkdir(parents=True)
    for fn in ('bridge.py','rule_tree.py','generate_rule.py'):
        shutil.copyfile(G/'src'/fn,src/fn)
times={600,1328,36320,1000000}
def endpoint(t):
    expected=snapshot(t)
    code=hashlib.sha256(canonical(expected)).hexdigest()
    status="literal"
    if G:
        target=dest/f'gol{t}'
        result=subprocess.run([sys.executable,'-B',str(src/'bridge.py'),'run',word,str(t),
                         '--seed',str(seedfile),'--output',str(target)],check=True,capture_output=True,text=True)
        candidate=json.loads((target/'state.json').read_text())
        assert result.stdout.strip()==code and candidate==expected
        status="Golly 5.0 full state agrees"
    print(t,status,"head",expected["head"],"nonzero",len(expected["cells"]),"SHA256",code)

t=0
n=0
visits=[]
while t<1000000:
    assert t==clock(n) and (x,y,h)==(2*n,2*n,0)
    for ix,part in enumerate(parts):
        for _ in range(n if ix%2 else 1):
            for claim in part:
                z=x,y
                old=board.get(z,0)
                assert old==claim,(t,z,old,claim)
                visits.append((z,old))
                level=max(abs(x),abs(y))//2
                if level in seen:
                    seen[level][z].append((t,old))
                board[z]=(old+1)%6
                x,y,h=turn(x,y,h,old)
                t+=1
                if t in times:
                    endpoint(t)
    n+=1
assert t==clock(n) and (x,y,h)==(2*n,2*n,0)
print("Literal prefix checked",t,"departures",n,"complete revolutions")
for level,expected in checks.items():
    assert n>level+8 and expected==seen[level]
    print("Ring",level,"all",len(expected),"sites and",sum(map(len,expected.values())),"ordered departure times and old colours agree")

# Reverse first-future-read count. By the shell bound, no later event can
# hit the pre-cut paint (including the finite seed) for the selected cuts.
assert 2*100+B<q*n-B
samples={}
for m in (64,80,100):
    for theta in range(0,J+1,8):
        u=clock(m)+theta*m
        samples[u]=(m,theta)
live=set()
measured=[]
for i in range(len(visits)-1,-1,-1):
    z,old=visits[i]
    if old:
        live.add(z)
    else:
        live.discard(z)
    if i in samples:
        m,theta=samples[i]
        model=m*(16+abs(theta%64-32)//2)
        measured.append((m,theta,i,len(live),model,len(live)-model))
assert len(measured)==len(samples)
with (dest/'literal.csv').open('w',newline='') as f:
    writer=csv.writer(f,lineterminator='\n')
    writer.writerow('revolution theta cut live leading residual'.split())
    writer.writerows(reversed(measured))
print("Direct live-count recovery at",len(measured),"cuts, residual range",min(x[-1] for x in measured),max(x[-1] for x in measured))
