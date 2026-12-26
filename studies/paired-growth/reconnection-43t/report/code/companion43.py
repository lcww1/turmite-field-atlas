"""Bind the optional M5 continuation to the Ryzen physical records."""
from pathlib import Path
from results43 import save,need,read
import hashlib,sys,csv
BASE=42630000000000
def reconcile():
    direct=Path('report/raw')
    make='--check' not in sys.argv
    other=Path('work/confirm')
    data=read(direct/'walk.csv')[63:]
    need(len(data)==38 and int(data[0]['t'])==BASE and int(data[-1]['t'])==43*10**12)
    keep=[]
    if make:
        peer=read(other/'walk.csv')
        need(len(peer)==len(data))
        stream=(other/'walk.bin').read_bytes()
        need(len(stream)==321024*len(data))
    with (direct/'walk.bin').open('rb')as f:
        for i,q in enumerate(data):
            f.seek(int(q['off']))
            raw=f.read(int(q['len']))
            need(len(raw)==321024)
            if make:
                p=peer[i]
                need(all(p[k]==q[k]for k in q if k not in ('kind','off')))
                need(int(p['off'])==321024*i and raw==stream[321024*i:321024*(i+1)])
                if i:need(Path('work/branch/capture',q['t'],'verified').exists())
            keep.append(dict(clock=q['t'],side=q['side'],x=q['x'],y=q['y'],h=q['h'],
                 homes=q['homes'],last=q['last'],sha256=hashlib.sha256(raw).hexdigest()))
    save('companion',keep)
    table=[]
    for ext in ('outer','links','focus','events'):
        sides=[]
        for src in ([direct,other]if make else [direct]):
            sha=hashlib.sha256();n=0
            with (src/('walk.'+ext)).open('rb')as f:
                head=next(f).strip().split(b',')
                col=head.index(b't')
                for line in f:
                    if int(line.split(b',',col+1)[col])<BASE:continue
                    if ext=='focus':
                        line=line.rsplit(b',',1)[0]+b'\n'
                    sha.update(line);n+=1
            sides.append(dict(stream=ext,count=n,sha256=sha.hexdigest()))
        need(sides[0]==sides[-1],sides)
        table.append(sides[0])
    save('companionLogs',table)
    print('Matched 38 ledger hashes and physical log counts',[(s['stream'],s['count'])for s in table])
if __name__=='__main__':reconcile()
