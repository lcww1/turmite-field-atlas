"""Out-of-sample check on the subsequent reference-eleven catalogue."""
from filter import *
import hashlib
out=[]
for key in ['filter.py','tally.py','prescribed.csv','real.csv']:
    print(key,hashlib.sha256(Path(key).read_bytes()).hexdigest())
p=atlas/'period-812'
n=11
test=engine(n)
for filename in ('visits.csv','extras_visits.csv'):
    rows=list(csv.DictReader((p/filename).open()))
    print(filename,len(rows),list(rows[0].keys()))
    for r in rows:
        d=tuple(map(int,(r['a'],r['b'],r['c'])))
        if d[2]==9:d=returns.target.flip(n,d)
        h,arr=boundary.simulate(n,r['observed'])
        assert h==returns.approach.history(n,d)
        z=translate(arr)
        k,size=test('.'+z)
        out.append([filename,r['order'],r['observed'].count('F'),r['observed'].count('G'),z,int(size>0)])
print(len(out),Counter((y[2],y[3],y[-1])for y in out))
with open('eleven.csv','w',newline='') as f:
    wr=csv.writer(f,lineterminator='\n')
    wr.writerow(['table','order','F','G','contacts','pass']);wr.writerows(out)
assert len(out)==282 and all(z[-1] for z in out)
