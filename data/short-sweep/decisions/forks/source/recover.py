from pathlib import Path
from large import mine
from polygon import plan
import csv,subprocess as sp
rows=[r for r in csv.DictReader(open('../selection/analysis/boundary.csv')) if r['outcome']=='finite']
assert len(rows)==len({r['new_word'] for r in rows})==6
for r in rows:
    w=r['new_word'];original=r['word'];edit=int(r['locked'])-1;colour=int(r['colour'])
    for h in [0,2,1,3]:
        sp.run(['work/extract',w,str(h),'1850',original,str(edit)],check=True)
        hit=mine(w,h,original,edit,colour)
        print(w,h,*hit,flush=True)
        if hit[0]!='none':
            plan('work/poly2/'+w+'.json')
            if Path('output/polygons/'+w+'.json').exists():break
