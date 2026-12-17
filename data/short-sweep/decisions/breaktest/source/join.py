"""Exploratory exact edit between same-offset crossings on three scales."""
from pathlib import Path
from collections import Counter
import gzip,csv,json,sys,hashlib
assert __debug__
prior=Path(sys.argv[1]);out=Path(sys.argv[2])
g=json.loads((prior/'gates.json').read_text())
parts={}
with gzip.open(out/'capture.bin.gz','rb')as tape:
 for r in csv.DictReader((out/'tiles.csv').open()):
  raw=tape.read(int(r['duration']))
  if r['k']!='0':continue
  x=int(r['x']);q=0;pieces=[]
  for item in ('lead','first_upper','first_lower','second_upper','second_lower'):
   end=q+int(r[item]);pieces.append(raw[q:end]);q=end
  assert end==len(raw)
  parts[x]=pieces
def prefix(a,b):return next((i for i,(x,y)in enumerate(zip(a,b))if x!=y),min(len(a),len(b)))
def pose(labels):
 u,v,h=-6,-92,2
 for c in labels:
  h=(h+(1 if c in (2,4,5,9)else -1))%4
  u+=[0,1,0,-1][h];v+=[1,0,-1,0][h]
 return u,v,h
def compare(a,b):
 L,U,M,V,N=parts[a];D=b-a;q=D//2
 gate=g[(a-140)%6]
 cut=len(bytes.fromhex(gate['begin']))
 lead=L[:cut]+bytes.fromhex(gate['climb'])*q+L[cut:]
 low1=M[:4]*q+M+M[-4:]*q
 low2=N[:4]*q+N
 assert (lead,low1,V,low2)==tuple(parts[b][i]for i in (0,2,3,4))
 other=parts[b][1]
 j=prefix(U,other)
 s=prefix(U[::-1],other[::-1])
 start=pose(U[:j])
 tile=bytes([5,7,7,5])
 upper=U[:j]+tile*q+U[j:]
 candidate=lead+upper+low1+V+low2
 full=b''.join(parts[b])
 truth=candidate==full
 delta=Counter(other);delta.subtract(Counter(U))
 print('Crossings',a,b,'offset 17711, spacing',D)
 print('First upper durations',len(U),len(other),'difference',len(other)-len(U),'residual vs 2D',len(other)-len(U)-2*D)
 print('Longest common prefix',j,'and suffix',s,'net overlap',j+s-len(U))
 print('Upper old-colour differences',dict(sorted((k,v)for k,v in delta.items()if v)))
 print('Lead, lower and second upper reconstructed exactly. All five insertions match',truth)
 if truth:
  assert candidate==full
  assert pose(U[:j]+tile)==(start[0],start[1]-2,start[2])
  print('Position relative to (x,x) at insertion',start,'words inserted',q)
  print('Full physical output length',len(full),'and digest',hashlib.sha256(candidate).hexdigest())
 else:
  print('First unequal old reads',U[j],other[j],'both right-turn'if U[j]in(2,4,5,9)and other[j]in(2,4,5,9)else '')
 return truth
assert not compare(42377,66953)
assert compare(66953,116105)


# The first failure on scale 14 has a 60-step excursion absent on
# scale 15. Demonstrate the exact edit and its position on both fields.
small,medium,large=[parts[x][1]for x in (42377,66953,116105)]
a=302933;b=316122;u=316437
step=bytes([5,7,7,5])
assert medium[b:b+49152]==step*12288
assert large[b:b+147456]==step*36864
assert small[a]==5 and medium[a]==large[a]==4
assert pose(small[:a])==pose(medium[:a])==pose(large[:a])==(-10533,-35512,3)
assert pose(small[:u])==(-10533,-35512,1)
assert pose(small[:u+60])==(-10533,-35512,3)
assert pose(medium[:u+49152])==(-10533,-60088,1)
assert pose(large[:u+147456])==(-10533,-109240,1)
assert small[u]==6 and small[u+60]==7 and large[u+147456]==medium[u+49152]==5
loop=small[u:u+60]
trip=bytearray(small[:u]+small[u+60:])
assert trip[a]==5 and trip[u]==7
trip[a]=4;trip[u]=5
assert trip[:b]+step*12288+trip[b:]==medium
assert trip[:b]+step*36864+trip[b:]==large
x=y=0;h=1;seen={};R=0
for old in loop:
 seen.setdefault((x,y),[]).append(old)
 r=old in (2,4,5,9)
 R+=r;h=(h+(1 if r else -1))%4
 x+=[0,1,0,-1][h];y+=[1,0,-1,0][h]
assert len(seen)==24 and (x,y,h,R)==(0,0,3,19)
tile=[[6,5,0],[5,8,0],[5,7,10],[5,7,10],[5,8,0],[5,6,0],[5,6,10],[5,8,10],[5,8,0],[5,5,0]]
assert {z:m[0] for z,m in seen.items()}=={(x,y):c for y,row in enumerate(tile)for x,c in enumerate(row)if c}
assert all(r==list(range(r[0],r[0]+len(r)))for r in seen.values())
print('Scale 14 loop',loop.hex(),'rights',R,'sites',len(seen))
print('Exact edit confirmed. Remove 60 moves, replace 5 by 4 then 7 by 5, insert 12288 or 36864 copies of [5,7,7,5].')
print('All upper histories reconstructed, including the site collision in the shortest crossing.')
