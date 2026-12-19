"""Read the four complete tapes without removing any inserted segments.
Check the concrete hypotheses and directions of Gate.Conflict.observed.
"""
import sys,csv,gzip
from pathlib import Path
if not __debug__:raise RuntimeError('Enable assertions')
base=Path(sys.argv[1])
times={int(r['x']):int(r['t']) for r in csv.DictReader(gzip.open(base/'times.csv.gz','rt'))}
W='LLRLRRLLLRLLLLLLLLL'
directions='NESW'
events=[
 [(86455,554329,76655846255,66804,11939,'W',4,'N'),
  (86455,588629,76655880555,66804,11939,'E',5,'S'),
  (86456,593339,76657817799,66804,11939,'W',6,'S')],
 [(135607,554329,182552398547,115956,61091,'W',4,'N'),
  (135607,686933,182552531151,115956,11939,'E',4,'S'),
  (135608,593339,182555156523,115956,61091,'W',5,'N')]]
print('source,upper_offset,time,u,v,incoming,old,outgoing')
for group in events:
    x0=group[0][0]
    u,v,h=x0,41-x0,1
    event_times={r[2] for r in group}
    first,last=group[0][2],group[-1][2]
    z=group[0][3:5]
    visits=[]
    seen=[]
    for x in (x0,x0+1):
        raw=gzip.open(base/'streams'/f'{x}.bin.gz','rb').read()
        assert len(raw)==times[x]-times[x-1]
        lead=8*x+(97,221,101,205,85,165)[(x-140)%6]
        for i,old in enumerate(raw):
            t=times[x-1]+i
            if i==lead:assert (u,v,h)==(x-6,x-92,2)
            if first<=t<=last and (u,v)==z:visits.append(t)
            d=(h+(1 if W[old%19]=='R' else -1))%4
            if t in event_times:
                record=(x,i-lead,t,u,v,directions[h],old%19,directions[d])
                seen.append(record)
                print(*record,sep=',')
            h=d
            u+=(0,1,0,-1)[h]
            v+=(1,0,-1,0)[h]
        assert (u,v,h)==(x+1,40-x,1)
    assert seen==group
    assert visits==[r[2] for r in group if r[3:5]==z]
