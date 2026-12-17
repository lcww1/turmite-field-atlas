"""Compare two independent clocks. Audit four visit profiles and write next predictions."""
import sys,gzip,csv,io
from collections import Counter
from pathlib import Path
from itertools import zip_longest
assert __debug__
work=Path(sys.argv[1]); dest=Path(sys.argv[2])
def read(path):
 with (gzip.open(path,'rt') if path.name.endswith('.gz') else path.open()) as f:
  for row in csv.DictReader(f):yield {k:int(v) for k,v in row.items()}
clocks=[];righthand=[];reach=[];profiles=[];extras=[]
T=0
K=['virgin']+['c'+str(k) for k in range(19)]
gates=0
mins=[10**9]*2
for i,(r,e) in enumerate(zip_longest(read(work/'ring.csv'),read(work/'scale.csv'))):
 assert i==r['x']==e['x']
 hit=r['t']-T
 v=[r[k] for k in K]
 assert sum(v)==hit==e['duration']
 assert v[0]==e['gain']
 assert (v[3]+v[5]+v[6]+v[10])==e['rights']==r['rights']
 for name in ('t','area','y','h','reach','gate_start','gate_end','first4_offset','first4_x'):
  assert r[name]==e[name],(i,name)
 if i>=140:
  assert r['last_part']==e['last_part']==181
  assert r['gate_start']==r['gate_end']==1
  assert r['middle_new']==e['new_middle']==0
  mins=[min(x,r[k]) for x,k in zip(mins,('min_u_minus_v','min_u_plus_v'))]
  gates+=1
  assert r['first4_x']==-6+(i%2)
  extra=hit-r['first4_offset']-6*i-117-20*(i%2)
  if extra:extras.append((i,extra))
 clocks.append(hit);righthand.append(r['rights']);reach.append(r['reach']);profiles.append(v)
 T=r['t']
assert len(clocks)==68000
(dest/'ring.csv.gz').write_bytes(gzip.compress((work/'ring.csv').read_bytes(),compresslevel=6,mtime=0))
print('All 68,000 intervals match. Gate intervals',gates,'interior minima u−v,u+v',mins)
print('Max reach',max(reach),'ring guard',16256)
assert mins[0]>=55 and mins[1]>=0
assert extras==[(90+3*2**k,12*2**k+16*k-40) for k in range(5,15)]
print('Only nonzero extras, each 12·2^k + 16k − 40:',extras)
M={k:tuple(map(int,t))for k,t in zip('ABCH',['20222212111000000000','20222121211000000000','20222111112010000000','20222111132210000000'])}
for k,v in M.items():
 assert len(v)==20 and v[3]+v[5]+v[6]+v[10]==6
 assert sum(v)==(20 if k=='H' else 16)
previous='';prevparts='';cuts=[]
bounds=[]
with open(dest/'profiles.csv','w') as out:
 print('k,base,overlap,nA,nB,nC,nH,order_differences,clock_differences,AB_repeat,CH_repeat,exceptions',file=out)
 for z in read(dest/'scales.csv'):
  k,b,d,j=[z[key] for key in ['k','base','delta','first_clock_break_j']]
  assert b==90+3*2**k
  cuts.append(j)
  seq='';clock='';exceptions=[]
  for t in range(1,j):
   x=b+t
   v=tuple(a-c for a,c in zip(profiles[x],profiles[x-d]))
   g=tuple(round(u/d) for u in v)
   if t==1:m='B'
   elif t==2:m='C'
   else:m=next((s for s in M if g==M[s]),'?')
   seq+=m
   assert sum(v) in (16*d,20*d)
   clock+='S' if sum(v)==16*d else 'T'
   if any(u%d!=0 for u in v) or m=='?':
    exceptions.append((t,''.join(map(str,g)),[(n,v[n]-g[n]*d) for n in range(20) if v[n]!=g[n]*d]))
  def repeated(alphabet):
   s=[u for u in seq if u in alphabet]
   return sum(i==j for i,j in zip(s,s[1:]))
  dd=sum(i!=t for i,t in zip(previous,seq));dc=sum(i!=t for i,t in zip(prevparts,clock))
  print(k,b,len(previous),*[seq.count(c) for c in 'ABCH'],dd,dc,repeated('AB'),repeated('CH'),' '.join(str(e[0])for e in exceptions),sep=',',file=out)
  print(k,'exceptional profiles',[e[0]for e in exceptions],'repeats',repeated('AB'),repeated('CH'),'mismatches',dd,dc)
  if k==14:
   print('Detailed profile exceptions',exceptions)
   (dest/'sequence.txt').write_text(seq+'\n')
  bounds.append((b+j,clocks[b+j]-clocks[b+j-d]-16*d,righthand[b+j]-righthand[b+j-d]-6*d,reach[b+j]-reach[b+j-d]))
  previous,prevparts=seq,clock
print('First break (x, d−dref−16D, rights−ref−6D, reach−ref)',bounds)
fib=[0,1]
while fib[-1]<=max(cuts):fib.append(sum(fib[-2:]))
print('Exact Fibonacci coincidences',[(k,j,fib.index(j)) for k,j in enumerate(cuts,5) if j in fib])
print('j(k)−4·j(k−2)',[a-4*b for a,b in zip(cuts[2:],cuts)])
print('j(k)−j(k−1)−j(k−2)',[a-b-c for a,b,c in zip(cuts[2:],cuts[1:],cuts)])
with io.StringIO() as out:
 print('j,x,prior,expected_d,expected_rights,expected_reach,expected_profile',file=out)
 for j,m in enumerate(previous,1):
  x=90+3*2**15+j;ref=x-49152;older=ref-24576
  g=3*clocks[ref]-2*clocks[older]
  assert g==clocks[ref]+49152*(20 if m=='H' else 16)
  print(j,x,ref,g,righthand[ref]+6*49152,reach[ref],m,sep=',',file=out)
 (dest/'forecast15.csv.gz').write_bytes(gzip.compress(out.getvalue().encode(),mtime=0))
print('Next forecast',len(previous),'intervals, first x',98395,'last x',x)

