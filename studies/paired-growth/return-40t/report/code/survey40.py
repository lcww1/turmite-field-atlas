"""One 12-step transfer family. Replay upper trips to every measured home cut."""
from walk21 import *
from time import sleep,monotonic
from concurrent.futures import ThreadPoolExecutor
import subprocess,sys,struct,csv
F=Path('work/survey40-blocks')
live='--live'in sys.argv
keys='trips twelve shape ordered preserved length868 exact868 both868 first_both868 focus'.split()
def block(i):
    path=F/(str(i)+'.bin')
    while True:
        rows=[r for r in records('work/run/walk' if live else 'report/raw/walk')if r['kind']in ('I','C')]
        if any(r['side']!=152 for r in rows):raise ValueError('side changed')
        if len(rows)>=i+2:break
        need(live);sleep(6)
    a,b=rows[i:i+2];u,x=cuts(R,a);v,y=cuts(R,b)
    top=lambda q:bytes(digitfield(q)[SIZE//2:])
    need(a['t']==T0+i*10**10 and b['t']==a['t']+10**10)
    start=monotonic()
    if live and path.exists():raw=path.read_bytes()
    else:
        raw=subprocess.check_output(['work/survey40'],input=struct.pack('<QQ',u,v)+top(x))
    line,field=raw.split(b'\n',1)
    need(field==top(y))
    r=dict(zip(keys,map(int,line.split()),strict=True))
    need(r['trips']==b['homes']-a['homes']+int(pose(b)==H)-int(pose(a)==H))
    need(r['focus']==int(i==11))
    if live and not path.exists():path.write_bytes(raw)
    print(i,r['shape'],r['ordered'],r['preserved'],r['length868'],r['both868'],round(monotonic()-start,2),flush=True)
    return dict(block=i,start=u,end=v,**r)
if __name__=='__main__':
    F.mkdir(exist_ok=True)
    todo=[11]+[i for i in range(100)if i!=11]
    with ThreadPoolExecutor(max_workers=3)as pool:
        rows=sorted(pool.map(block,todo),key=lambda r:r['block'])
    file=Path('report/data/survey40.csv')
    if live:
        with file.open('w',newline='')as f:
            w=csv.DictWriter(f,fieldnames=rows[0],lineterminator='\n');w.writeheader();w.writerows(rows)
    else:need([{k:str(v)for k,v in r.items()}for r in rows]==list(csv.DictReader(file.open())))
    print({k:sum(r[k]for r in rows)for k in keys if k!='first_both868'})
