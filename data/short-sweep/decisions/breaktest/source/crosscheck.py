"""Independent arithmetic on archived rows. Check every paired interval,
alternative and exposure count. Recompute the profile and state clocks.
"""
import csv,gzip,hashlib,sys,json
from pathlib import Path
from collections import Counter
assert __debug__
prior=Path(sys.argv[1]);out=Path(sys.argv[2])
def read(root,name):
 with gzip.open(root/(name+'.csv.gz'),'rt') as f:
  for r in csv.DictReader(f):
   yield {k:int(v) for k,v in r.items()}
def fetch(x):return p[x]-p[x-1] if x>0 else p[0]
p=[];r=[];w=[];ages=[];new=[];weight=[];A=1
previous=read(prior,'packed')
for i,q in enumerate(read(out,'walk')):
 if i<116105:
  s=next(previous)
  assert all(value==q[key] for key,value in s.items())
 assert i==q['x']
 p.append(q['t'])
 m=[q['c'+str(j)] for j in range(19)];m[0]+=q['virgin']
 ages.append(m)
 assert sum(m)==fetch(i)
 turns=sum(n for n,h in zip(m,'LLRLRRLLLRLLLLLLLLL',strict=True)if h=='R')
 r.append(turns);assert turns==q['rights']
 w.append(q['reach']);new.append(q['area']-A);A=q['area']
 assert q['virgin']==new[-1]
 weight.append(3*sum(m)-8*turns)
assert next(previous,None) is None
S=json.loads((out/'results.json').read_text())
n=len(p)
assert n==S['general']['endpoint']['x'] and A==S['general']['endpoint']['area']
pred=read(out,'predictions');records=read(out,'scores')
hits=Counter();first=None;tot=0;exp=0
for i in range(116105,n):
 a=next(pred);b=next(records)
 assert a['x']==b['x']==i
 h=i-49152;low=fetch(h)+786432;high=low+196608
 assert a['d16']==low and a['d20']==high
 inherited=fetch(h)+2*(fetch(h)-fetch(h-24576))
 assert a['inherited']==inherited
 assert a['R']==r[h]+294912 and a['reach']==w[h] and a['gain']==2*i-28+7*(i%2)
 assert a['median']==(high if weight[h]>sorted(weight[h-4:h+5])[4]+294912 else low)
 assert a['linear'] in (low,high)
 d=fetch(i)
 assert d==b['d'] and b['reach']==w[i] and b['R']==r[i]
 for k in ('d16','d20','inherited','linear','median','reach','R','gain'):
  v={'R':r[i],'reach':w[i],'gain':new[i]}.get(k,d)
  assert b[k+'_residual']==v-a[k]
  hits[k]+=int(v==a[k])
 hits['pair']+=int(d==low or d==high)
 hits['eligible']+=int(inherited in (low,high))
 if first is None and d not in (low,high):first=i
 tot+=d
 if first is None:exp+=int(inherited in (low,high))
assert next(records,None) is None
assert first==S['break_test']['first']
assert dict(hits)==S['segments']['new']['hits']
assert tot==S['segments']['new']['total_time']
assert exp==S['segments']['before_break']['hits'].get('eligible',0)
assert S['segments']['before_break']['hits'].get('inherited',0)<=exp
print('Integer scores and row join match. Inherited predictions inside the pair before the break',exp)
print('New elapsed moves',tot,'hits',dict(hits))

# Compute stock and clock changes by direct accumulation from b. No
# initial stock is needed. Delta indices refer to physical old colours.
forms={k:[int(a)for a in x]+[0]*(19-len(x)) for k,x in
 {'A':'2222212111','B':'2222121211','C':'222211111201','H':'222211113221'}.items()}
for label,sig in forms.items():
 assert sum(sig)==(20 if label=='H' else 16)
 assert sum(sig[j]for j in (2,4,5,9))==6
 assert sum(sig)-sig[8]-sig[10]==15
 assert sum(sig)-2*(sig[8]-sig[9]+sig[11]-sig[12])==16
scales=json.loads((out/'inventory.json').read_text());stats=[]
for k,inv in enumerate(scales,5):
 D=3*2**(k-1);base=90+2*D
 assert inv['k']==k and base==inv['b'] and inv['D']==D
 f=inv['F'] or len(p)-base
 stock=[0]*19;clock=0;plain=0;high=0
 first9=first15=first16=square=None
 transfers=[];u=v=0
 for t in range(min(f+1,len(p)-base)):
  i=base+t;j=i-D
  old=[a-b for a,b in zip(ages[i],ages[j])]
  for h in range(1,19):stock[h]+=old[h-1]-old[h]
  dt=fetch(i)-fetch(j)
  assert sum(old)==dt
  clock+=dt
  if t>=2:
   if not square and (stock[7] not in (0,D) or stock[9]not in(0,D)or
         (t>2 and abs(stock[7]-u)+abs(stock[9]-v)!=D)):
    square=t
   u,v=stock[7],stock[9]
  if t>=9 and first16 is None and clock!=20*D+16+16*D*t+2*(stock[9]+stock[12]):
   first16=t
  if t>=10 and first15 is None and dt-old[8]-old[10]!=15*D:first15=t
  if t>=3 and first9 is None and (dt==20*D)!=(old[8]-old[9]==D):first9=t
  if t>=10 and t<f:
   options=[]
   for label,signature in forms.items():
    res=[a-b*D for a,b in zip(old,signature)]
    if res[4]==-res[5] and not any(res[:4]+res[6:]):options.append((label,res[4]))
   if len(options)==1:
    label,e=options[0]
    if e:transfers.append((t,label,e))
    else:plain+=1
    high+=int(label=='H')
  if t>0 and t<f:assert dt in [16*D,20*D]
 if inv['F']:assert dt not in [16*D,20*D]
 assert first16==inv['identity_fail']
 stats.append(dict(k=k,F=inv['F'],first_core_square_failure=square,
  first_adjusted_failure=first16,first_omit_failure=first15,first9=first9,
  after9_exact=plain,after9_high=high,transfers=transfers,
  other=max(0,f-10)-plain-len(transfers)))
 print('k',k,'first paired miss',inv['F'],'core square',square,'adjusted',first16,
       'omit 8,10',first15,'transfers',transfers[:5],'other',stats[-1]['other'])
(out/'weights.json').write_text(json.dumps(stats,indent=2)+'\n')
