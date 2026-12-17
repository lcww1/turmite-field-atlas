"""Build a standalone review of the physical interventions. No remote assets."""
from pathlib import Path
from collections import Counter
import csv, json,hashlib
def csvrows(f):
    return list(csv.DictReader(open('analysis/'+f+'.csv')))
def path(file,key,w):
    h,_,s,rd,_=Path(file).read_text().strip().splitlines()
    assert h.split()[0]==w and ''.join(w[int(c,36)]for c in rd)==s
    assert hashlib.sha256(min(s[i:]+s[:i] for i in range(len(s))).encode()).hexdigest()==key
    return [int(h.split()[8]),s,*map(int,h.split()[3:5])]
source={a['word']:a for a in csvrows('starts')}
allcases={}
stages=[]
for file,folder in [('interventions','edits'),('extended','extended'),('boundary','boundary'),('late','late')]:
    for z in csvrows(file):
        w=z['word'];s=source[w]
        prev=allcases.get(w)
        assert tuple(z[k] for k in ['K','period','order','onset'])==tuple(s[k] for k in ['K','period','order','onset'])
        if prev:
            assert prev['outcome'] in ('guard','finite')
            assert z['new_word']==prev['new_word'] and z['locked']==prev['locked']
        z['stage']=folder
        allcases[w]=z
    stages.append(Counter(x['outcome'] for x in allcases.values()))
print(stages)
extra=json.loads(Path("../forks/output/display.json").read_text())
a=[]
with open('analysis/edited-outcomes.csv','w') as f:
    tab=csv.DictWriter(f,fieldnames=list(next(iter(allcases.values()))),lineterminator='\n')
    tab.writeheader()
    for w,z in allcases.items():
        z=dict(z)
        if w in extra:
            assert z["outcome"]=="finite"
            z["outcome"]="expanding" if "triangles" in extra[w] else "open"
        tab.writerow(z)
        before=path('records/'+w+'.proof',z['order'],w)
        after=None
        if z['new_order']:
            after=path(z['stage']+'/'+w+'.proof',z['new_order'],z['new_word'])
        assert all(w[i]==z['new_word'][i] for i in range(21) if i!=int(z['colour']))
        assert w[int(z['colour'])]!=z['new_word'][int(z['colour'])]
        a.append([w,z['outcome'],int(z['colour']),int(z['locked']),int(z['onset']),z['new_word'],int(z['stop']),int(z['K']),before,after,z['stage'],int(z['x']),int(z['y']),extra.get(w)])
assert len(a)==265
a.sort(key=lambda z:(z[0]!='LLRLRRLLLRLLLLLLLRLLL',z[1]!='changed',z[0]))
html=Path('code/view.html').read_text().replace('DATA_HERE',json.dumps(a,separators=(',',':')))
Path('choice.html').write_text(html)

