"""Score the next-scale test. Truncation gives censored rows, never hits."""
from collections import Counter
from pathlib import Path
import csv,sys,io,json,gzip,itertools
assert __debug__
work=Path(sys.argv[1]);root=Path(sys.argv[2])
def read(path):
 with (gzip.open(path,'rt') if path.name.endswith('.gz') else open(path)) as f:
  for record in csv.DictReader(f):
   if None not in record.values():yield record
def numeric(records):
 for row in records:yield {k:int(v) for k,v in row.items()}
raw=work/'packed.csv'
rings=iter(numeric(read(root/'ring.csv.gz')))
Q=list(numeric(read(root/'next.csv.gz')))
S=next(read(root/'forecast15.csv.gz'))
names=[r['expected_profile'] for r in read(root/'forecast15.csv.gz')]
assert len(Q)==len(names)==17710
P={k:tuple(map(int,t)) for k,t in zip('ABCH',['20222212111000000000','20222121211000000000','20222111112010000000','20222111132210000000'])}
C=['virgin']+['c'+str(i)for i in range(19)]
ref=[]
count=Counter();errors={}; duration=Counter();reach=Counter();reg=Counter()
max_lag=0; max_lower=0; T=0;A=1
strict=0;mnz=10**9;counted=0
rec={};minima=[10**8,10**8]
minratio=(1.e9,None);maxratio=(0,None);slack=(1.e9,None)
def test(x,k,ok):
 count[k]+=int(ok)
 if not ok:errors.setdefault(k,x)
f=io.StringIO()
print('x,observed_d,predicted_d,residual,observed_R,residual_R,observed_reach,residual_reach,profile,predicted_profile',file=f)
extra=[]
for i,r in enumerate(numeric(read(raw))):
 assert i==r['x']
 d=r['t']-T;g=r['area']-A;T=r['t'];A=r['area']
 m=tuple(r[c]for c in C)
 assert sum(m)==d and sum(m[u]for u in (3,5,6,10))==r['rights'] and m[0]==g
 if i<68000:
  for key,value in next(rings).items():assert r[key]==value,(i,key,r[key],value)
 if 49243<=i<66953:ref.append(m)
 if i>=140:
  for name,ok in [('geometry',r['h']==1 and r['y']==40-i),('area',g==2*i-28+7*(i%2)),('envelope',8*g<=d<=14*g),('both_gates',r['gate_start']==1==r['gate_end'] and r['last_part']==181),('vertices',r['min_u_minus_v']>=55 and r['min_u_plus_v']>=0),('fresh',r['middle_new']==0),('labels',r['fixed_failures']==0)]:
   test(i,name,ok)
  minima[0]=min(minima[0],r['min_u_minus_v']);minima[1]=min(minima[1],r['min_u_plus_v'])
  minratio=min(minratio,(d/g,i));maxratio=max(maxratio,(d/g,i));slack=min(slack,(d-8*g,i))
  reg['complete']+=1
  xtra=d-r['first4_offset']-6*i-117-20*(i%2)
  if xtra:extra.append((i,xtra))
  if 98392<=i<=98396:
   rec[i]=dict(d=d,rights=r['rights'],first4=r['first4_offset'],extra=xtra,slack=d-8*g)
 if i>=98395:
  q=Q[i-98395];name=names[i-98395];delta=49152
  assert i==q['x']
  measured=m
  dif=tuple(a-b for a,b in zip(m,ref[i-98395]))
  normalized=tuple(round(v/delta)for v in dif)
  actual=next((c for c in P if P[c]==normalized),'?')
  rawmatch=all(a==b*delta for a,b in zip(dif,P[name]))
  if i in (98395,98396):actual='BC'[i-98395]
  for key,ok in [('point',d==q['expected_d']),('low',d==q['smaller']),('high',d==q['larger']),('two_values',d in (q['smaller'],q['larger'])),('R',r['rights']==q['expected_rights']),('reach',r['reach']==q['expected_reach']),('normalized_profile',actual==name),('plain_profile',rawmatch)]:
   test(i,key,ok)
  duration[d-q['expected_d']]+=1
  reach[r['reach']-q['expected_reach']]+=1
  print(i,d,q['expected_d'],d-q['expected_d'],r['rights'],r['rights']-q['expected_rights'],r['reach'],r['reach']-q['expected_reach'],actual,name,sep=',',file=f)
  counted+=1
 max_lag=max(max_lag,r['reach']);max_lower=max(max_lower,r['lower_reach'])
assert i>=67999
result=dict(endpoint=dict(column=i+1,t=T,area=A,heading=r['h'],y=r['y']),max_reach=max_lag,max_lower_reach=max_lower,interior_minimum=minima,minratio=minratio,maxratio=maxratio,slack=slack,tests=reg['complete'],forecast15=counted,censored=17710-counted,hits=count,first_miss=errors,reset=rec,extra=extra,d_errors=duration.most_common(10),reach_errors=reach.most_common(10))
if i>=98396:
 x=98394;k=15
 reset15=[]
 for index,u,v in [(-2,16*k-338,4*k-187),(-1,-190,-153),(0,16*k-370,-191)]:
  m=rec[x+index]
  reset15.append(m['d']==20*(x+index)+u and m['rights']==8*(x+index)+v)
 reset15.extend([rec[x]['first4']==10*x-87,rec[x]['extra']==393416,rec[x+2]['slack']==290])
 result['reset15']=reset15
print(json.dumps(result))
(root/'test15.json').write_text(json.dumps(result,indent=2)+'\n')
(root/'scores15.csv.gz').write_bytes(gzip.compress(f.getvalue().encode(),mtime=0))
(root/'packed.csv.gz').write_bytes(gzip.compress(raw.read_bytes(),compresslevel=6,mtime=0))
