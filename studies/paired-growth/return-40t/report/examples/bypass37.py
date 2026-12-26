"""Replay the 404-move preparation, the return to W and the next trip.
The three alternative arms need not be reachable from a blank board."""
import gzip
from history37 import *
points=((45,2),(45,-3),(46,2),(46,-3))
south=(43,-2,3)
startClock=36410982663164
westClock=36572788222944
wanted=[('-',319,'-',839),(4,323,843,847),(12,323,835,847),(4,315,827,831)]
def load():
    b=gzip.decompress((R/'trips37.gz').read_bytes())
    need(len(b)==2*SIZE)
    return bytearray(b[:SIZE]),bytearray(b[SIZE:])
def literal(d):
    f=d.copy();p=H;tr=[]
    for _ in range(2*SIZE):
        k=cells(p);need(k!=-1);v=f[k]
        tr.append((*p,v));f[k]=(v+1)%10;p=step(p,v)
        if p==H:return tr,f
    raise ValueError('No return within control limit')
def change(d,mask,c):
    f=d.copy()
    for j,z in enumerate(points):
        if mask>>(j//2)&1:
            k=ix(*z)
            need(d[k]==(c+1)%10)
            f[k]=c
    return f
def offsets(path):
    ps=[z[:3]for z in path];i=ps.index(T)
    return tuple(ps.index(p)-i if p in ps else '-' for p in ((45,1,2),W,(45,-2,3),south))
def arms(first,west,verbose=False):
    a,b=literal(first)
    actual,returned=literal(west)
    need(len(a)==404 and len(actual)==1252)
    need([v[:3]for v in a]==loop(first,H))
    need([v[:3]for v in actual]==loop(west,H))
    need([r[:3]for r in actual].index(T)==206)
    need([(j,r)for j,r in enumerate(a)if r[:2]in points]==[
       (184,(46,2,2,0)),(185,(45,2,3,0)),(218,(45,-3,0,0)),(219,(46,-3,1,0))])
    need(all(west[ix(*s)]==b[ix(*s)]==1 for s in points))
    need([j for j,r in enumerate(actual)if r[:2]in sites]==[206,1045])
    need(actual[525]==(*W,7))
    need([''.join(RIGHT[west[ix(x,y)]]for x,y in ((45,0),(46,0),(45,1),(46,1),(46,2),(45,2)))]==['RLLLLL'])
    need(loop(west,(45,1,2))==[(45,1,2),(46,1,1),(46,2,0),(45,2,3)])
    need(actual[626][:3]==(-43,-1,2))
    new,last=literal(returned)
    need(len(new)==1228 and [z[:3]for z in new]==loop(returned,H))
    rows=[]
    for mask,want in enumerate(wanted):
        f=change(first,mask,9)
        path,end=literal(f)
        need([r[:3]for r in path]==[r[:3]for r in a] and end==change(b,mask,0))
        d=change(west,mask,0)
        frozen=loop(d,H);guess=offsets(frozen)
        tr,close=literal(d)
        real=[r[:3]for r in tr]
        eq=real==frozen
        diff=next((i for i,(u,v)in enumerate(zip(real,frozen))if u!=v),'' if eq else min(len(real),len(frozen)))
        delta=next((i for i,(u,v)in enumerate(zip(real,actual))if u!=v[:3]),'')
        need(guess==want,(mask,guess,want))
        need(delta==('' if not mask else 210 if mask&1 else 217))
        seen=offsets(tr)
        need((len(tr),diff)==[(1252,''),(480,214),(1292,221),(1244,'')][mask])
        if diff:
            k=diff-1
            need(tr[k][3]==1 and tr[k-4][3]==0 and tr[k-4][:2]==tr[k][:2])
            need(real[k]==frozen[k] and step(real[k],0)==frozen[k+1] and step(real[k],1)==real[k+1])
        rows.append(dict(suppressed=('none','45','46','both')[mask],upper=guess[0],W=guess[1],lower=guess[2],
            south=guess[3],frozen=len(frozen),written=len(tr),same=int(eq),mismatch=diff,
            literal_offsets=' '.join(map(str,seen)),different_position=delta))
        if verbose:print(rows[-1])
    return rows
if __name__=='__main__':arms(*load(),verbose=True)
