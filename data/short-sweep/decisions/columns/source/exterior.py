"""Exact integer reduction for the infinite 19-letter EXTERIOR only.
The interior hypothesis is deliberately not invoked by this checker.
Run as python3 source/exterior.py output/gates.json
"""
from collections import Counter
import hashlib,json,sys
assert __debug__
W="LLRLRRLLLRLLLLLLLLL"
D=[(0,1),(1,0),(0,-1),(-1,0)]
K=[97,221,101,205,85,165]
P=json.load(open(sys.argv[1]))
assert len(P)==6 and len(W)==19

def follow(raw,pose):
 x,y,h=pose
 out=[]
 for c in raw:
  assert c<=19
  out.append((x,y,h,c))
  h=(h+(1 if W[c%19]=='R' else -1))%4
  x+=D[h][0]; y+=D[h][1]
 return out,(x,y,h)

def vertical(n):
 # Start of the stretch, relative to the front. Relative to latitude -n.
 return -1,190+2*(n%2),3

def tokens(n):
 r=(n-140)%6
 return [bytes.fromhex(P[r][name]) for name in ('begin','climb','top','bottom')]

def member(n):
 # The finite local extent checks below hold at all columns in this residue.
 # Use local coordinates at longitude n and latitude -n for begin, climb,
 # bottom, and +n for top. Climb copy j is 4j higher than the first.
 a,b,c,d=tokens(n)
 p=n%2
 start,out=follow(a,(0,41,1))
 assert out==vertical(n)
 climb,q=follow(b,out)
 assert q==(-1,194+2*p,3) and len(b)==16 and b.count(0)==4
 assert 190+2*p+4*((n-140)//2)==2*n-90
 end,out=follow(c,(-1,-90,3))
 assert out==(-6,-92,2)
 exit,out=follow(d,(-10,16,2))
 assert out==(1,40,1) and len(d)==181
 assert len(a)+16*((n-140)//2)+len(c)==8*n+K[(n-140)%6]
 assert sum(s.count(0) for s in (a,c,d))+4*((n-140)//2)==2*n-28+7*p
 # Two signals. Positions are relative to the front and to latitude -n.
 # The vertical loop starts no lower than 189-n and goes upward.
 # The upper piece has latitude >= n-92 > 41-n.
 for t in (3,4):
  z=(t-4,41)
  assert [(k,row[3])for k,row in enumerate(start) if row[:2]==z][-1]==(t,1)
  assert [(k,row[3])for k,row in enumerate(exit) if row[:2]==z][0]==(175+t,2)
 assert n-92 > 41-n and all(y>=189 for x,y,h,v in climb)
 for name,s in [('begin',start),('climb',climb),('top',end),('bottom',exit)]:
  assert all(-43<=x<=0 for x,y,h,v in s)
  if name in ('begin','climb'):
   assert all(x>=-3 and 0<=y<=196 for x,y,h,v in s)
  elif name=='top':
   assert all(-92<=y<=-69 for x,y,h,v in s)
  else:
   assert all(0<=y<=41 and (x>=-3 or y<=16) for x,y,h,v in s)
  print(n,name,len(s),'zero',sum(v==0 for x,y,h,v in s),
        'relative support',min(x for x,y,h,v in s),max(x for x,y,h,v in s),
        min(y for x,y,h,v in s),max(y for x,y,h,v in s))

for n in range(140,146):member(n)

# Physical blank prefix, no externally supplied field. Count values 1..19
# modulo 19, reserving zero exclusively for never departed.
B={}
x,y,h=0,0,2
for t in range(1789227):
 assert x<140
 z=(x,y); val=B.get(z,0)
 B[z]=val%19+1
 h=(h+(1 if W[val%19]=='R' else -1))%4
 x+=D[h][0];y+=D[h][1]
assert (x,y,h)==(140,-99,1) and len(B)==33837
print('Blank prefix',t+1,'arriving area',len(B)+1,'position',x,y,h)

# Infinite reference trajectory without interiors. At its high gate replace
# pose only, then run the exact lower piece. Explicitly replay the first
# 160 intervals and check each requested label in chronological order.
last=299
checks=0
for n in range(140,last+1):
 a,b,c,d=tokens(n)
 head=(n,41-n,1)
 first,high=follow(a+b*((n-140)//2)+c,head)
 assert high==(n-6,n-92,2)
 lower,nxt=follow(d,(n-10,16-n,2))
 assert nxt==(n+1,40-n,1)
 # Presence of every wedge site just before the interior. Rows below
 # column 257 will be completely covered at the close of 299.
 for u in range(28,n-3):
  for v in range(max(-u,17-n),min(u-55,n-92)+1):
   assert (u,v) in B or (u,v) in {(a,b) for a,b,h,c in first},(n,u,v)
 for u,v,h,label in first+lower:
  assert B.get((u,v),0)==label
  B[(u,v)]=label%19+1
  checks+=1
assert all((u,v) in B for u in range(28,257) for v in range(-u,u-55+1))
print('Protected wedge cover on the finite panel, core 28..256 filled by 299.')
print('Verified exterior departures',checks,'columns 140..299')

# Every query in n>=300 occurs at u>=n-43, so its history uses only columns
# j>=n-43>=257. For a query at nonnegative y, translate all prior visits
# by (-6,-6) to column n-6. For negative y use (-6,+6).
#
# At j>=257 all lower pieces have y<-6. All upper pieces have y>6.
# Climb copies numbered r=0..q-1 start in coordinates relative to -j.
# For nonnegative queries drop first three copies (their y<0) and match
# r to r-3. For negative queries drop the last three (their y>=0) and
# match r to r. No deleted copy contributes to a matched query. The
# relative labels, chronology, headings and multiplicities are preserved.
# The largest relative height 196 comes from member(). For the last
# three copies use -j + 4*(q-3) >= j-294, which would be too coarse at
# 257. Their first relative height is actually >=189 as checked below.
for n in range(140,146):
 a,b,c,d=tokens(n)
 climb,_=follow(b,vertical(n))
 assert all(189<=y<=196 for x,y,h,v in climb)
# Check the least j. Strengthening j only improves the four inequalities.
j=last+1-43
assert 196-(j-6)<-6 and j-6-92>6
assert 196+8-j<0
assert j-282-12+189>=0
print('Every query above 299 reduces by 6 columns, per the accompanying proof.')

