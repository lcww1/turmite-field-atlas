from cohort47 import *
from screen50 import screen
from collections import defaultdict
def compare(j,source,actual):
    expected=[z for t,k,d in source for z in screen(t,d)]
    rows=[]
    for q,v in zip(expected,actual,strict=True):
        check((q['opening'],q['arm'])==(v['opening'],v['arm']))
        c=q['screen'];commit=c in ('cut','insert','home')
        ok=commit and c==v['action'] and q['when']==int(v['delay'])and q['added']==int(v['delta'])
        rows.append(dict(block=j,**q,actual=v['action'],delta=v['delta'],claimed=int(commit),error=int(commit and not ok)))
    return rows
def run(live=False):
    rows=[];counts=Counter()
    if not live:
        by=defaultdict(list)
        for t,k,d in iter_unpack('<QQ20064s',decompress(STORE.read_bytes())):by[1+(t-A)//gap].append((t,k,d))
        actions=defaultdict(list)
        for q in parse(out/'actions50.csv'):
            q.update(opening=int(q['opening']),arm=int(q['arm']))
            actions[int(q['block'])].append(q)
    for j in range(1,301):
        if live:
            a=Path('work/actions',str(j)+'.json')
            if not a.is_file():break
            source=iter_unpack('<QQ20064s',Path('work/span',str(A+j*gap)).read_bytes())
            obs=json.loads(a.read_bytes())
        else:source=by[j];obs=actions[j]
        data=compare(j,source,obs)
        rows+=data
        counts.update(('pilot'if j<=20 else 'test',int(r['arm']>0),r['screen'],r['actual'],r['error']) for r in data)
    if not live:save('screen',list(rows[0]),rows)
    print('through',rows[-1]['block'],'errors',sum(q['error']for q in rows))
    if live:
        for v in rows:
            if v['arm']and v['actual']=='insert':print(v);break
    for k,v in sorted(counts.items()):print(k,v)
if __name__=='__main__':run('--live'in sys.argv)
