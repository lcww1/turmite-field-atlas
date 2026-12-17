"""Assemble the follow-up without changing the frozen results."""
from pathlib import Path
from projection import project
from collections import Counter
import csv,json
from fractions import Fraction

assert __debug__
out=Path('output')
def load(p):
    with p.open() as f:
        return list(csv.DictReader(f))

starts={r['word']:r for r in load(Path('inputs/starts.csv'))}
assert len(starts)==39 and all(s['result'] in {'guard','finite'} for s in starts.values())
words=[line.split()[0] for f in ('guards','short','regular') for line in Path('inputs',f+'.txt').read_text().splitlines()]
assert sorted(words)==sorted(starts)
ordinary=load(out/'verified36.csv')
assert len(ordinary)==36
a={r['rule']:r for r in ordinary}
with (out/'tileres.csv').open() as f:
    chk,more=csv.DictReader(f,fieldnames=list(ordinary[0]))
assert a[chk['rule']]==chk and more['rule'] not in a
a[more['rule']]=more
poses={r['word']:r for r in load(out/'poses.csv')}
assert len(a)==37 and set(poses)==set(a)
assert not any(int(r['prelude']) for r in poses.values())
assert set(starts)-set(a)=={'LLRLRRLLLRLLLLLLLLLRL','LLRLRRLLLRLLLLRRLLLRR'}
counts=Counter()
with (out/'verified.csv').open('w') as f,(out/'projected.csv').open('w') as g:
    rows=csv.DictWriter(f,fieldnames=['group','result',*list(ordinary[0])],lineterminator='\n')
    samples=csv.writer(g,lineterminator='\n')
    samples.writerow(['word','clock','x','y','heading'])
    rows.writeheader()
    for w in sorted(a):
        r=a[w]
        assert Fraction(r['limit'])==2*Fraction(r['scaled_area'])/int(r['additional'])
        s=starts[w]
        rows.writerow(dict(group=s['group'],result=s['result'],**r))
        counts[s['group'],r['limit']]+=1
        if s['result']=='guard':
            ex=json.loads((out/'polygons'/(w+'.json')).read_text())
            for t,pose,_ in project(ex,{4*10**9:None,10**12:None}):
                samples.writerow([w,t,*pose])
for k,v in sorted(counts.items()):
    print(*k,v)
print('certificates',len(a),'poses',sum(int(r['poses']) for r in poses.values()))
print('post-entry interior reads',sum(int(r['checks']) for r in a.values()))
print('prelude moves',sum(int(r['first_t']) for r in a.values()))
