"""First arrivals on the large grid. Reject impossible matches using a necessary prefix."""
import csv
from pathlib import Path
WORD='LRRRLRRRRRRRRRR'
LIMIT=1024
def read_sides(path):
 rows={}
 with Path(path).open() as f:
  for a in csv.reader(f):
   s,t,x,y,h,l,r,b,u,area=tuple(map(int,a[:10]))
   assert s==len(rows)+2==max(r-l+1,u-b+1)
   assert x in (l,r) or y in (b,u)
   assert ((x+y-t)&1)==((h-t)&1)==0
   if s>2:
    assert rows[s-1][1]<t and rows[s-1][9]<area
   if s%2==1 and s>LIMIT:
    assert len(a[10])>=8 and a[10][:8] not in ('00210002','00210011'),(s,a)
   rows[s]=(s,t,x,y,h,l,r,b,u,area,a[10])
 return rows
def early(folder,w):
 from crossing import Event,FIT
 assert w==WORD
 aux=read_sides(folder/(w+'.sides'))
 rows={}
 for a in csv.reader((folder/(w+'.events')).open()):
  v=Event(*map(int,a[:10]))
  assert v.s==len(rows)+2 and tuple(map(int,a[:10]))==aux[v.s][:10]
  if v.s>=21 and v.s%2:
   v.trace=a[10]
   v.pre2=tuple(map(int,a[11:13]))
   assert v.trace.startswith(aux[v.s][-1]) and len(v.trace)==8*v.s+64
  rows[v.s]=v
 assert max(rows)==LIMIT
 ledger={int(a[0]):tuple(map(int,a[1:])) for a in csv.reader((folder/(w+'.ledger')).open())}
 state={}
 for row in (folder/(w+'.samples')).read_text().splitlines():
  t,area,width,height,x,y,h,l,r,b,u,*_=map(int,row.split())
  assert t<=FIT and width==r-l+1 and height==u-b+1
  state[t]=(area,width,height,x,y,h)
 assert max(state)==FIT and max(state[FIT][1:3])==max(aux) and max(aux)%2==0
 return rows,ledger,state

