"""Score the locked forecasts without simulating unobserved rows.
Usage: python3 -B source/score.py PRIOR OUTPUT
"""
import gzip,csv,json,sys,io
from collections import Counter
from pathlib import Path
assert __debug__
prior=Path(sys.argv[1]);out=Path(sys.argv[2])
def rows(root,name):
 with gzip.open(root/(name+'.csv.gz'),'rt') as f:
  for r in csv.DictReader(f):
   yield {k:int(v) for k,v in r.items()}
def save(name,obj):
 (out/name).write_text(json.dumps(obj,indent=2)+'\n')
old=rows(prior,'packed');A=1;T=0
D=49152;b=98394
margins={};fails={};events=[];exceptional=[];slacks=[];x18=[];x0=[]
maxreach=(0,);maxlag=(0,);lowest=(10**9,10**9);smallest=(10**9,)
ratio_low=(1e9,);ratio_high=(0,)
def check(x,name,val):
 if not val:
  if name not in fails:fails[name]={'x':x,'total':0}
  fails[name]['total']+=1
fields=['geometry','area','upper','lower','entry_gate','exit_gate','old_middle','labels','reach_of_pocket','two_trips','poses','lower1','lower2','upper2']
measurements=[]
for x,r in enumerate(rows(out,'walk')):
 assert r['x']==x
 if x<116105:
  for k,val in next(old).items():
   assert r[k]==val,(k,x,val,r[k])
 d=r['t']-T;g=r['area']-A
 T=r['t'];A=r['area']
 row=[r['virgin']]+[r['c'+str(c)]for c in range(19)]
 assert d==sum(row) and g==row[0]
 assert r['rights']==sum(row[i]for i in (3,5,6,10))
 measurements.append((d,r['rights'],r['reach'],g,*row))
 maxreach=max(maxreach,(r['reach'],x));maxlag=max(maxlag,(r['lower_reach'],x))
 if x<140:continue
 p=x%2;n=x+1-140
 if row[19]:x18.append((x,row[19]))
 if row[1]:x0.append((x,row[1]))
 lowest=tuple(min(v,k) for v,k in zip(lowest,(r['min_u_minus_v'],r['min_u_plus_v'])))
 ratio_low=min(ratio_low,(d/g,x));ratio_high=max(ratio_high,(d/g,x))
 smallest=min(smallest,(d-8*g,x))
 if d-8*g<=290:slacks.append((x,d-8*g))
 i=r['first4_offset'];j=r['upper_return'];k=r['second_crossing']
 a=j-i;z=k-j;h=d-k
 if z!=18-12*p:events.append((x,z,z-(18-12*p)))
 u=0
 for s in range(5,16):
  if x==90+3*2**s:u=12*2**s+16*s-40
 vals=(r['h']==1 and r['y']==40-x,g==2*x-28+7*p and A==33838+251*n+n*n+7*(n//2),
       d<=14*g,d>=8*g,r['gate_start']==1,r['gate_end']==1 and r['last_part']==181,
       r['middle_new']==0,r['fixed_failures']==0,
       r['min_u_minus_v']>=55 and r['min_u_plus_v']>=0,
       0<i<j<k<d and r['other_trips']==0,r['wrong_poses']==0,
       a==4*x-370,h==2*x+469+32*p,z==18-12*p+u)
 for name,v in zip(fields,vals,strict=True):
  check(x,name,v)
  if not v:exceptional.append((x,name))
assert x>=116104 and next(old,None) is None
end=x+1
print('Overlapping',116105,'intervals agree in every common field.')
print('End',end,T,A,r['y'],r['h'],'max lag,lower lag',maxreach,maxlag,'errors',fails)
base=dict(endpoint=dict(x=end,clock=T,area=A,y=r['y'],heading=r['h']),
 tests=end-140,new=end-116105,fields=fields,errors=fails,sample_failures=exceptional[:20],
 maxreach=maxreach,maxlag=maxlag,min_diagonals=lowest,ratio_low=ratio_low,ratio_high=ratio_high,
 least_slack=smallest,slacks_at_most_290=slacks,second_upper=events,colour18=x18,old0=x0)
def stats(data):
 n=len(data)
 successes=Counter();first={};conf=Counter();total=0;tot=Counter()
 for x,p,a in data:
  d,R,w,g=a[:4]
  lo=p['d16'];hi=p['d20']
  choice='short' if d==lo else 'long' if d==hi else 'neither'
  trial={m:d==p[m] for m in ('d16','d20','median','linear','inherited')}
  trial.update(pair=d in (lo,hi),R=R==p['R'],reach=w==p['reach'],gain=g==p['gain'],
               eligible=p['inherited'] in (lo,hi))
  for name,res in trial.items():
   successes[name]+=int(res)
   if not res:first.setdefault(name,x)
  for name in ('inherited','median','linear','d16','d20'):
   key=name+' '+('short' if p[name]==lo else 'long'if p[name]==hi else 'other')+' -> '+choice
   conf[key]+=1
   tot[name]+=p[name]
  total+=d
 return dict(n=n,hits=dict(successes),first_miss=first,total_time=total,predicted_time=dict(tot),
             confusion=dict(sorted(conf.items())))
data=[]
stream=io.StringIO();writer=csv.writer(stream,lineterminator='\n')
writer.writerow(['x','j','d','d16_residual','d20_residual','inherited_residual','median_residual','linear_residual','R','R_residual','reach','reach_residual','gain_residual'])
for ix,p in enumerate(rows(out,'predictions'),116105):
 assert ix==p['x'] and ix-D==p['ref'] and p['j']==ix-b
 if ix>=end:continue
 v=measurements[ix]
 data.append((ix,p,v))
 writer.writerow([ix,ix-b,v[0],*[v[0]-p[m]for m in ('d16','d20','inherited','median','linear')],
                  v[1],v[1]-p['R'],v[2],v[2]-p['reach'],v[3]-p['gain']])
assert ix==137999 and len(data)==end-116105
(out/'scores.csv.gz').write_bytes(gzip.compress(stream.getvalue().encode('ascii'),mtime=0))
whole=stats(data)
first=whole['first_miss'].get('pair')
u=first if first is not None else end
def panel(l,h):return stats([p for p in data if l<=p[0]<h])
segments=dict(new=whole,prewindow=panel(116105,134767),window=panel(134767,137716),
              beyond=panel(137716,138000),before_break=panel(116105,u),from_break=panel(u,end))
for name,group in segments.items():
 print(name,group['n'],group['hits'])
answer={'registered':[134767,137715],'narrow':[b+37216-500,b+37216+500],
        'first':first,'censored':138000-end}
if first is not None:
 j=first-b
 answer.update(j=j,primary=37*98304<=100*j<=40*98304,
       extra=abs(j-37216)<=500,first_R=whole['first_miss'].get('R'),
       first_reach=whole['first_miss'].get('reach'))
 for m in ['R','reach']:
  r=answer['first_'+m];answer['timing_'+m]=None if r is None else r==first if m=='R'else r in (first,first+1)
 cuts=segments['before_break']['hits']
 answer['classifier']=cuts['linear']>max(cuts['median'],cuts['d16'])
print('Break',answer)
save('results.json',dict(general=base,segments=segments,break_test=answer))

