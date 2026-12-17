"""Second scorer. Use exact integers and explicit column joins.
Reconstruct all claims from locked tables and physical rows, without
importing the original scorer, template predictor or clock model.
"""
import csv,gzip,json,sys
from pathlib import Path
from collections import Counter
assert __debug__
root=Path(sys.argv[1])
def rows(name):
 with gzip.open(root/(name+'.csv.gz'),'rt') as f:
  yield from csv.DictReader(f)
def one(r):
 return {k:int(v) for k,v in r.items()}
def index(name):
 out={}
 for r in rows(name):
  k=int(r['x'])
  assert k not in out
  out[k]=r
 return out
def vector(r):
 return [int(r[key]) for key in ('virgin',*('c'+str(i) for i in range(19)))]
def diff(a,b,k=1):
 return [p-k*q for p,q in zip(a,b,strict=True)]
cols=[a for a in rows('packed')]
assert len(cols)==116105
gains=[];durs=[];turns=[]
start=0;area=1
ext=[];ties=[];clks=[]
for i,c in enumerate(cols):
 r=one(c);assert r['x']==i
 v=vector(r)
 assert r['t']==start+sum(v)
 assert r['area']==area+v[0]
 gains.append(v[0]);durs.append(sum(v))
 R=sum(v[t+1] for t,c in enumerate('LLRLRRLLLRLLLLLLLLL') if c=='R')
 turns.append(R);assert R==r['rights']
 if i>=140:
  n=i+1-140
  assert r['area']==33838+251*n+n*n+7*(n//2)
  assert r['y']==40-i and r['h']==1
  assert 8*v[0]<=sum(v)<=14*v[0]
  assert r['fixed_failures']==r['middle_new']==0
  assert r['gate_start']==r['gate_end']==1 and r['last_part']==181
  assert r['min_u_plus_v']>=0 and r['min_u_minus_v']>=55
  assert r['first4_x']==i%2-6
  if sum(v)-8*v[0]==290:ties.append(i)
  if sum(v)-r['first4_offset']!=6*i+117+20*(i%2):
   ext.append((i,sum(v)-r['first4_offset']-6*i-117-20*(i%2)))
 start+=sum(v);area+=v[0]
assert ext==[(90+3*2**k,12*2**k+16*k-40) for k in range(5,16)]
assert ties==[92+3*2**k for k in range(4,16)]
print('All physical intervals by old-colour sums, gain, turns, poses, gates and whole-area polynomial agree.')
print('Minimum slack ties',ties)
print('Only delays beyond the first lower crossing',ext)
for i,s in enumerate(rows('scale')):
 assert i==int(s['x'])
 assert (durs[i],gains[i],turns[i])==tuple(int(s[k]) for k in ('duration','gain','rights'))
 for field in ('t','area','h','y','reach'):
  assert s[field]==cols[i][field]
assert i==67999
for i,r in enumerate(rows('ring')):
 assert all(cols[i][a]==b for a,b in r.items())
assert i==67999
print('Earlier direct and ring walks each agree on 68,000 intervals.')
fore=index('next');lab=index('forecast15');results=index('scores15')
assert set(fore)==set(lab)==set(results)==set(range(98395,116105))
M={k:[int(v)for v in t]+[0]*(20-len(t)) for k,t in
      [('A','20222212111'),('B','20222121211'),('C','2022211111201'),('H','2022211113221')]}
for q,r in M.items():
 assert sum(r)==(20 if q=='H' else 16)
c=Counter();miss=[]
for x in range(98395,116105):
 F=one(fore[x]);V=lab[x];T=results[x]
 assert F['j']==int(V['j'])==x-98394
 y=F['prior'];z=y-24576
 assert y==int(V['prior'])==x-49152
 assert F['entry_heading']==int(cols[x-1]['h'])
 assert F['entry_y']==int(cols[x-1]['y'])
 assert F['gain']==gains[x]
 assert F['smaller']==durs[y]+786432
 assert F['larger']==durs[y]+983040
 assert F['expected_d']==int(V['expected_d'])==durs[y]+2*(durs[y]-durs[z])==durs[x]
 assert F['expected_rights']==int(V['expected_rights'])==turns[y]+294912==turns[x]
 assert F['expected_reach']==int(V['expected_reach'])==int(cols[y]['reach'])==int(cols[x]['reach'])
 assert int(T['observed_d'])==int(T['predicted_d'])==durs[x]
 assert int(T['observed_R'])==turns[x] and int(T['observed_reach'])==F['expected_reach']
 assert int(T['residual'])==int(T['residual_R'])==int(T['residual_reach'])==0
 assert durs[x] in (F['smaller'],F['larger'])
 c['smaller' if durs[x]==F['smaller'] else 'larger']+=1
 p=V['expected_profile'];assert T['predicted_profile']==p
 c[p]+=1
 current=diff(vector(cols[x]),vector(cols[y]))
 prior=diff(vector(cols[y]),vector(cols[z]))
 residual=diff(current,M[p],49152)
 if any(residual):
  miss.append(x)
  print('Profile exception',x,'j',F['j'],'label',p,'duration',durs[x],
        'R',turns[x],'reach',F['expected_reach'])
  print('Observed changes',current)
  print('Observed minus predicted by old colour',[(t-1,m)for t,m in enumerate(residual) if m])
  # Exploratory correction from earlier exceptions at the same offset.
  old=[(u+12288)//24576 for u in prior]
  assert diff(current,old,49152)==diff(prior,old,24576)
 else:
  assert all(u==2*v for u,v in zip(current,prior))
assert miss==[98395,98396,98403]
assert c['smaller']==15879 and c['larger']==1831
for k in range(5,16):
 x=90+3*2**k
 assert durs[x]==20*x+16*k-370 and turns[x]==8*x-191
 assert int(cols[x]['first4_offset'])==10*x-87
 assert durs[x-1]==20*(x-1)-190 and turns[x-1]==8*(x-1)-153
 assert durs[x-2]==20*(x-2)+16*k-338 and turns[x-2]==8*(x-2)+4*k-187
print('All 17,710 locked rows verified',dict(c))
print('Moves in forecast range',sum(durs[98395:]),'extra beyond always choosing short',c['larger']*196608)
print('Exact uncorrected profiles',17710-len(miss),'with three retrospective corrections',17710)
print('All reset and adjacent tests for k=5..15 agree.')

# Extend the earlier finite second-difference test using the last 100
# complete crossings, staying within the x>=140 panel at every lag.
for end in (29999,59999,67999,116104):
 qmax=(end-99-140)//2
 survivors=[]
 best=(-1,0)
 for q in range(1,qmax+1):
  run=0
  for j in range(end,end-100,-1):
   if durs[j]+durs[j-2*q]!=2*durs[j-q]:break
   run+=1
  best=max(best,(run,q))
  if run==100:survivors.append(q)
 print('Affine test ending at',end,'widths 1 through',qmax,'passed',len(survivors),'longest exact run backwards and one width',best)
