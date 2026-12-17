"""Compare all available reset observations and check the local preconditions."""
from resetpath import *
assert __debug__
root=Path(sys.argv[1])
def build(k):
 L=3*2**k
 pre,post=upper(k)
 board={}
 for raw,start,end in ((pre,(-6,L-2,2),(-6,-4,2)),(post,(-5,-3,0),(-4,-4,2))):
  u,v,h=start
  for c in raw:
   if (u,v)not in board:board[u,v]=[c,c]
   assert board[u,v][1]==c
   board[u,v][1]=c%19+1
   h=(h+(1 if word[c%19]=='R'else -1))%4
   u+=[0,1,0,-1][h];v+=[1,0,-1,0][h]
  assert (u,v,h)==end
 return board

# A strip assembled from disjoint row modules. Zero denotes unspecified,
# and a read on an unspecified position is an error even if zero is legal.
P=[(0,0,8,5,4)]*2
M=[(0,10,8,5,4),(0,10,6,5,0),(0,0,6,5,0),P[0]]
C=[(0,10,8,5,4),(0,11,6,5,4),(0,11,5,4,4),(12,9,0,0,0),
   (10,9,5,5,0),(0,10,6,4,0),(0,0,6,4,0),(0,0,6,4,0)]
def make(rows):
 return {(u-8,v):c for v,row in enumerate(rows) for u,c in enumerate(row) if c}
def module(rows):
 a=make(rows); touched=set();paths=[];n=len(rows)
 for start,end in [((-6,n-1,2),(-6,-1,2)),((-5,0,0),(-4,-1,2) if rows==C else (-5,n,0)),((-4,n-1,2),(-4,-1,2))]:
  u,v,h=start;reads=[]
  while 0<=v<n:
   assert len(reads)<100
   c=a[(u,v)]
   touched.add((u,v))
   a[u,v]=c%19+1
   reads.append(c)
   h=(h+(1 if word[c%19]=='R'else -1))%4
   u+=[0,1,0,-1][h];v+=[1,0,-1,0][h]
  assert (u,v,h)==end
  paths.append(bytes(reads))
  if end==(-4,-1,2):break
 assert touched==set(a)
 print('height',n,'reads',[x.hex() for x in paths],'times', list(map(len,paths)))
 return paths
p=module(P);s=module(M);c=module(C)
assert list(map(len,p))==[4,4,4] and list(map(len,s))==[8,24,8] and list(map(len,c))==[20,18]

def k_to_x(k):return 90+3*2**k
def test(k):
 # A marker and a number of plain pairs form each level.
 lengths=[3*2**i for i in range(1,k)]
 d=c[0]+b''.join(p[0]*(j//2-2)+s[0] for j in lengths)
 u=b''.join(s[1]+p[1]*(j//2-2)for j in lengths[::-1])+c[1]
 v=b''.join(p[2]*(j//2-2)+s[2]for j in lengths)
 assert (d,u+v)==upper(k)
 canvas=build(k)
 expected=make(sum((M+P*(j//2-2) for j in lengths[::-1]),[])+C)
 recovery={(u,v-3):z for (u,v),z in expected.items()}
 assert {z:row[0] for z,row in canvas.items()}==recovery
 assert len(canvas)==3*(k_to_x(k)-90)+7
 return path(k,root)
plans={k_to_x(k):test(k) for k in range(5,16)}
print('Checks of generated read sequences, unique initial tape entries and ports passed for k=5..15.')
with gzip.open(root/'edge19.bin.gz','rb') as f,gzip.open(root/'edge19-stats.csv.gz','rt') as st:
 hits=0;size=0
 for a in csv.DictReader(st):
  if not int(a['captured']):continue
  i=int(a['x']);b=f.read(int(a['steps']))
  if i in plans:
   assert b==plans[i],i
   print('Full trace',i,len(b))
   hits+=1;size+=len(b)
 assert hits==4
 print('Full traces checked',hits,'bytes',size)
for name in ['ring','packed']:
 file=root/(name+'.csv.gz')
 if not file.exists():continue
 passed=[];failed=[]
 with gzip.open(file,'rt') as src:
  for a in csv.DictReader(src):
   i=int(a['x'])
   if i not in plans:continue
   z=[int(a[j]) for j in ['virgin']+['c'+str(j)for j in range(19)]]
   if z==hist(plans[i]):passed.append(i)
   else:failed.append((i,z))
 print(name,'20-count profiles',len(passed),'matches',passed,'failures',failed)

