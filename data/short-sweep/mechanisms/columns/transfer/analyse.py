import csv,json,sys,hashlib
from collections import defaultdict
from pathlib import Path
if not __debug__:raise RuntimeError("Run with assertions")
root,ref,mode=Path(sys.argv[1]),Path(sys.argv[2])/'edges',sys.argv[3]
words=['LLRLRRLLLRLLLLLLLLLRL','LLRLRRLLLRLLLLRRLLLRR']
def poses(word,seq,end):
    # At the arrival edge use relative coordinates (0,0), reverse the exact path.
    x=y=0;h=end
    path=[]
    for b in seq[::-1]:
        x-=(0,1,0,-1)[h];y-=(1,0,-1,0)[h]
        h=(h-(1 if word[b%21]=='R' else -1))%4
        path.append((x,y,b))
    last={};first={}
    for a,b,c in path[::-1]:
        if (a,b) in last:assert c==last[a,b]%21+1
        first.setdefault((a,b),c)
        last[a,b]=c
    return [x,y,h],[[a,b,c] for (a,b),c in sorted(first.items())]
def rows(w,group):
    path=root/w
    f=open(path/('train.bin' if group==1 else 'test.bin'),'rb')
    for row in csv.DictReader(open(path/'edges.csv')):
        t=int(row['t'])
        if group==1 and t>7000000000:break
        if int(row['capture'])!=group:continue
        k=min(1024,t-int(row['begin']))
        s=f.read(k)
        assert len(s)==k
        yield row,s
    assert not f.read()
def common(arr):
    inverse=[v[::-1] for v in arr]
    a,b=min(inverse),max(inverse)
    return a[:next((k for k,(u,v) in enumerate(zip(a,b)) if u!=v),len(a))][::-1]
def fit():
    models={}
    for w,r,target in zip(words,[4,182],[1,3]):
        groups=defaultdict(list)
        for row,s in rows(w,1):
            assert int(row['h'])==target
            groups[str(int(row['distance'])%r)].append(s)
            groups['all'].append(s)
        assert len(groups)==r+1
        models[w]={}
        for k,v in groups.items():
            seq=common(v)
            pose,contacts=poses(w,seq,target)
            models[w][k]=dict(n=len(v),seq=seq.hex(),size=len(seq),approach=pose,first=contacts)
        print(w,'training',len(groups['all']), 'all',models[w]['all']['size'],'range',min(m['size'] for k,m in models[w].items() if k!='all'),max(m['size'] for k,m in models[w].items() if k!='all'))
    Path('locked.json').write_text(json.dumps(models,separators=(',',':'))+'\n')
def test():
    models=json.loads(Path('locked.json').read_text())
    table=[]
    for w,r,target in zip(words,[4,182],[1,3]):
        old=[tuple(map(int,r[1:])) for r in csv.reader(open(ref/'later'/(w+'.csv'))) if r[0]=='edge']
        now=[tuple(map(int,r[:5])) for r in list(csv.reader(open(root/w/'edges.csv')))[1:]]
        assert old==now[:len(old)] and now[len(old)][0]>7*10**9
        preds=[r for r in csv.DictReader(open(ref/'intervals.csv')) if r['word']==w]
        i=next(i for i,u in enumerate(old) if u[0]>5*10**9)
        ct=timed=valid=missing=0
        for j,z in enumerate(now[len(old):],len(old)):
            k=j-i
            if k>=len(preds):missing+=1;continue
            p=preds[k]
            ct+=1
            assert tuple(map(int,[p[v] for v in ('to_area','x','y','heading')]))==z[1:]
            if p['duration']:
                timed+=1;valid+=int(int(p['duration'])==z[0]-now[j-1][0])
        print(w,'archive edge matches',len(old),'fresh',len(now)-len(old),'predicted geometry hits',ct,'clock',valid,'/',timed,'outside existing horizon',missing)
        trial=[]
        for row,s in rows(w,2):
            k=str(int(row['distance'])%r)
            h=int(row['h'])
            p=models[w][k];b=models[w]['all']
            commonEnd=s.endswith(bytes.fromhex(b['seq'])) and h==target
            length=p['size']
            ok=s.endswith(bytes.fromhex(p['seq'])) and h==target
            if ok:assert list(poses(w,s[len(s)-length:],h))==[p['approach'],p['first']]
            trial.append(dict(word=w,clock=row['t'],distance=row['distance'],residue=k,from_t=row['begin'],n=length,first_contacts=len(p['first']),global_ok=int(commonEnd),ok=int(ok),match=len(common([s,bytes.fromhex(p['seq'])]))))
        print('new unforecast',len(trial),'global',sum(t['global_ok']for t in trial),'residue',sum(t['ok']for t in trial),'first miss',next((r for r in trial if not r['ok']),None))
        table.extend(trial)
    with open('test.csv','w',newline='')as f:
        o=csv.DictWriter(f,fieldnames=list(table[0]),lineterminator='\n')
        o.writeheader();o.writerows(table)
if mode=='fit':fit()
else:test()
