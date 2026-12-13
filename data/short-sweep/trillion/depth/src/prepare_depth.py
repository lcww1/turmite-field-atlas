from pathlib import Path
from anchors import read
import os,csv
from decimal import Decimal as D
old=Path(os.environ["V"])/'review/deep-sweep-out/stage2'
rows={(r['rule'],int(r['moves'])):tuple(map(int,(r['visited'],r['width'],r['height']))) for r in csv.DictReader(open("inputs/samples.csv"))}
for a in csv.DictReader(open("inputs/fixed95.csv")):
    rule=a['rule']
    hist=read(old/f'{rule}.log')
    assert len(hist)==65 and max(hist)==10**11,(rule,len(hist))
    with open('depth/anchors/'+rule,'w') as f:
        for t,v in sorted(hist.items()):
            assert v[:3]==rows[rule,t] and v[3]!=999999
            print(t,*v,file=f)
        for i in range(1,9):print(round(D(10)**(11+D(i)/8)),0,0,0,0,0,file=f)
