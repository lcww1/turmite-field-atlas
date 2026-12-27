"""Compare exact opening-board exclusions with literal branch outcomes."""
from cohort47 import *
from collections import defaultdict
from branch50 import variants
def assess(t,d):
    b=bytearray(d);v=H
    for k in range(40128):
        if eligible(v) and b[idx(v)]in(0,4):
            Q=ring(b,opposite(v))
            if H not in Q:
                L=ring(b);rem=L[L.index(v)+1:]
                a=b.copy();p=step(a,v,True)
                new=ring(a);seg=Q[1:]+Q[:1];target=seg[(len(seg)-1)//4]
                check(len(set(new))==len(new)and new==L[:L.index(v)+1]+seg+rem)
                check(rem and rem[0]==p and H not in rem and new.index(target)<new.index(p))
                freq=Counter(idx(x)for x in rem)
                check(max(freq.values())<=2 and idx(v) not in freq)
                paired=[j for j,n in freq.items()if n==2]
                for arm,m in variants(b,v,t+k,rem):
                    even=[j for j in paired if m[j]%2==0]
                    due=[j for j in even if m[j]in(0,4)]
                    yield dict(opening=t+k,arm=arm,edited=int(m!=b),both=len(paired),
                        even=len(even),due=len(due),first_bad=next((str((x,y,m[idx((x,y,h))]))for x,y,h in rem if idx((x,y,h))in even),''))
        v=step(b,v,True)
        if v==H:return
    raise ValueError(t)
def run(live=False):
    rows=[]
    if not live:
        groups=defaultdict(list);actual=defaultdict(list)
        for q in iter_unpack('<QQ20064s',decompress(STORE.read_bytes())):groups[1+(q[0]-A)//gap].append(q)
        for q in parse(out/'actions50.csv'):actual[int(q['block'])].append(q)
    for j in range(1,301):
        if live:
            f=Path(f'work/actions/{j}.json')
            if not f.exists():break
            records=iter_unpack('<QQ20064s',Path('work/span',str(A+j*gap)).read_bytes())
        else:records=groups[j]
        tests=[r for t,k,d in records for r in assess(t,d)]
        obs=json.loads(f.read_bytes())if live else actual[j]
        for item,q in zip(tests,obs,strict=True):
            check((item['opening'],item['arm'])==(int(q['opening']),int(q['arm'])))
            rows.append(dict(block=j,**item,action=q['action'],delay=q['delay']))
    if not live:save('pairs',list(rows[0]),rows)
    stat=Counter(('later'if r['block']>60 else 'early','natural'if not r['arm'] else 'copy'if not r['edited']else 'edit',
        'due'if r['due']else 'even'if r['even']else 'odd',r['action'])for r in rows)
    for k,n in sorted(stat.items()):print(*k,n)
    print('through',rows[-1]['block'],'unexpected',sum((not r['arm']and r['even']>0)or
        (not r['due']and r['action']not in ('cut','home'))for r in rows))
if __name__=='__main__':run('--live'in sys.argv)
