import csv,sys,os,hashlib,math
from collections import Counter
from statistics import median
from pathlib import Path
import subprocess as sp
assert __debug__
def digest(s):return hashlib.sha256(s.encode()).hexdigest()
full='--run' in sys.argv
out=Path('boundary')
out.mkdir(exist_ok=True)
sp.run(['shasum','-a','256','-c','plans/edits.sha256'],stdout=sp.DEVNULL,check=True)
def trace(name,cmd):
    reject=None
    if cmd[0]=='work/fork_verify':
        reject=name.with_suffix('.'+cmd[2]+'.rejected')
        if reject.exists() and not full:
            assert reject.read_text().strip() in ('41','42','43')
            return None
    if full:
        result=sp.run([str(a) for a in cmd],capture_output=True)
        if reject and result.returncode in (41,42,43):
            reject.write_text(str(result.returncode)+'\n')
            return None
        if result.returncode:
            raise RuntimeError((cmd,result.returncode,result.stderr[:300]))
        if name.exists():assert result.stdout==name.read_bytes()
        else:name.write_bytes(result.stdout)
    return name.read_text().splitlines()
unresolved={r['word'] for r in csv.DictReader(open('analysis/extended.csv')) if r['outcome']in ('finite','guard')}
assert len(unresolved)==22
cases=[]
orders={r['order']:r['turns'] for r in csv.DictReader(open('analysis/orders.csv'))}
for row in csv.DictReader(open('analysis/starts.csv')):
    if not row['order'] or int(row['K'])>=21:continue
    w=row['word']
    if w not in unresolved:continue
    label=out/(w+'.txt')
    lines=trace(label,['work/boundary',w,row['stop'],row['K']])
    start,read,x,y,h=map(int,lines[0].split()[1:])
    assert max(int(c,36) for c in Path('records/'+w+'.proof').read_text().splitlines()[3])<int(row['K'])
    u=dict(word=w,K=row['K'],period=row['period'],order=row['order'],onset=row['onset'],locked=start,relative=start-int(row['onset']),
           colour=read,x=x,y=y,h=h,outcome='unused' if not start else 'finite',new_word='',stop='',new_period='',dx='',dy='',new_order='',new_onset='')
    if start:
        assert read>=int(row['K'])
        old=w[read]
        after=w[:read]+('R' if old=='L' else 'L')+w[read+1:]
        u.update(new_word=after,stop=lines[-1].split()[1])
        for line in lines[1:]:
            tag,*v=line.split()
            if tag=='guard':
                u.update(outcome='guard')
            if tag!='candidate':continue
            t,p,dx,dy=v
            data=trace(label.with_suffix('.proof'),['work/fork_verify',w,t,p,dx,dy,start-1,read])
            if data is None:continue
            assert data[0].split()[:5]==[after,t,p,dx,dy]
            assert len(data)==5 and len(data[2])==int(p)
            assert ''.join(after[int(c,36)] for c in data[3])==data[2]
            s=data[2]
            order=min(s[j:]+s[:j] for j in range(len(s)))
            key=digest(order)
            assert orders.setdefault(key,order)==order
            same=order==orders[row['order']]
            u.update(outcome='same' if same else 'changed',stop=t,new_period=p,dx=dx,dy=dy,new_order=key,new_onset=data[1].split()[0])
            break
    cases.append(u)
with open('analysis/boundary.csv','w') as f:
    tab=csv.DictWriter(f,fieldnames=list(cases[0]),lineterminator='\n');tab.writeheader();tab.writerows(cases)
print(len(cases),Counter(d['outcome'] for d in cases))
print('Number changing order while retaining period',sum(d['outcome']=='changed' and d['period']==d['new_period'] for d in cases))
print('Lock precedes/equal/follows',Counter((d['relative']>0)-(d['relative']<0) for d in cases))
print('min median max lock relative to onset',*[f([d['relative'] for d in cases]) for f in [min,median,max]])

