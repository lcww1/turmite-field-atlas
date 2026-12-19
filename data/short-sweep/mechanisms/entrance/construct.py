from east import *
from collections import defaultdict,deque
from functools import lru_cache
T=returns.target
P=boundary.P
collar={(0,-5),(1,-5),(1,-4),(2,-4)}
reentry={'U':(0,-5,0),'K':(2,-4,3),'B':(1,-5,3)}
def protected(p):
    return p[:2] in collar or T.zone(*p[:2])
@lru_cache(None)
def route(src,dst):
    assert not protected(src) and protected(dst)
    q=deque([(src,'')])
    seen={src}
    while q:
        p,s=q.popleft()
        for turn in 'LR':
            o=boundary.turn(p,turn)
            if o==dst:return s+turn
            if o not in seen and not protected(o) and len(s)<50:
                seen.add(o);q.append((o,s+turn))
    raise RuntimeError(('No path',src,dst))
def bridge(n,calls):
    h,arr=boundary.simulate(n,calls)
    assert h==returns.approach.history(n,(0,0,0))
    _,ops=solve(n,arr)
    turns=defaultdict(str);counts=Counter()
    trace=''
    p=P[calls[0]]
    for (name,moves,o),want in zip(arr,calls[1:]+'H',strict=True):
        assert p==P[name]
        for j in moves:p=boundary.turn(p,j)
        trace+=moves
        assert p==o
        if p[:2] in collar:
            assert ops[0]=={(0,-5,2):'u',(1,-4,2):'v'}[p]
            ops=ops[1:]
        while not T.zone(*p[:2]):
            if p[:2] in collar:
                j=T.prefix(n)[counts[p[:2]]]
                counts[p[:2]]+=1
                trace+=j;p=boundary.turn(p,j)
            else:
                if want in 'FGH':
                    dst=reentry[ops[0]]
                    ops=ops[1:]
                else:dst=P[want]
                seq=route(p,dst)
                for t in seq:
                    assert not protected(p)
                    turns[p[:2]]+=t
                    p=boundary.turn(p,t)
                trace+=seq
        assert p==P[want]
    assert not ops
    print(n,calls.count('F'),calls.count('G'),counts,len(trace),len(turns))
    return (P[calls[0]],dict(turns),trace)
def repaired(n,bits):
    m=n-2
    s=returns.schedule(n,(0,0,0),bits,plans)[0].replace('F','',1)
    if bits=='01':
        s=s.replace('CED','CEGD',1).replace('GGED','GED',1)
    else:
        s=s.replace('GGFDDFF','GGFFDDF',1)
    i=s.index('H')+m-4 if m>=4 else s.index('GC')+1
    p=s[:i]+'F'+s[i:]
    assert p.count('G')==m+3 and p.count('F')==m+1+2*int(bits[0])
    return p

out=[]
for n in range(5,33):
    used=[dict(bits=b,example=repaired(n,b)) for b in ['01','11']]
    if n in (5,10):
        assert [r['example'] for r in used]==[r['example'] for r in csv.DictReader(open('repairs.csv')) if r['example'] and int(r['n'])==n]
    jobs=[bridge(n,r['example']) for r in used]
    w,cases=returns.compile_seeds(n,jobs)
    for case,r in zip(cases,used,strict=True):
        t=returns.replay(n,(0,0,0),w,case)
        p,seed,trace=case
        assert all(not T.zone(*z) and z not in collar for z in seed)
        out.append(dict(n=n,split=[0,0,0],bits=r['bits'],calls=r['example'],word=w,pose=p,
                        seed=[[x,y,c] for (x,y),c in sorted(seed.items())],short=len(trace),entrance=t))
Path('prepared.json').write_text(json.dumps(out,indent=1)+'\n')
