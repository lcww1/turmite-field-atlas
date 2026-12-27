"""Run from the parent of the extracted 45-trillion report.
Supply PYTHONPATH=report/code:report/witness and an output CSV filename.
"""
from history45 import *
import barrier45
from itertools import chain
rates={}
for f in ('contextCosts','paired'):
    for z in parse(out/(f+'45.csv')):
        rates[int(z['opening'])]=int(z['turns_actual']),int(z['visits_actual'])
spans={int(z['opening']):z for z in parse(out/'longFollow45.csv')}
assert set(spans)==set(rates)
examples=chain(prior_sample(),observations(stored())[1])
rows=[]
for item in examples:
    entry,copy=barrier45.controls(item)
    if entry['status']!='kept':continue
    op=entry['opening'];q=spans.pop(op);u=int(q['close']);end=(1+u//10**12)*10**12
    if q['tracked']!='1' or u+10**11>end:continue
    orbit=item[4]
    assert all(outer(z)for z in orbit) and len(orbit)==int(q['new_size'])
    dt=int(q['wait'])if q['wait']else 10**11
    rows.append(dict(era=str(end//10**12-1),opening=op,start=u,
        radius=min(max(abs(x),y,-1-y)for x,y,h in orbit),size=len(orbit),
        turns=rates[op][0],price=rates[op][1],wait=dt if dt<10**11 else ''))
assert not spans
with open(sys.argv[1],'w',newline='')as f:
    writer=csv.DictWriter(f,rows[0],lineterminator='\n');writer.writeheader();writer.writerows(rows)
print('Historical observations',len(rows))
