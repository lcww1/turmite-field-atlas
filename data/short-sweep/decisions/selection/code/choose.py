from pathlib import Path
from itertools import product
import csv,hashlib
def canon(w):
    r=w.translate(str.maketrans('LR','RL'))
    return min(a[i:]+a[:i] for a in (w,r) for i in range(len(w)))
def digest(w):
    return hashlib.sha256(('sweep-cycle-21-v1 '+w).encode()).hexdigest()
excluded={r['cycle'] for r in csv.DictReader(open('plans/exclude.csv'))}
used=set(excluded)
roots=['LLRLRRLLL'+''.join(f) for f in product('LR',repeat=4)]
with open('plans/cases.csv','w',newline='') as out:
    tab=csv.writer(out,lineterminator='\n')
    tab.writerow(['group','prefix','word','cycle','digest'])
    for p in roots:
        i=0
        for w in sorted((p+''.join(f) for f in product('LR',repeat=8)),key=digest):
            if w in (w+w)[1:-1] or canon(w) in used:continue
            used.add(canon(w))
            tab.writerow(['familiar' if p.endswith('RLLL') else 'transfer',p,w,canon(w),digest(w)])
            i+=1
            if i==(64 if p.endswith('RLLL') else 16):break
        print(p,i)
assert len(used)-len(excluded)==304
