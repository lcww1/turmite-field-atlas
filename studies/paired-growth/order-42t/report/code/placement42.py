"""Predict from the old cyclic order and independently trace the new full-board permutation."""
from walk21 import *
import struct,sys,subprocess,time,csv
from concurrent.futures import ThreadPoolExecutor
pilot='--pilot' in sys.argv
live='--live' in sys.argv
folder=Path('work/placement')
labels={'T':'trips mid paired closed',
        'W':'home n m y switches external components away across other',
        'R':'n switches eligible away joined extra ready keep wrongSide pairedOffHome justTwo firstReady firstAway firstExtra',
        'S':'switches external components away across other count'}
names=dict(T='sample',W='early',R='placement',S='classes')
def block(i):
    prefix='work/pilot/walk'if pilot else 'work/run/walk'if live else 'report/raw/walk'
    while True:
        a=[v for v in records(prefix)if v['kind']in ('I','C')]
        need(all(v['side']==152 for v in a))
        if len(a)>=i+2:break
        need(live);time.sleep(8)
    r,e=a[i:i+2];u,x=cuts(R,r);v,y=cuts(R,e)
    need(r['t']==T0+i*10**10 and e['t']==r['t']+(10**7 if pilot else 10**10))
    path=folder/str(i);start=time.monotonic()
    if live and path.exists():out=path.read_bytes()
    else:out=subprocess.check_output(['work/placement42'],input=struct.pack('<QQ',u,v)+digitfield(x))
    text,field=out.split(b'END\n',1)
    need(field==digitfield(y))
    d={k:[]for k in labels}
    for line in text.decode().splitlines():
        k,*parts=line.split()
        d[k].append(dict(block=i,**dict(zip(labels[k].split(),map(int,parts),strict=True))))
    z,=d['T'];z.update(start=u,end=v)
    need(z['trips']==e['homes']-r['homes']+int(pose(e)==H)-int(pose(r)==H))
    need(z['closed']==sum(q['eligible']for q in d['R'])==sum(q['count']for q in d['S']))
    for q in d['R']:
        need(q['eligible']==sum(q[k]for k in ('away','joined','extra','ready')))
        need(q['keep']<=q['ready']<=q['justTwo'])
    if live and not path.exists():path.write_bytes(out)
    print(i,z,{k:sum(q[k]for q in d['R'])for k in labels['R'].split()[3:11]},round(time.monotonic()-start,2),flush=True)
    return d
if __name__=='__main__':
    if pilot:
        z=block(0)
        print(len(z['W']),z['S'][:4]);sys.exit()
    folder.mkdir(exist_ok=True,parents=True)
    with ThreadPoolExecutor(max_workers=2)as pool:
        tables=list(pool.map(block,range(0,100,10)))
    for key,name in names.items():
        rows=[q for d in tables for q in d[key]]
        f=Path('report/data',name+'42.csv')
        if live:
            with f.open('w',newline='')as out:
                writer=csv.DictWriter(out,fieldnames=rows[0],lineterminator='\n')
                writer.writeheader();writer.writerows(rows)
        else:need([{k:str(v)for k,v in row.items()}for row in rows]==read(f))
    print('All ten samples verified.')
