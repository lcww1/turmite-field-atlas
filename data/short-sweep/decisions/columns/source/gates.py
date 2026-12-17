"""Independent six-phase template with one unmeasured section, learned at 140..145."""
from patterns import *
import io
def build(f):
 traces={}
 with open(f+'.bin','rb') as tape:
  for row in csv.DictReader(open(f+'-stats.csv')):
   i=int(row['x'])
   if i>512:break
   if int(row['captured']):
    b=tape.read(int(row['steps']))
    if i>=140:traces[i]=b
 assert set(traces)==set(range(140,513))
 P=[]
 for i in range(140,146):
  b=traces[i]; p=i%2; q=(i-140)//2
  cut=582+28*p
  lead=8*i+[97,221,101,205,85,165][i-140]
  climb=traces[142+p][cut:cut+16]
  assert b[cut:cut+16*q]==climb*q
  x=dict(begin=b[:cut].hex(),climb=climb.hex(),top=b[cut+16*q:lead].hex(),bottom=b[-181:].hex())
  P.append(x)
 for i,b in traces.items():
  t=P[(i-140)%6]
  lead=bytes.fromhex(t['begin']+t['climb']*((i-140)//2)+t['top'])
  tail=bytes.fromhex(t['bottom'])
  assert b.startswith(lead) and b.endswith(tail)
  tr=path(i,b)
  left,mid,right=tr[:len(lead)],tr[len(lead):-181],tr[-181:]
  assert mid[0][:3]==(-6,i-92,2) and right[0][:3]==(-10,16-i,2)
  assert all(u<=-4 and 17-i<=v<=i-92 and c>0 for u,v,h,c in mid)
  assert all(u>=-3 or v>=i-92 for u,v,h,c in left)
  assert all(u>=-3 or v<=16-i for u,v,h,c in right)
  assert sum(c==0 for u,v,h,c in left+right)==2*i-28+7*(i%2)
 return P
if __name__=='__main__':
 P=build(sys.argv[1])
 with open(sys.argv[2],'w')as f:print(json.dumps(P,separators=(',',':')),file=f)

