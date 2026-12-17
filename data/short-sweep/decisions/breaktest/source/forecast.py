"""Generate the primary paired-clock test and secondary fixed forecasts.
Uses the sealed prefix only. All decisions use integer arithmetic.
"""
from pathlib import Path
import gzip,csv,io,sys
assert __debug__
src=Path(sys.argv[1])
out=Path(sys.argv[2])
# Least squares fit described in plan.md, frozen at one-millionth resolution.
coef=[-248112,140889,144163,-28550,83161,-284686,-359636,187274,531116,-177067,-100225,-88152,-87254,240383,-878183,-546207,897235,-338631,309654,306003,-391573,18110,-46135,-72160,-74356,287627,1007517,572865,79612,917414,-299897,-35071,607440,-197262,-116105,-92328,-87373,-440367,-357726,-72483,-144029,-91031,214678,99729,-518888,20153,-46068,-75285,-79653,-102670,-85730,-281294,-351674,221393,-298779,-282386,128086,-163618,-107851,-87455,-86745]
Y=[];t=0
with gzip.open(src/'packed.csv.gz','rt') as f:
 for i,row in enumerate(csv.DictReader(f)):
  r={k:int(v) for k,v in row.items()}; assert i==r['x']
  r['d']=r['t']-t;t=r['t']
  r['w']=3*r['d']-8*r['rights']
  Y.append(r)
assert len(Y)==116105
D=49152
s=io.StringIO()
print('x,j,ref,d16,d20,inherited,median,linear,R,reach,gain',file=s)
for x in range(116105,138000):
 z=x-D;r=Y[z]
 lo=r['d']+16*D;hi=r['d']+20*D
 naive=3*r['d']-2*Y[z-D//2]['d']
 med=sorted(y['w']for y in Y[z-4:z+5])[4]
 votes=[z]+[y['c'+str(a)]for y in Y[z-2:z+3]for a in range(4,16)]
 score=sum(a*b for a,b in zip(votes,coef,strict=True))
 print(x,x-98394,z,lo,hi,naive,hi if r['w']-med>6*D else lo,
       hi if score>400000*z else lo,r['rights']+6*D,r['reach'],2*x-28+7*(x%2),sep=',',file=s)
(out/'predictions.csv.gz').write_bytes(gzip.compress(s.getvalue().encode('ascii'),mtime=0))
