"""Back-test the unchanged post-switch forecast on four historical trillion-move intervals."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
from collections import defaultdict
from hashlib import sha256
import sys, csv, struct, subprocess,os
from observe import need,records,read,save,P
import translated, waits,predict,holdout
from analogues import verify,KEYS

REF=Path("report/reference")
S=10**12
def folder(n):
    return REF/f"archive-{n}"

def store(path,rows):
    if path.exists():
        need([{k:str(v) for k,v in q.items()}for q in rows]==read(path),path)
    else:
        with path.open('w')as f:
            w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n')
            w.writeheader();w.writerows(rows)

def get_archives():
    for n in range(21,25):
        src=next(Path('..').glob(f'access-{n+1}T-*/report/raw/walk.csv'))
        source=[r for r in records(src.with_suffix('')) if r['kind'] in ('I','C')]
        want=folder(n)
        want.mkdir(exist_ok=True,parents=True)
        need(len(source)==101)
        out=[]
        with src.with_suffix(".bin").open('rb')as stream,(want/'walk.bin').open('wb')as f:
            for i,r in enumerate(source):
                need(r['t']==n*S+i*10**10 and r['len']==321024 and r['side']==152)
                stream.seek(r['off'])
                data=stream.read(r['len'])
                need(sum(memoryview(data).cast('Q')[::2])==r['t'])
                out.append({k:v for k,v in r.items()if k!='src'}|dict(off=f.tell()))
                if not i and n>21:
                    with (folder(n-1)/'walk.bin').open('rb')as prev:
                        prev.seek(-len(data),2)
                        need(prev.read()==data)
                f.write(data)
        store(want/'walk.csv',out)
    src=next(Path('..').glob('access-21T-*/report/raw/walk.bin'))
    (REF/'twenty-trillion.bin').write_bytes(src.open('rb').read(321024))

def traffic(n):
    a=REF/'twenty-trillion.bin'if n==21 else folder(n-1)/'walk.bin'
    def first(p):
        with p.open('rb')as f:return memoryview(f.read(321024)).cast('Q')[::2]
    v=first(a);w=first(folder(n)/'walk.bin')
    need(sum(v)==(n-1)*S and sum(w)==n*S)
    q=[j-i for i,j in zip(v,w,strict=True)]
    need(min(q)>=0)
    return q

def prep(n):
    seen=set(); selected=[]
    raw={}
    for ledger in list(records(folder(n)/"walk"))[:-1]:
        for trial in translated.placements(ledger):
            row,source,poses=trial
            key=row['x'],row['y'],row['rotation']
            if key not in seen:
                seen.add(key)
                raw[row['home']]=source[-20064:]
                selected.append(trial)
    return selected,raw

def fetch(job):
    (t,d,times)=job
    arg=f'{t}\n'.encode()+d+''.join(f"{u}\n"for u in times).encode()
    cache=translated.FOLDER/('pre-'+sha256(Path("report/code/before.cpp").read_bytes()+arg).hexdigest())
    if not cache.exists():
        cache.write_bytes(subprocess.check_output(['nice','-n','18','work/before'],input=arg))
    res=cache.read_bytes()
    need(len(res)==20072*len(times))
    return {u:res[i*20072:(i+1)*20072]for i,u in enumerate(times)}

def simulate(n,trials,raw):
    with ThreadPoolExecutor(max_workers=2)as pool:
        rows=[]
        for val in pool.map(translated.run,trials):
            rows.append(val)
            if len(rows)%10==0:print('Replayed',n,len(rows),flush=True)
        store(folder(n)/'translated.csv',rows)
        times=defaultdict(set)
        for row in rows:
            for k in KEYS:
                if row[k]:times[row['home']].add(row[k])
        blocks={}
        for f in pool.map(fetch,[(t,raw[t],sorted(us)) for t,us in times.items()]):
            need(not set(f)&set(blocks))
            blocks.update(f)
    blob=b''.join(blocks[t]for t in sorted(blocks))
    verify(rows,blob,False)
    target=folder(n)/'analogues.bin'
    if target.exists():need(blob==target.read_bytes())
    else:target.write_bytes(blob)

def analyse(n,check=False):
    name=str(n)+'-'
    facts,events=waits.run(folder(n),name,check)
    meta={v['trial']:v for v in facts}
    rows=[]
    counts=traffic(n)
    for i,r,f,*_ in waits.catalog(folder(n)):
        info=predict.features(r,f,counts)
        v=meta[i]
        need(info['near']==min(v['start_r1'],v['start_r2']))
        if v['complete']:need(info['cost']<=v['gap']-1)
        rows.append(v|info)
    store(P/(name+'predictors.csv'),rows)
    return holdout.assess(str(n),rows,holdout.fit(holdout.load("old")))

if __name__=='__main__':
    translated.FOLDER.mkdir(exist_ok=True,parents=True)
    if '--extract'in sys.argv:get_archives()
    scores=[]
    for n in range(21,25):
        trials,raw=prep(n)
        print('Selected',n,len(trials),flush=True)
        simulate(n,trials,raw)
        scores.extend(analyse(n,'--check'in sys.argv))
    store(P/'historical-scores.csv',scores)
