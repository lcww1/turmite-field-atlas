"""Freeze the exact inherited duration branch against the next scale."""
import csv,gzip,hashlib,io
from pathlib import Path
import sys
dest=Path(sys.argv[1])
with gzip.open(dest/'scale.csv.gz','rt') as f:
 R=[{k:int(v) for k,v in row.items()} for row in csv.DictReader(f)]
assert len(R)==68000
def d(i):return R[i]['duration']
D=49152
with io.StringIO() as out:
 print('j,x,prior,expected_d,smaller,larger,expected_rights,expected_reach,gain,entry_y,entry_heading',file=out)
 for j in range(1,17711):
  x=98394+j
  ref=x-D
  old=ref-D//2
  duration=3*d(ref)-2*d(old)
  lo=d(ref)+16*D
  hi=d(ref)+20*D
  assert duration in (lo,hi)
  print(j,x,ref,duration,lo,hi,R[ref]['rights']+6*D,R[ref]['reach'],2*x-28+7*(x%2),41-x,1,sep=',',file=out)
 (dest/'next.csv.gz').write_bytes(gzip.compress(out.getvalue().encode(),mtime=0))

