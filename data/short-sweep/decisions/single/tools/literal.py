"""Independent one-move at a time blank replay. Run from result/."""
import csv,subprocess as sp,time,sys
from pathlib import Path
out=Path('evidence/paths');out.mkdir(parents=True,exist_ok=True)
low=list(csv.DictReader(open('tools/remaining-low.csv')))
table={r['n']:r for r in csv.DictReader(open('tools/entrances.csv'))}
for row in low:
    n=row['n']
    d=table[n]
    for k in ('step','completed_rights','period'):assert row[k]==d[k]
    args=['L'*(int(n)-2)+'RL',row['step'],row['period'],d['dx'],d['dy']]
    dest=out/(n+'.proof')
    if not dest.exists():
        data=sp.check_output([sys.argv[1],*args])
        dest.write_bytes(data)
    r=dest.read_text().splitlines()
    assert len(r)==5
    head=r[0].split()
    assert head[:5]==args and head[6:9]==[d[k] for k in ('x','y','heading')]
    assert r[2].count('R')==42 and len(r[2])==56*int(n)-52 and len(r[4])==len(r[2])
    assert ''.join(args[0][int(x)] for x in r[3].split())==r[2]
    print(time.strftime('%FT%TZ',time.gmtime()),n,r[1],flush=True)
