"""Observed profiles, physical inventory changes and time identities.
Compute separately from forecaster, pairing intervals by offset directly.
"""
from collections import Counter
from pathlib import Path
import csv,gzip,io,json,sys
assert __debug__
root=Path(sys.argv[1])
names='ABCH'
M={n:tuple(int(c) for c in v) for n,v in zip(names,(
'20222212111000000000','20222121211000000000','20222111112010000000','20222111132210000000'))}
def diff(a,b):return tuple(i-j for i,j in zip(a,b,strict=True))
def inc(a,b):return tuple(i+j for i,j in zip(a,b,strict=True))
Y=[];times=[0];P=[(0,0,0,0,0)];turn=[];back=[]
with gzip.open(root/'walk.csv.gz','rt') as f:
 for x,r in enumerate(csv.DictReader(f)):
  assert int(r['x'])==x
  v=tuple(int(r[k]) for k in ['virgin']+['c'+str(j)for j in range(19)])
  Y.append(v)
  turn.append(sum(v[i] for i in (3,5,6,10)));back.append(int(r['reach']))
  times.append(times[-1]+sum(v));assert times[-1]==int(r['t'])
  assert turn[-1]==int(r['rights'])
  # At each departure the nonzero population i gains at old i-1 and loses at old i.
  P.append(inc(P[-1],tuple(v[i]-v[i+1] for i in (5,7,9,11,12))))
  assert min(P[-1])>=0
def owner(v,d,inf=False):
 return min(names,key=lambda n:(max if inf else sum)(abs(a-d*b)for a,b in zip(v,M[n])))
def repeat(s,letters):
 t=''.join(i for i in s if i in letters)
 return sum(a==b for a,b in zip(t,t[1:]))
def row(x,D):
 v=diff(Y[x],Y[x-D])
 return v,sum(v)-16*D,turn[x]-turn[x-D]-6*D,back[x]-back[x-D]
details=io.StringIO();w=csv.writer(details,lineterminator='\n')
w.writerow(['x','j','d_difference','old9_difference','old12_difference','Z5','Z7','Z9','Z11','Z12','clock_error','u','v','nearest','exact','edge'])
edge_rows=[];comparisons=[];summary=[];old=''
for k in range(5,16):
 D=3*2**(k-1);b=90+D*2;limit=min(D,len(Y)-b-1)
 first=None;firstR=None;firstL=None
 for j in range(1,limit+1):
  _,d,r,l=row(b+j,D)
  if d not in (0,4*D)and first is None:first=j
  if r!=0 and firstR is None:firstR=j
  if l!=0 and firstL is None:firstL=j
  if None not in (first,firstR,firstL):break
 stop=first if first else limit+1
 state=None;prev=None;letters='';rounded='';exact='';exceptions=[];clock=None;mistakes=[];long=0
 errors_h=[];first_profile=None;lastH=None;consecutive=0
 def change(j):
  return diff(diff(P[b+j+1],P[b]),diff(P[b-D+j+1],P[b-D]))
 for j in range(1,min(stop,limit)+1):
  x=b+j
  v,d,r,l=row(x,D)
  z=change(j);delta=diff(z,change(j-1))
  a7,a9=z[1],z[2]
  inside=a7 in (0,D) and a9 in (0,D) and z[0]==a7-D and z[3]==a9+D-2
  cur=(a7//D,a9//D) if inside else None
  edge=inside and (j==2 or prev is not None and sum(abs(i-t)for i,t in zip(cur,prev))==1)
  if j>=2 and not edge:mistakes.append((j,z))
  lhs=times[x+1]-times[b]-times[x-D+1]+times[b-D]
  rhs=20*D+16+16*D*j+2*(z[2]+z[4])
  if j>=9 and lhs!=rhs and clock is None:clock=j
  name=owner(v,D,True) if j>2 else 'BC'[j-1]
  norm=tuple(round(i/D)for i in v)
  lab=next((k for k,u in M.items()if u==norm),'?') if j>2 else 'BC'[j-1]
  match=all(a==u*D for a,u in zip(v,M[name]))
  if k==15:
   w.writerow([x,j,d+16*D,delta[2],delta[4],*z,lhs-rhs,*(cur if cur else ('','')),name,int(match),int(edge)])
  if j<stop:
   letters+=name;rounded+=lab;exact+=name if match else '?'
   if not match:exceptions.append(j)
   if not match and j>9 and first_profile is None:first_profile=j
   if d==4*D:
    long+=1
    if lastH==j-1:consecutive+=1
    lastH=j
   if j>=3 and ((d==4*D)!=(prev is not None and cur is not None and prev[1]==0 and cur[1]==1)):
    errors_h.append(j)
  prev=cur
 if first:
  for j in range(first-2,min(first+3,limit)+1):
   x=b+j;v,d,r,l=row(x,D)
   closest=owner(v,D)
   residual=tuple(i-z*D for i,z in zip(v,M[closest]))
   edge_rows.append([k,b,D,x,j,j-first,closest,d,r,l,*residual])
  v,d,r,l=row(b+first,D);state=mistakes[0][0]if mistakes else None
  comparisons.append(dict(k=k,first=first,prior_last=letters[-1],equalAB=letters.count('A')==letters.count('B'),
     closest=owner(v,D),d16_error=d,R_error=r,reach_error=l,step=state,clock_error=lhs-rhs,
     leaves_at_or_before=state in (first-1,first),form=(change(first-1)[1]==D if state==first else
     change(first-1)[0] in (2,4)if state==first-1 else None)))
 E=dict(k=k,b=b,D=D,F=first,first_R=firstR,first_reach=firstL,good=stop-1,counts=dict(Counter(letters)),
   long=long,not_exact=exceptions,first_unexpected=first_profile,AB_repeat=repeat(exact,'AB'),CH_repeat=repeat(exact,'CH'),
   AB_repeat_complete=repeat(letters,'AB'),CH_repeat_complete=repeat(letters,'CH'),
   nearest_vs_normalized=sum(x!=y for x,y in zip(rounded,letters)),prior_sequence_differences=sum(x!=y for x,y in zip(old,letters)),
   inventory_fail=mistakes,identity_fail=clock,high_bit_mismatches=errors_h,high_adjacent=consecutive)
 summary.append(E);old=letters
 print('k',k,'F',first,'R',firstR,'reach',firstL,'profiles',E['counts'],'exceptions',exceptions[:12],
       'first bit fail',mistakes[:1],'time identity fail',clock)
 if k==15:
  (root/'sequence.txt').write_text(letters+'\n')
  print('Scale 15 exact exclusions, repeated AB,CH',len(exceptions),E['AB_repeat'],E['CH_repeat'])
  print('Prior sequence mismatches',E['prior_sequence_differences'],'identity first fail',clock)
with (root/'breaks.csv').open('w') as f:
 t=csv.DictWriter(f,list(comparisons[0]),lineterminator='\n')
 t.writeheader();t.writerows(comparisons)
with (root/'boundary.csv').open('w') as f:
 t=csv.writer(f,lineterminator='\n')
 t.writerow(['k','b','D','x','j','j_minus_failure','closest_L1','short_error','R_error','lag_error','virgin']+['c'+str(i)for i in range(19)])
 t.writerows(edge_rows)
(root/'inventory.csv.gz').write_bytes(gzip.compress(details.getvalue().encode(),mtime=0))
(root/'inventory.json').write_text(json.dumps(summary,indent=2)+'\n')

