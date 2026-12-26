"""Extract the earlier first-opening sample from original sibling run folders.
Use only when rebuilding reference/ from the local archive."""
from pathlib import Path
from observe import read,need
from race29 import dump
import hashlib,zlib
def reconstruct(folder,missing):
    from concurrent.futures import ThreadPoolExecutor
    import subprocess
    raw=folder/'raw/walk.bin'
    a=[r for r in read(raw.with_suffix('.csv')) if r['kind']in ('I','C')]
    def run(pair):
        f,g=pair
        targets=sorted(int(i)for i in missing if int(f['t'])<=int(i)<int(g['t']))
        if not targets:return {}
        arg=' '.join([v[k] for v in pair for k in ('t','off','x','y','h')]+list(map(str,targets))+[g['t']])+'\n'
        buf=subprocess.check_output(['nice','-n','19','work/independent',raw],input=arg.encode())
        need(len(buf)==len(targets)*20064)
        print('Replay',f['t'],targets,flush=True)
        return {str(x):buf[i*20064:(i+1)*20064]for i,x in enumerate(targets)}
    with ThreadPoolExecutor(2)as pool:
        d={k:x for r in pool.map(run,zip(a,a[1:]))for k,x in r.items()}
    need(set(d)==missing)
    return d
def earlier():
    data=bytearray()
    rows=[];manifest=[]
    for b in range(21,37):
        folder,=Path('..').glob(f'access-{b}T-*/report')
        path=folder/'data'/('switches.csv' if b<24 else 'guard-openings.csv')
        q=folder/'witness/guard-clocks.txt';f=q.with_name('guard-boards.bin')
        clocks=q.read_text().splitlines();boards=f.read_bytes()
        need(len(boards)==len(clocks)*20064)
        if not path.exists():need(not clocks and b==30)
        cases=read(path)if path.exists()else []
        sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest() if p.exists()else ''
        manifest.append(dict(end=b,original=folder.parent.name,rows=len(cases),boards=len(clocks),
             openings=sha(path),clocks=sha(q),fields=sha(f)))
        extra=reconstruct(folder,{r['home']for r in cases}-set(clocks))if b==21 else {}
        for case in cases:
            t=case['home']
            if t in extra:data.extend(extra[t])
            else:
                k=clocks.index(t)
                data.extend(boards[20064*k:20064*(k+1)])
            rows.append(dict(end=b,origin='vector' if t in extra else 'archive',**case))
    ref=Path('report/reference')
    dump(ref,'opening-sources',manifest);dump(ref,'opening-prior',rows)
    out=ref/'opening-prior.zlib'
    if '--check' in __import__('sys').argv:need(zlib.decompress(out.read_bytes())==data)
    else:out.write_bytes(zlib.compress(data,9))
    print(len(rows),len({r['home']for r in rows}),len(data))
if __name__=='__main__':earlier()
