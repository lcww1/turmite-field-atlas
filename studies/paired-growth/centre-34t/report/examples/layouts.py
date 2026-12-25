"""How much of the exterior graph can a four-switch experiment identify?
All 5! abstract permutations, including ones that geometry might exclude."""
from itertools import permutations, combinations
from collections import Counter
from squares import GRAPHS,check
PHYSICAL=(0,1,3,7,15)

def truth(exterior):
    successor=(1,2,3,0)+exterior
    answers=[]
    for m in range(16):
        q=0;seen=set()
        while q not in seen:
            seen.add(q)
            i=q^4 if q<8 and m>>(q%4)&1 else q
            q=successor[i]
        check(q==0)
        answers.append(int(8 in seen))
    return tuple(answers)
def results():
    rows={p:truth(p)for p in permutations(range(4,9))}
    for p,t in rows.items():
        yield dict(exterior=''.join(map(str,p)),physical=''.join(str(t[m])for m in PHYSICAL[1:]),
                    truth=''.join(map(str,t)))
def minimal(allrows,g):
    p=tuple(j for j,n in g[4:])
    v=truth(p)
    possible=[r for r in allrows if r['physical']==''.join(str(v[m])for m in PHYSICAL[1:])]
    diff=[r for r in possible if r['truth']!=''.join(map(str,v))]
    for n in range(12):
        tests=[a for a in combinations(sorted(set(range(16))-set(PHYSICAL)),n)
            if all(any(int(r['truth'][j])!=v[j] for j in a)for r in diff)]
        if tests:
            return len(possible),len(possible)-len(diff),tests
if __name__=='__main__':
    allrows=list(results())
    check(len(allrows)==120 and len(set(q['truth']for q in allrows))==79)
    for g in GRAPHS:
        n,k,tests=minimal(allrows,g)
        print(n,'graphs fit the ordered prefixes,',k,'fit all controls. A shortest additional check uses masks',tests[0])
