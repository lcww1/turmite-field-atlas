"""Exploratory predictions for every two-move loss from the pre-opening orbit.
Everything before the direct comparison uses the board just before opening.
"""
from cohort44 import *
def check_growth():
    by={int(r['opening']):r for r in parse(out/'corners44.csv')}
    examples=defaultdict(list)
    for r in parse(out/'span44.csv'):examples[int(r['home'])].append(r)
    audit=[]
    for u,k,raw in iter_unpack('<QQ20064s',decompress(STORE.read_bytes())):
        if u not in examples:continue
        p=H;t=u;d=bytearray(raw)
        for job in examples[u]:
            start=int(job['opening'])
            while t<start:p=step(d,p,True);t+=1
            L=ring(d);op=opposite(p);Q0=ring(d,op)
            i=L.index(p);check(i+2<len(L))
            y,b=L[i+1:i+3]
            q=opposite(b)
            # Sufficient conditions for a two-move complete loss.
            # Intervening switches can splice a different loop just after Y.
            dy=d[idx(y)]in (0,4)
            dyloop=ring(d,opposite(y))if dy else []
            ok=(q in L[:i] and d[idx(b)]in (0,4) and
                (not dy or (H not in dyloop and op not in dyloop)))
            delta=0
            if ok:
                gap0=i-L.index(q)
                delta=gap0+2+len(dyloop)
                check(delta%4==0)
            test=by[t];observed=bool(int(test['two']))
            if ok:
                check(observed and int(test['gain'])==delta,t,delta)
                # Check the exact order of the detached orbit, from P's opposite.
                f=d.copy();cur=p
                for z in [p,y,b]:
                    check(z==cur);cur=step(f,cur,True)
                inserted=dyloop[1:]+dyloop[:1]
                new=ring(f,op)
                check(new==[op,y]+inserted+[b]+L[L.index(q)+1:i+1]+Q0[1:])
            if ok or observed:
                audit.append(dict(opening=t,pose=p,entry=q,exit=b,other_change=int(dy),
                    distance=gap0 if ok else '',second_size=len(dyloop)if ok else '',
                    predicted=delta,observed=test['gain']if observed else '',square=test['square']))
    print('Predictions',len(audit),Counter((r['predicted'],r['observed'])for r in audit))
    print('Intervening switches',Counter((r['other_change'],r['second_size'])for r in audit))
    save('lengths',list(audit[0]),audit)
if __name__=='__main__':
    from collections import defaultdict
    check_growth()
