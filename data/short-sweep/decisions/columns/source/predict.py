"""One-shot forecasts fixed using only previous data through x=60,000."""
import csv,gzip,statistics,sys
with gzip.open(sys.argv[1],'rt') as f:R=[{k:int(v) for k,v in row.items()} for row in csv.DictReader(f)]
assert len(R)==60000
def w(i):return 3*R[i]['steps']-8*R[i]['rights']
D=24576
print('x,ref,lo,hi,rights,reach,point')
for x in range(60000,68000):
 i=x-D
 lo=R[i]['steps']+16*D
 hi=lo+4*D
 point=hi if w(i)-statistics.median(w(k) for k in range(i-4,i+5))>6*D else lo
 print(x,i,lo,hi,R[i]['rights']+6*D,i-R[i]['xmin'],point,sep=',')

