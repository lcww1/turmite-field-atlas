"""Test all 8,000 forecast rows, including null results and the first break."""
import csv,sys,gzip,hashlib,json
from pathlib import Path
from collections import Counter
assert __debug__
root=Path(sys.argv[1]);dest=Path(sys.argv[2])
def read(f):
 for r in csv.DictReader(f):
  yield {k:int(v) for k,v in r.items()}
with (root/'scale.csv').open() as f:R=list(read(f))
assert len(R)==68000 and all(r['x']==i for i,r in enumerate(R))
with gzip.open(dest/'edge19.csv.gz','rt') as a,gzip.open(dest/'edge19-stats.csv.gz','rt') as b:
 for i,(e,s) in enumerate(zip(read(a),read(b),strict=True)):
  r=R[i]
  assert (r['t'],r['area'],r['y'],r['h'])==(e['clock'],e['visited'],e['start_y'],e['heading'])
  assert (r['duration'],r['rights'],r['gain'],r['reach'])==(s['steps'],s['rights'],s['gain'],i-s['xmin'])
 assert i==59999
(dest/'scale.csv.gz').write_bytes(gzip.compress((root/'scale.csv').read_bytes(),compresslevel=6,mtime=0))
print('All 60,000 earlier intervals match, including rights, reach, clocks and area.')
with open(dest/'forecast.csv') as f:Q=list(read(f))
assert len(Q)==8000 and [r['x'] for r in Q]==list(range(60000,68000))
J={}
for start,end in ((60000,66000),(66000,68000)):
 print(start,end)
 pred=Q[start-60000:end-60000]
 counts=Counter()
 conf=Counter()
 first={}
 for row in pred:
  x=row['x'];t=R[x]
  actual=t['duration'];low=row['lo'];high=row['hi']
  conf[('H' if row['point']==high else 'L')+('H' if actual==high else 'L' if actual==low else 'X')]+=1
  tests=dict(point=actual==row['point'],low=actual==low,high=actual==high,
      pair=actual in (low,high),rights=t['rights']==row['rights'],reach=t['reach']==row['reach'],
      location=t['y']==40-x and t['h']==1,
      gain=t['gain']==2*x-28+7*(x%2),
      envelope=8*t['gain']<=actual<=14*t['gain'],
      gate=t['gate_start']==1 and t['gate_end']==1 and t['last_part']==181,
      old_only=t['new_middle']==0)
  for name,result in tests.items():
   counts[name]+=int(result)
   if not result:first.setdefault(name,x)
 print('hits',dict(counts));print('first missed',first);print('predicted, observed',dict(conf))
 J[start]=dict(tests=len(pred),hits=dict(counts),first_failed=first,confusion=dict(conf))
print('Last record',R[-1])
J['last']=R[-1]
with open(dest/'scales.csv','w') as out:
 print('k,base,delta,first_clock_break_j,first_rights_break_j,first_reach_break_j,low_before_break,high_before_break',file=out)
 for k in range(5,15):
  shift=3*2**(k-1)
  base=90+2*shift
  first=None;rights=None;reach=None;lo=hi=0
  for j in range(1,min(shift+1,len(R)-base)):
   new=R[base+j];old=R[base+j-shift]
   delta=new['duration']-old['duration']
   if not first:
    if delta==16*shift:lo+=1
    elif delta==20*shift:hi+=1
    else:first=j
   if not rights and new['rights']-old['rights']!=6*shift:rights=j
   if not reach and new['reach']!=old['reach']:reach=j
  print(k,base,shift,first,rights,reach,lo,hi,sep=',',file=out)
  print('scale',k,'j',first,'rights',rights,'reach',reach,'low',lo,'high',hi)
  if k==14:
   J['first_break']={'j':first,'x':first+base,'prediction_passed':35*49152<=100*first<=37*49152}
   print('break',J['first_break'])
slack=[r['duration']-8*r['gain'] for r in R[140:]]
m=min(slack);ties=[i+140 for i,s in enumerate(slack) if s==m]
print('min slack',m,ties);J['minimum']={'value':m,'ties':ties}
print('T(66,000)',R[65999]['t'],'A(66,000)',R[65999]['area'])
print('Y=-4 first crossings, extension',Counter(r['first4_x'] for r in R[60000:]))
print('Extra delay beyond d−first4=6x+117 or 6x+137')
events=[]
for r in R[140:]:
 x=r['x'];extra=r['duration']-r['first4_offset']-6*x-(117 if x%2==0 else 137)
 if extra:events.append((x,extra))
print(len(events),events[:20]);J['lower_extras']=events
(dest/'scale-results.json').write_text(json.dumps(J,indent=2)+'\n')

