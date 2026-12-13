import os,sys,hashlib,statistics as st,math,csv
from decimal import Decimal
from pathlib import Path
A=Path(sys.argv[1])
P=Path('depth')
def rows(p):
 with p.open() as f:return list(csv.DictReader(f))
def calc(hist):
 x,y=zip(*[(math.log(r[0]),math.log(r[1])) for r in hist[-9:]])
 return st.linear_regression(x,y).slope
def ident(w):return min(a[i:]+a[:i]for a in (w,w.translate(str.maketrans('LR','RL')))for i in range(len(w)))
t0=10**12
ts=sorted({round(Decimal(t0)*Decimal(2)**(Decimal(k)/8))for k in range(1,9)}|{round(Decimal(10)**(12+Decimal(i)/8)) for i in [1,2]})
assert len(ts)==10 and ts[-1]==2*t0
base=rows(A/'fits.csv');ends={r['rule']:r for r in rows(A/'endpoints.csv')}
assert len(base)==len({r['rule'] for r in base})==92 and len({r['orbit']for r in base})==22
pred=[]
for r in base:
 w=r['rule'];g=r['orbit'];end=ends[w]
 assert ident(w)==g and end['status']=='complete' and r['shape_aware']=='compact'
 h=(A/'records'/(w+'.samples')).read_text().splitlines()
 hist=[list(map(int,s.split())) for s in h]
 assert len(hist)==73 and hist[-1][0]==t0 and hist[-1][1]==int(end['visited'])
 assert abs(calc(hist)-float(r['beta']))<1e-12
 mu=st.fmean(float(q['beta']) for q in base if q['orbit']!=g)
 pop=hist[-1][1]
 pred.append(dict(rule=w,orbit=g,A12=pop,own=float(r['beta']),pooled=mu,pred_fixed=pop*2**(2/3),pred_own=pop*2**float(r['beta']),pred_pooled=pop*2**mu,sha256=end['checkpoint_sha256']))
 with (P/'anchors'/w).open('w') as f:
  for line in h:print(line,file=f)
  for t in ts:print(t,*([0]*10),file=f)
with (P/'predictions.csv').open('w') as f:
 writer=csv.DictWriter(f,fieldnames=pred[0],lineterminator='\n');writer.writeheader();writer.writerows(pred)
print(ts)
