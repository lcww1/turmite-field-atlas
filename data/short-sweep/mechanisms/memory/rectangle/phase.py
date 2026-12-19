"""Live-site phase law, using first and last departure per open-side family."""
from collections import defaultdict,Counter
import csv,json,sys
from pathlib import Path
from fractions import Fraction as Q
if not __debug__:
    raise RuntimeError("Run with assertions enabled")

def profile(word,J,rows):
    assert sum(map(len,rows.values()))==J
    changes=defaultdict(Q)
    area=Q()
    for events in rows.values():
        assert [r[2] for r in events]==list(range(len(events)))
        assert len(events)<len(word)
        for sign,(a,c,_) in ((1,events[0]),(-1,events[-1])):
            assert c
            area-=sign*(Q(a)+Q(c,2))
            lo,hi=sorted([a,a+c])
            assert lo//J==(hi-1)//J
            changes[lo%J]+=Q(sign,abs(c))
            changes[(hi-1)%J+1]-=Q(sign,abs(c))
    # Independent check by summing the time before or after each endpoint,
    # without differentiating or imposing the mean.
    pairs=Counter((v[0][:2],v[-1][:2]) for v in rows.values())
    def ramp(t,a,c):
        return min(Q(1),max(Q(0),Q(t-min(a,a+c),abs(c))))
    def occupancy(t):
        r=Q()
        for ((a,c),(b,d)),num in pairs.items():
            assert a<=b and a+c<=b+d
            low=min(a,a+c)//J-1
            high=max(b,b+d)//J+1
            for k in range(low,high+1):
                r+=num*(ramp(t+k*J,a,c)-ramp(t+k*J,b,d))
        return r
    x=v=der=intg=Q()
    points=[]
    for y in sorted(set(changes)|{0,J}):
        z=v+(y-x)*der
        intg+=(y-x)*(v+z)/2
        x,v=y,z
        der+=changes[y]
        if x in (0,J) or changes[x]:
            points.append((x,v))
    assert v==der==0
    initial=(area-intg)/J
    for (u,l),(v,r) in zip(points,points[1:]):
        assert occupancy(u)==l+initial
        assert occupancy(v)==r+initial
        assert occupancy(Q(u+v,2))==initial+(l+r)/2
    print(word,'J',J,'mean per n',area/J,'extrema',min(v+initial for x,v in points),max(v+initial for x,v in points),'piecewise linear knots',len(points))
    print([(int(x),str(v+initial)) for x,v in points[:36]])
    return [(word,J,int(x),str(v+initial)) for x,v in points]

rows=defaultdict(list)
for r in csv.DictReader(open(sys.argv[1])):
    if r['region']=='inner':
        rows[r['side'],r['a'],r['b']].append(tuple(int(r[i]) for i in ('A','C','old')))
result=profile('LLRRRL',128,rows)

base=Path(sys.argv[2])/'expansion'
sys.path.insert(0,str(base/'source'))
from polygon import prepare,det
for name,word in [('LLRLRRLLLRLLLLRRLLLLL','LLRLRRLLLRLLLLRR'),
                  ('LLRLRRLLLRLRRRRRRRLLR','LLRLRRLLLRLRRRRRRR')]:
    ex=json.loads((base/'inputs/forks'/(name+'.json')).read_text())
    _,pieces,F,J=prepare(ex)
    rows=defaultdict(list)
    f=a=0
    for ix,(r,s,steps) in enumerate(pieces):
        if not s:
            f+=len(steps)
            continue
        P=len(steps)
        R,S=sorted([r,s])
        D=det(R,S)
        for j,(x,y,old) in enumerate(steps):
            b=(x,y)
            u=det(b,S)//D
            v=det(R,b)//D
            cell=(x-u*R[0]-v*S[0],y-u*R[1]-v*S[1])
            k=-u-v
            A=k*J+a+(0 if r==R else P)
            C=P if r==R else -P
            I=k*F+J*k*(k-1)//2+f+k*a+j-P*(v if r==R else u)
            rows[R,S,cell].append((k,ix,I,A,C,old))
        a+=P
    assert (f,a)==(F,J)
    result+=profile(word,J,{key:[(A,C,old) for k,ix,I,A,C,old in sorted(events)]
                   for key,events in rows.items()})
with open(sys.argv[3],"w",newline="") as f:
    w=csv.writer(f,lineterminator="\n")
    w.writerow(["word","J","phase","live_over_n"])
    w.writerows(result)
