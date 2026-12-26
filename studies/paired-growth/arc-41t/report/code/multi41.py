"""Two independent full-board blocks. Compare every two-switch count."""
from walk21 import *
import sys,struct,subprocess
from time import sleep,monotonic
live='--live' in sys.argv
pilot='--pilot' in sys.argv
keys='n switches delayed mid original paired closed prepared altered misclass keep nontrivial first firstDiff firstMiss'.split()
def block(i):
    prefix='work/pilot/walk'if pilot else 'work/run/walk'if live else 'report/raw/walk'
    while True:
        ab=[z for z in records(prefix)if z['kind']in ('I','C')]
        if len(ab)>=i+2:break
        need(live);sleep(15)
    a,b=ab[i:i+2]
    need(a['side']==b['side']==152 and a['t']==T0+i*10**10)
    u,x=cuts(R,a);v,y=cuts(R,b)
    path=Path(f'work/full41-{i}.bin')
    start=monotonic()
    if live and path.exists():raw=path.read_bytes()
    else:
        raw=subprocess.check_output(['work/multi41'],input=struct.pack('<QQ',u,v)+digitfield(x))
    text,field=raw.split(b'END\n',1)
    need(field==digitfield(y))
    line,*rest=text.splitlines()
    need(int(line)==b['homes']-a['homes']+int(pose(b)==H)-int(pose(a)==H))
    if live and not path.exists():path.write_bytes(raw)
    out=[dict(block=i,**dict(zip(keys,map(int,l.split()),strict=True)))for l in rest]
    print('block',i,'trips',int(line),'elapsed',round(monotonic()-start,2))
    if not pilot:
        if live:
            f=Path(f'work/survey41-blocks/{i}.bin')
            while not f.exists():sleep(5)
            rows=[list(map(int,t.split())) for t in f.read_bytes().split(b'END\n',1)[0].splitlines()]
            survey={n:(r[3],r[2]-r[3],r[5],r[9],r[9]-r[10]) for n,*r in rows if r[2]}
        else:
            survey={int(z['n']):(int(z['internal']),int(z['last'])-int(z['internal']),int(z['valid']),int(z['keep']),int(z['keep'])-int(z['equalKeep'])) for z in read('report/data/survey41.csv')if int(z['block'])==i and int(z['last'])}
        actual={z['n']:tuple(z[k]for k in ('delayed','mid','prepared','keep','nontrivial'))for z in out if z['switches']==2}
        need(actual==survey,'two switch comparison',actual,survey)
    for style in [True,False]:
        q=[z for z in out if (z['switches']==2)==style]
        print('two switches'if style else 'multiple',{k:sum(z[k]for z in q)for k in keys[2:12]})
    return out
if __name__=='__main__':
    if pilot:block(0);sys.exit()
    rows=block(0)+block(50)
    path=Path('report/data/multi41.csv')
    if live:
        with path.open('w',newline='')as f:
            w=csv.DictWriter(f,fieldnames=rows[0],lineterminator='\n');w.writeheader();w.writerows(rows)
    else:need([{k:str(v)for k,v in r.items()}for r in rows]==list(csv.DictReader(path.open())))
