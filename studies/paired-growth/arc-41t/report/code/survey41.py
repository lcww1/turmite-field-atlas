"""Census over complete trips between measured home cuts, stratified by length."""
from walk21 import *
from time import sleep,monotonic
from concurrent.futures import ThreadPoolExecutor
import subprocess,sys,struct,csv
F=Path('work/survey41-blocks')
live='--live'in sys.argv
pilot='--pilot'in sys.argv
keys='n trips sole last internal separate valid lose gain unequal keep equalKeep firstLose firstGain firstEqual firstTransfer'.split()
def block(i):
    path=F/(str(i)+'.bin')
    while True:
        prefix='work/pilot/walk' if pilot else 'work/run/walk' if live else 'report/raw/walk'
        rows=[r for r in records(prefix)if r['kind']in ('I','C')]
        if any(r['side']!=152 for r in rows):raise ValueError('side changed')
        if len(rows)>=i+2:break
        need(live);sleep(5)
    a,b=rows[i:i+2];u,x=cuts(R,a);v,y=cuts(R,b)
    top=lambda q:bytes(digitfield(q)[SIZE//2:])
    need(a['t']==T0+i*10**10 and b['t']==a['t']+(10**7 if pilot else 10**10))
    start=monotonic()
    if live and path.exists():raw=path.read_bytes()
    else:
        raw=subprocess.check_output(['work/survey41'],input=struct.pack('<QQ',u,v)+top(x))
    text,field=raw.split(b'END\n',1)
    need(field==top(y))
    out=[]
    for line in text.splitlines():
        z=dict(zip(keys,map(int,line.split()),strict=True))
        need(z['trips']>=z['sole']>=z['last']==z['internal']+z['separate']+z['valid'])
        need(z['valid']==z['lose']+z['gain']+z['keep'] and z['keep']>=z['equalKeep'])
        out.append(dict(block=i,start=u,end=v,**z))
    need(sum(z['trips']for z in out)==b['homes']-a['homes']+int(pose(b)==H)-int(pose(a)==H))
    need(sum(z['trips']*z['n']for z in out)==v-u)
    if live and not path.exists():path.write_bytes(raw)
    print(i,*(sum(z[k]for z in out)for k in ['last','valid','keep']),max((z['n']for z in out if z['keep']),default=0),round(monotonic()-start,2),flush=True)
    return out
if __name__=='__main__':
    if pilot:
        for r in block(0):
            if r['valid']:print(r)
        sys.exit()
    F.mkdir(exist_ok=True)
    with ThreadPoolExecutor(max_workers=6)as pool:
        rows=[q for blockrows in pool.map(block,range(100))for q in blockrows]
    file=Path('report/data/survey41.csv')
    if live:
        with file.open('w',newline='')as f:
            w=csv.DictWriter(f,fieldnames=rows[0],lineterminator='\n');w.writeheader();w.writerows(rows)
    else:need([{k:str(v)for k,v in r.items()}for r in rows]==list(csv.DictReader(file.open())))
    print({k:sum(r[k]for r in rows)for k in keys[1:12]})
