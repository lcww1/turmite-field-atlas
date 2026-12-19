"""Place the duration defect between consecutive physical visits to the box."""
from pathlib import Path
from collections import Counter
import gzip,csv,sys
root=Path(sys.argv[1])
pairs=[(86455,135607),(86456,135608),(86457,135609)]
def split(x):
    raw=gzip.open(root/'streams'/f'{x}.bin.gz','rb').read()
    start=8*x+(97,221,101,205,85,165)[(x-140)%6]
    u,v,h=-6,x-92,2
    last=False
    parts=[('lead',raw[:start])]
    k=start
    for t in range(start,len(raw)):
        c=raw[t]
        inside=-7<=u<=-4 and -3<=v<=-2
        if inside!=last:
            parts.append(('cell' if last else 'away',raw[k:t]))
            k=t
            last=inside
        h=(h+(1 if c in (2,4,5,9) else -1))%4
        u+=(0,1,0,-1)[h];v+=(1,0,-1,0)[h]
    assert not last and (u,v,h)==(1,40-x,1)
    parts.append(('away',raw[k:]))
    assert b''.join(b for _,b in parts)==raw
    return parts
def rights(raw):return sum(raw.count(c)for c in (2,4,5,9))
print('reference,target,part,type,len_ref,len_target,delta,rights_delta,identical')
for a,b in pairs:
    for i,((name,s),(kind,t)) in enumerate(zip(split(a),split(b),strict=True)):
        assert name==kind and (name!='cell' or s==t)
        print(a,b,i,name,len(s),len(t),len(t)-len(s),rights(t)-rights(s),int(s==t),sep=',')
