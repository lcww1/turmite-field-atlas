"""Check the 12-column reduction when omitting the two upper excursions.
All controls use physical blank starts. Run from the study root.
"""
import sys,csv,gzip,json
from collections import Counter
from pathlib import Path
assert __debug__
root=Path(sys.argv[1])
W='LLRLRRLLLRLLLLLLLLL'
moves=((0,1),(1,0),(0,-1),(-1,0))
P=json.loads((root/'gates.json').read_text())
def follow(start,bs):
 x,y,h=start;result=[]
 for c in bs:
  result.append((x,y,h,c))
  h=(h+(1 if W[c%19]=='R' else -1))%4
  x+=moves[h][0];y+=moves[h][1]
 return result,(x,y,h)
def parts(i):
 c=P[(i-140)%6]
 a,b,d,e=[bytes.fromhex(c[q]) for q in ('begin','climb','top','bottom')]
 f=a+b*((i-140)//2)+d
 return f,e

# Extract the two short, complete reference columns 140 and 141.
with gzip.open(root/'edge19.bin.gz','rb') as f, gzip.open(root/'edge19-stats.csv.gz','rt') as g:
 lower=[]
 for row in csv.DictReader(g):
  i=int(row['x'])
  if i>141:break
  if int(row['captured']):
   b=f.read(int(row['steps']))
   if i>=140:
    front,_=parts(i)
    tr,_=follow((i,41-i,1),b)
    a=next(t for t in range(len(front),len(b)) if tr[t][1]<=-4)
    u=next(t for t in range(a,len(b)) if tr[t][1]>-4)
    v=next(t for t in range(u,len(b)) if tr[t][1]<=-4)
    lower.append([b[a:u],b[v:]])

def lowerParts(i):
 r,s=lower[i%2];q=(i-140)//2
 return r[:4]*q+r+r[-4:]*q,s[:4]*q+s
def F(i):return (i,41-i,1)
def gate1(i):return (i-6+i%2,-4,2)
def upper2(i):return (i-5-i%2,-3,0)
def gate2(i):return (i-4-i%2,-4,2)
def pocket(i,x,y):
 return x<=i-4 and -3<=y<=i-92 and x-y>=55
for i in (140,141):
 p=i%2;r,s=lower[p]
 A,h=follow(gate1(i),r)
 assert h==upper2(i)
 B,h=follow(gate2(i),s)
 assert h==F(i+1)
 assert len(r)==4*i-370 and len(s)==2*i+469+32*p
 assert r.count(0)==0 and s.count(0)==41+3*p
 assert min(y for x,y,d,c in A)==89-i
 assert all(i-11<=x<=i and -i<=y<=-4 for x,y,d,c in A+B)
 for piece,pose,dy in [(r[:4],gate1(i),-2),(r[-4:],upper2(i),2),(s[:4],gate2(i),-2)]:
  seg,h=follow(pose,piece)
  assert not piece.count(0)
  assert h==(pose[0],pose[1]+dy,pose[2])
  assert all(i-6<=x<=i-4 and -5<=y<=-2 for x,y,d,c in seg)
 print('parity',p,'template lengths',len(r),len(s),'extra downward, upward and downward loops',[t.hex() for t in [r[:4],r[-4:],s[:4]]])

# Regenerate the exact exterior contacts and account for the omitted upper
# paths by moving the head, with no intervening writes on the reference tape.
old={}
x=y=0;h=2
for _ in range(1789227):
 c=old.get((x,y),0)
 old[x,y]=1+c%19
 h=(h+(1 if W[c%19]=='R' else -1))%4
 x+=moves[h][0];y+=moves[h][1]
assert (x,y,h)==F(140) and len(old)==33837
count=0
for i in range(140,400):
 lead,end=parts(i)
 a,b=lowerParts(i)
 assert b.endswith(end)
 assert len(a)==4*i-370 and len(b)==2*i+469+32*(i%2)
 assert len(lead)+len(a)+len(b)+2*(i-88)+2>=8*(2*i-28+7*(i%2))+234
 A,H=follow(F(i),lead)
 assert H==(i-6,i-92,2)
 B,H=follow(gate1(i),a);assert H==upper2(i)
 C,H=follow(gate2(i),b);assert H==F(i+1)
 assert all(v<=-4 for u,v,d,c in B+C)
 assert all(u<=i-4 and v>=17-i and u-v>=55 and u+v>=0 and c!=0 for u,v,d,c in B+C[:-181])
 assert C[-181][:3]==(i-10,16-i,2)
 for u,v,d,c in A+B+C:
  assert old.get((u,v),0)==c,(i,u,v,c,old.get((u,v),0))
  old[u,v]=c%19+1
  count+=1
print('Exact fixed reads checked through column 399',count)

# The map on an event in column j sends j to j−12, x to x−12 and y to
# y−12 when y>=32, y+12 when y<=-32 and y otherwise. For j>=357, the
# first 6/last 6 climb copies and first/last 6 lower loops are far from
# the middle cut lines. Check the extremal values used in the proof.
j=400-43
assert 196+5*4-j < -32-12   # climb bottom, even at the highest shifted copy
assert j-282-4*6+189>32+12  # climb top, even at the lowest shifted copy
assert 196+12-j < -32       # fixed lower pieces for j and j−12
assert j-12-92>32           # fixed top
assert -5-2*5 > -32+12      # six highest descending repetitions
assert -3-2*6 > -32+12      # six highest ascending repetitions
assert 137+12+2-j < -32-12  # six lowest repetitions
print('The 12-column reduction applies beyond the finite panel, as in METHOD.md.')

# Verify selected full traces without assuming a lower time.
checked=[];delays=[]
with gzip.open(root/'edge19.bin.gz','rb') as f,gzip.open(root/'edge19-stats.csv.gz','rt') as g:
 for d in csv.DictReader(g):
  if not int(d['captured']):continue
  i=int(d['x']);bs=f.read(int(d['steps']))
  if i<140:continue
  lead,_=parts(i)
  a,b=lowerParts(i)
  assert bs.startswith(lead) and bs.endswith(b)
  hh=(i-6,i-92,2)
  cur=list(hh);t=len(lead)
  def travel(cur,t):
   start=t
   while pocket(i,cur[0],cur[1]):
    x,y,h=cur;c=bs[t]
    assert c
    h=(h+(1 if W[c%19]=='R' else -1))%4
    cur[:]=[x+moves[h][0],y+moves[h][1],h]
    t+=1
   return t
  t=travel(cur,t)
  assert tuple(cur)==gate1(i)
  assert bs[t:t+len(a)]==a
  t+=len(a)
  cur=list(upper2(i));u=travel(cur,t)
  assert tuple(cur)==gate2(i)
  assert bs[u:]==b
  checked.append(i)
  if u-t>18:
   delays.append((i,u-t))
 assert f.read()==b''
print(len(checked),'complete recorded interiors matched, last',checked[-1], 'observed long second trips',delays)

with gzip.open(root/'scale.csv.gz','rt') as f:
 totals=Counter()
 for r in csv.DictReader(f):
  i=int(r['x'])
  if i>=140:
   p=i%2
   assert int(r['first4_x'])==p-6 and int(r['crossings4'])==2
   assert int(r['below4'])==6*i+99+32*p
   totals[p]+=1
 print('Two lower visits and exact durations, intervals by parity',dict(totals))
