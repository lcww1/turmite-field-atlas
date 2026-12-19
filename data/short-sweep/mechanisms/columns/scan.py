from segments import *
from collections import Counter
import re
rhs=(2,4,5,9)
translation=bytes(1 if c in rhs else 0 for c in range(256))
def pose(s,start=(-6,-92,2),record=False):
    x,y,h=start
    for c in s:
        h=(h+(1 if c in rhs else -1))%4
        x+=(0,1,0,-1)[h];y+=(1,0,-1,0)[h]
    return x,y,h
def runs(s,n=128):
    # Maximal runs up to a final incomplete period.
    return [(z.start(),z.end(),z.group(1).hex()) for z in re.finditer(b'(.{4})\\1{'+str(n-1).encode()+b',}',s,re.S)]
def upper(x):return split(rows[x],(raw/(str(x)+'.bin')).read_bytes())[1]
if __name__=='__main__':
    raw=Path(sys.argv[1])
    rows=get('selected.json')
    for x in map(int,sys.argv[2:]):
        U=upper(x)
        print(x,len(U),sorted(runs(U),key=lambda p:p[0]-p[1])[:5])
