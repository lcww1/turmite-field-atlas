"""Extract only the observations needed by the test, after freezing the panel."""
from pathlib import Path
import os,csv,hashlib
from collections import Counter

d=Path('data')
H=Path(os.environ['H'])/'data/coverage'
T=Path(os.environ['T'])
def read(file):
    with file.open()as f:return list(csv.DictReader(f))
def write(file,rows):
    with (d/file).open('w') as f:
        z=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n');z.writeheader();z.writerows(rows)
panel={r['word']for r in read(d/'panel.csv')}
gaps={r['word']for r in read(d/'gaps.csv')}
words=panel|gaps
records=[dict(word=q['rule'],**{k:q[k]for k in ['status','period','dx','dy','exclusion','mc_recheck','wide_windows']})for q in read(H/'rules.csv')if q['rule']in words]
assert len(records)==len(words)==176
write('before.csv',records)
windows=[q for q in read(H/'evidence/extended-period-windows.csv') if q['rule']in gaps]
assert len(windows)==2
write('windows.csv',windows)
base=T/'experiments/archive'
pre=base/'2026-10-census-sweeps/results'
post=base/'2026-10-highways-unresolved-rules-1e10-1e11/results'
sources=[pre/f for f in ('sweep_2_12_100M.csv','sweep_1B.csv','sweep_1B_extra.csv')]+sorted(post.glob('h1e1[01]/chunk_*.csv'))
recheck=[q for q in read(H/'evidence/mcnamara.csv') if q['rule']in gaps and q['record']=='board_recheck']
assert len(recheck)==2
sources.extend(T/q['source'] for q in recheck)
a=[]
for f in sources:
    for ln,q in enumerate(read(f),2):
        w=q['rule'].translate(str.maketrans('LR','RL'))
        if w not in words:continue
        if len(w)>10 and f!=sources[0]:continue
        a.append(dict(word=w,steps=int(q['steps']),width=int(q['width']),height=int(q['height']),stop=q['stop'],source=str(f.relative_to(T)),line=ln))
assert all(any(r['word']==q['word'] and q['steps']==str(r['steps']) and q['width']==str(r['width']) and q['height']==str(r['height']) for r in a) for q in read(d/'gaps.csv'))
assert {r['word']for r in a}==words
write('anchors.csv',sorted(a,key=lambda q:(q['word'],q['steps'])))
print(len(a),Counter(q['stop']for q in a))
