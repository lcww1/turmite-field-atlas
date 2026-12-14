"""Supplementary checks on motion between saved clocks, using the exact departure counts."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from analysis import *
def physical(s):
    return {k:s[k] for k in 't side x y heading west east south north visited bytes'.split()}
def inverse_tail(a,f,b,g,limit=8192):
    # Undo the final steps of a segment. The endpoint heading identifies the
    # predecessor. Its pre-read colour determines the old heading uniquely.
    counts={p:v[0] for p,v in g.items()}
    last=set()
    x,y,h=pose(b)
    stop=max(a['t'],b['t']-limit)
    for t in range(b['t']-1,stop-1,-1):
        dx,dy=directions[h];x-=dx;y-=dy
        p=x,y
        if p not in last:
            check(g[p][1]==t,('last write differs',t,p))
            last.add(p)
        counts[p]-=1
        check(counts[p]>=f.get(p,(0,-1))[0],('negative increment',p))
        h=(h+(-1 if word[counts[p]%10]=='R' else 1))%4
    check(last=={p for p,(_,t) in g.items() if t>=stop},('tail support',stop))
    full=stop==a['t']
    if full:
        check((x,y,h)==pose(a) and all(counts[p]==f.get(p,(0,-1))[0] for p in counts),'inverse state')
    return dict(start=a['t'],end=b['t'],first_undone_clock=stop,steps=b['t']-stop,
                verified_last_writes=len(last),whole_segment=full,start_x=x,start_y=y,start_heading=h)
def support(a,f,b,g):
    inc={pt:k-f.get(pt,(0,-1))[0] for pt,(k,t) in g.items() if k>f.get(pt,(0,-1))[0]}
    moves=b['t']-a['t']
    check(sum(inc.values())==moves,'segment steps')
    # Each site's parity fixes the outgoing axis in a walk that turns by 90 degrees.
    # On a checkerboard, all departures from even parity are horizontal.
    for axis in (0,1):
        check(sum(c for (x,y),c in inc.items() if (x+y)%2==axis)==moves//2+int(moves%2==1 and a['t']%2==axis),'axis count')
    return inc
def extents(pts):
    x,y=zip(*pts)
    return min(x),max(x),min(y),max(y)
