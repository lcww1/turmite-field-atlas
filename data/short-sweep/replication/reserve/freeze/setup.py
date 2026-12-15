import sys, hashlib,csv,math,datetime
from pathlib import Path
from decimal import Decimal,getcontext
getcontext().prec=52
root=Path(sys.argv[1])
b=Path('freeze')
baseline={r['rule']:r for r in csv.DictReader(open(root/'analysis/tables/endpoint.csv'))}
ha={r['rule']:r for r in csv.DictReader(open(b/'inputs.csv'))}
rows=list(csv.DictReader(open(b/'predictions.csv')))
assert len(ha)==len(rows)==69
clocks=[round(2*10**12*Decimal(2)**(Decimal(j)/8)) for j in range(1,17)]
for r in rows:
 w=r['rule']; r0=baseline[w]
 assert r0['regime']=='compact' and r0['orbit']==r['cycle'] and r0['area']==r['area_2T']
 lines=(root/'depth/records'/(w+'.samples')).read_text().splitlines()
 assert len(lines)==83 and lines[-1].split()[0:2]==['2000000000000',r['area_2T']]
 (b/'anchors'/w).write_text('\n'.join(lines+list(map(str,clocks)))+'\n')
print('Anchors regenerated for all 69 phases in',len(set(r["cycle"] for r in rows)),'cycles. Input GiB:',sum(int(r['bytes']) for r in ha.values())/2**30)
