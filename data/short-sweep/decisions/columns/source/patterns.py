"""Derive the two fixed read templates from the instrumented 512-column traces."""
from pathlib import Path
from collections import Counter
import csv,json,sys
W='LLRLRRLLLRLLLLLLLLL'
D=((0,1),(1,0),(0,-1),(-1,0))
def path(i,b):
 x,y,h=i,41-i,1
 out=[]
 for c in b:
  out.append((x-i,y,h,c))
  h=(h+1 if W[c%19]=='R' else h-1)%4
  u,v=D[h];x+=u;y+=v
 assert (x,y,h)==(i+1,40-i,1)
 return out
def create(f):
 traces={}
 with open(f+'.bin','rb') as tape:
  for row in csv.DictReader(open(f+'-stats.csv')):
   i=int(row['x'])
   if i>512:break
   if int(row['captured']):
    b=tape.read(int(row['steps']))
    if i>=140:traces[i]=b
 assert set(traces)==set(range(140,513))
 params=[]
 for i in [140,141]:
  b=traces[i]
  cut=8*i-538+20*(i%2)
  lead=8*i-40+70*(i%2)
  tail=157+9*(i%2)
  c=traces[i+2]
  params.append(dict(begin=b[:cut].hex(),climb=c[cut:cut+16].hex(),top=b[cut:lead].hex(),bottom=b[-tail:].hex()))
 for i,b in traces.items():
  p=i%2;P=params[p];q=(i-140)//2
  lead=bytes.fromhex(P['begin']+P['climb']*q+P['top'])
  tail=bytes.fromhex(P['bottom'])
  assert b.startswith(lead) and b.endswith(tail)
  mid=path(i,b)[len(lead):-len(tail)]
  mask=set()
  # Protect every fixed departure still to come at column i or later.
  # All moving climbs are in the last three columns. All other pieces
  # stay within 43 columns of their front. A middle restricted to x<=i-4
  # can therefore affect only the finite contact set below.
  for k in range(40):
   j=i+k;M=params[j%2];x0=140+j%2
   tr=path(x0,traces[x0])
   pts=[(u+k,y+x0-k) for u,y,h,c in tr[-len(bytes.fromhex(M['bottom'])):] if u+k<=-4]
   mask.update(pts)
   if k:
    top=tr[len(bytes.fromhex(M['begin'])):len(bytes.fromhex(M['begin']+M['top']))]
    mask.update((u+k,y-x0+k) for u,y,h,c in top if u+k<=-4)
  assert all(-43<=u<=-4 and -92<=v<=10 for u,v in mask)
  assert max(u for u,y,h,c in mid)<=-4
  hits=Counter((u,y-i if y>0 else y+i) for u,y,h,c in mid
               if (u,y-i if y>0 else y+i) in mask)
  assert tuple((u,y-i,h) for u,y,h,c in mid if c==0)==((-18,-87,1),(-18,-86,0),(-19,-86,3))
  prior=P.setdefault('contact',[[u,v,hits[u,v]] for u,v in sorted(mask)])
  assert prior==[[u,v,hits[u,v]] for u,v in sorted(mask)]
  if i<142:print(i,'mask',len(mask),'positive',len(hits),'cost',sum(hits.values()),
          'top and bottom',min(y for x,y in mask),max(y for x,y in mask))
 return params
if __name__=='__main__':
 p=create(sys.argv[1])
 with open(sys.argv[2],'w')as f:print(json.dumps(p,separators=(',',':')),file=f)

