"""Check full captured read strings and reconstruct the five-column input
at the upper gate. Every inferred value comes from the first actual read of
that cell after the gate. Unread positions stay unspecified."""
from pathlib import Path
import ast,csv,gzip,hashlib,sys
assert __debug__
prior=Path(sys.argv[1]);root=Path(sys.argv[2])
word='LLRLRRLLLRLLLLLLLLL'
def plan():
 cases={}
 for line in (prior/'resetpath.txt').read_text().splitlines():
  k,x,d,digest,counts=line.split(maxsplit=4)
  cases[int(x)]=(int(k),int(d),digest,ast.literal_eval(counts))
 return cases
def tiles(k):
 p=[(0,0,8,5,4)]*2
 spec=[(0,10,8,5,4),(0,10,6,5,0),(0,0,6,5,0),p[0]]
 top=[(0,10,8,5,4),(0,11,6,5,4),(0,11,5,4,4),(12,9,0,0,0),
      (10,9,5,5,0),(0,10,6,4,0),(0,0,6,4,0),(0,0,6,4,0)]
 rows=[]
 for i in range(k-1,0,-1):
  rows.extend(spec+p*(3*2**(i-1)-2))
 return rows+top
def verify(x,r,raw,k):
 first,up,last=[r[key] for key in ('first4_offset','upper_return','second_crossing')]
 lead=8*x+[97,221,101,205,85,165][(x-140)%6]
 gates={lead:(x-6,x-92,2),first:(x-6+x%2,-4,2),up:(x-5-x%2,-3,0),
        last:(x-4-x%2,-4,2),len(raw)-181:(x-10,16-x,2),len(raw):(x+1,40-x,1)}
 xh=x;yh=41-x;dh=1
 width=0;issues=0;prior_colour={};unique=0
 maxY=-10**7
 if k:
  expected=tiles(k)
  h=len(expected)
  assert h==x-88
  for v,row in enumerate(expected):
   for u,target in enumerate(row):
    if target:prior_colour[x+u-8,v-3]=[target,None]
  unique=len(prior_colour)
  assert unique==3*(x-90)+7
 for t,c in enumerate(raw):
  if t in gates and (xh,yh,dh)!=gates[t]:issues+=1
  if (lead<=t<first)or (up<=t<last):
   width=max(width,x-xh);maxY=max(maxY,yh)
   if yh< -3:issues+=1
   if k:
    pair=prior_colour.get((xh,yh))
    if pair is None:issues+=1
    else:
     prev=pair[1]
     if prev is None:
      if c!=pair[0]:issues+=1
     elif c!=prev:issues+=1
     pair[1]=c%19+1
  elif (first<=t<up)or (last<=t and t<len(raw)):
   if yh>=-3:issues+=1
  if t==lead and k and (xh,yh,dh)!=(x-6,x-92,2):issues+=1
  dh=(dh+(1 if word[c%19]=='R'else -1))%4
  xh+=(0,1,0,-1)[dh];yh+=(1,0,-1,0)[dh]
 if (xh,yh,dh)!=gates[len(raw)]:issues+=1
 unread=sum(pair[1] is None for pair in prior_colour.values())
 assert len(raw)==sum(raw.count(i)for i in range(20))
 assert sum(raw.count(i)for i in (2,4,5,9))==r['rights']
 assert raw.count(0)==r['virgin']
 assert all(raw.count(i)==r['c'+str(i%19)] for i in range(1,20))
 return {'first_upper':first-lead,'first_lower':up-first,'second_upper':last-up,'second_lower':len(raw)-last,
  'lead':lead,'upper_width':width,'highest_y':maxY,'populated':unique,'unread':unread,'issues':issues}
pred=plan();table=[];t=0;size=0;old_size=0
with gzip.open(root/'walk.csv.gz','rt') as walk,gzip.open(root/'capture.bin.gz','rb') as tape:
 for row in csv.DictReader(walk):
  x=int(row['x']);dur=int(row['t'])-t;t+=dur
  if not int(row['captured']):continue
  raw=tape.read(dur)
  assert len(raw)==dur
  digest=hashlib.sha256(raw).hexdigest()
  k=pred[x][0] if x in pred else 0
  code={'x':x,'k':k,'duration':dur,'digest':digest,'match':None,'count_match':None,
        'previously_measured':None}
  if k:
   _,duration,predicted,counts=pred[x];old=k in (5,6,7,13)
   code.update(match=int(predicted==digest and duration==dur),
     count_match=int(counts==[raw.count(i)for i in [0,19,*range(1,19)]]),previously_measured=int(old))
   if old:old_size+=dur
   else:size+=dur
  code.update(verify(x,{p:int(q)for p,q in row.items()},raw,k))
  table.append(code)
 assert tape.read()==b''
print('Chronological bytes, prior four',old_size,'other seven',size)
print('Matches',sum(c['match']or 0 for c in table),'of',sum(1 for c in table if c['k']))
print('Specified sites',sum(c['populated'] for c in table),'missing',sum(c['unread']for c in table),'issues',sum(c['issues']for c in table))
for c in table:
 print(c['x'],c['k'],c['duration'],c['upper_width'],c['match'],c['issues'])
with (root/'tiles.csv').open('w')as f:
 w=csv.DictWriter(f,list(table[0]),lineterminator='\n')
 w.writeheader();w.writerows(table)

