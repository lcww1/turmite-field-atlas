"""Check the order of every pose in the middle arc on both full-board samples."""
from multi41 import *
header='n switches paired touchPaired closed touchClosed prepared touchPrepared changedOrder away joined split extra'.split()
def audit(i):
    prefix='work/run/walk'if live else 'report/raw/walk'
    a,b=[z for z in records(prefix)if z['kind']in ('I','C')][i:i+2]
    u,x=cuts(R,a);v,y=cuts(R,b)
    proc=subprocess.run(['work/multi41','detail'],input=struct.pack('<QQ',u,v)+digitfield(x),capture_output=True,check=True)
    text,field=proc.stdout.split(b'END\n',1)
    need(field==digitfield(y))
    if live:need(proc.stdout==Path(f'work/full41-{i}.bin').read_bytes())
    expected=[r for r in read('report/data/multi41.csv')if int(r['block'])==i]
    need([line.decode().split()for line in text.splitlines()[1:]]==[[r[k]for k in keys]for r in expected])
    rows=[dict(block=i,**dict(zip(header,map(int,l.split()),strict=True)))for l in proc.stderr.splitlines()]
    by={(r['n'],r['switches']):r for r in rows}
    for r in expected:
        if int(r['switches'])>2 and int(r['paired']):
            s=by.pop((int(r['n']),int(r['switches'])))
            need(all(s[k]==int(r[k])for k in ['paired','closed','prepared']))
            need(s['closed']==sum(s[k]for k in 'prepared away joined split extra'.split()))
            need(s['touchPrepared']==s['changedOrder'])
    need(not by)
    print(i,{k:sum(r[k]for r in rows)for k in header[2:]},flush=True)
    return rows
if __name__=='__main__':
    rows=audit(0)+audit(50)
    path=Path('report/data/arc41.csv')
    if live:
        with path.open('w',newline='')as f:
            w=csv.DictWriter(f,fieldnames=rows[0],lineterminator='\n');w.writeheader();w.writerows(rows)
    else:need([{k:str(v)for k,v in r.items()}for r in rows]==list(csv.DictReader(path.open())))
