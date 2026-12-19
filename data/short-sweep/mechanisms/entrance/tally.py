from filter import engine,programme,boundary,translate,atlas
from itertools import product
from collections import Counter, defaultdict
import csv
from pathlib import Path
def lines(p):return list(csv.DictReader(p.open()))
def save(name,rows):
    with open(name,'w',newline='')as f:
        w=csv.DictWriter(f,fieldnames=rows[0].keys(),lineterminator='\n')
        w.writeheader()
        w.writerows(rows)
table=[]
for n in range(5,11):
    test=engine(n)
    for fg in ['00','01','10','11']:
        z=Counter()
        for d in product(range(n-4),range(n-3),range(n-2)):
            s=programme(n,d,fg)
            ix,size=test('.'+s)
            alt=test('.'+s,(0,0,1))[1]
            z[ix]+=1
            table.append(dict(n=n,a=d[0],b=d[1],c=d[2],bits=fg,contacts=s,first_failure=ix-1 if ix>=0 else -1,accept=int(size>0),startV=int(alt>0)))
        print('prescribed',n,fg,sum(z.values()),'passed',z[-1], 'first failure indices',list(z.items())[:4],flush=True)
save('prescribed.csv',table)
controls=[]
for n,f in [(10,atlas/'central-732/fixed10.csv'),(9,atlas/'period-732/extras9.csv'),(9,atlas/'central-732/east9.csv')]:
    test=engine(n)
    for row in lines(f):
        a,b,c=map(int,[row[q] for q in 'abc'])
        trips,d=boundary.visits(row,int(c==n-2))
        calls=''.join(boundary.LABEL[r[0][1:4]] for r in trips)
        _,arr=boundary.simulate(n,calls)
        z=translate(arr)
        ix,size=test('.'+z)
        if size==0:print('FAILED',n,row['order'],ix,z,flush=True)
        controls.append(dict(n=n,order=row['order'],word=row['rule'],inlets=calls,contacts=z,passed=int(size>0)))
    print('control',n,f.name,len(controls),'passed',sum(r['passed'] for r in controls),flush=True)
save('real.csv',controls)
assert all(r['passed'] for r in controls)
