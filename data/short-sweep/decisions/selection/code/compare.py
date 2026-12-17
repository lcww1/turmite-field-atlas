"""Report truths that were unseen at ranking time and controlled edit outcomes."""
from pathlib import Path
from collections import Counter
from statistics import median
import csv
def read(f):
    return list(csv.DictReader(open('analysis/'+f+'.csv')))
base={r['word']:r for r in read('starts')}
pos=[r for r in base.values() if r['order']]
for r in pos:assert int(r['graph'])==(int(r['K'])==9)
print('positive',len(pos),'K',Counter(int(r['K']) for r in pos))
print('construction outside inventory',len({r['order'] for r in pos if r['graph']=='1' and r['known']=='0'}))
print('graph misses',[(r['word'],r['K'],r['period']) for r in pos if r['graph']=='0'])
for t in ['4096','65536']:
    rr=[r for r in read('conditional') if r['t']==t]
    print('assume P,K',t,len(rr),[(arm,sum(r[arm]=='1' for r in rr)) for arm in ('frequency','period','lag','paint','joint','local')])
if not Path('analysis/edited-outcomes.csv').exists():quit()
edits=read('edited-outcomes')
for r in edits:
    i=int(r['colour'])
    assert r['word'][i]!=r['new_word'][i] and r['word'][:i]+r['word'][i+1:]==r['new_word'][:i]+r['new_word'][i+1:]
    assert int(r['K'])<=i and int(r['locked'])>0
    if r['outcome'] in ('changed','same'):
        assert (r['outcome']=='same')==(r['new_order']==r['order'])
        if r['outcome']=='same':assert r['period']==r['new_period']
print('final',Counter(r['outcome'] for r in edits))
print('same order different vector',sum(r['outcome']=='same' and any(r[z]!=base[r['word']][z] for z in ('dx','dy')) for r in edits))
print('changed order equal period',sum(r['outcome']=='changed' and r['period']==r['new_period'] for r in edits))
delta=[int(r['relative']) for r in edits]
print('relative',min(delta),median(delta),max(delta),'negative,zero,positive',sum(i<0 for i in delta),delta.count(0),sum(i>0 for i in delta))
print('by lead',Counter((r['outcome'],(int(r['relative'])>0)-(int(r['relative'])<0)) for r in edits))
