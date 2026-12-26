"""Optional replay of sample provenance, given the three historical raw
archives. Local arguments are paths to the respective raw directories.
A current-only check reads the new 37.03 to 37.04 trillion block.
Compile getfields38.cpp as work/getfields38 first."""
import sys,subprocess,csv,struct
from pathlib import Path
from gzip import decompress
P=Path('report')
def verify(root,jobs):
    with (root/'walk.csv').open()as fp:
        rows=[r for r in csv.DictReader(fp) if r['kind']in ('I','C')]
    count=0
    for a,b in zip(rows,rows[1:]):
        hits=sorted(t for t in jobs if int(a['t'])<=t<int(b['t']))
        if not hits:continue
        s=' '.join(r[k]for r in (a,b)for k in ('t','off','x','y','h'))+' '+' '.join(map(str,hits))+' '+b['t']+'\n'
        raw=subprocess.check_output(['work/getfields38',root/'walk.bin'],input=s.encode())
        if raw!=b''.join(jobs[t]for t in hits):raise ValueError(hits)
        count+=len(hits)
    if count!=len(jobs):raise ValueError((count,len(jobs)))
    print(root,count,'snapshots verified')
if __name__=='__main__':
    data={}
    for path in [P/'examples/resolve38.gz',P/'reference/prior38.gz',P/'reference/late38.gz']:
        buf=decompress(path.read_bytes())
        for j in range(0,len(buf),20065*8):
            u=struct.unpack_from('<Q',buf,j)[0];g=buf[j+8:j+20065*8]
            if g!=data.setdefault(u,g):raise ValueError(u)
    live='--live'in sys.argv
    if live:sys.argv.remove('--live')
    if len(sys.argv)not in (1,4):raise ValueError('supply all three earlier raw directories, or neither')
    roots={37:Path('work/run') if live else P/'raw'}
    if len(sys.argv)==4: roots.update({n:Path(v)for n,v in zip((31,32,33),sys.argv[1:])})
    for n,root in roots.items():
        verify(root,{t:b for t,b in data.items()if t//10**12==n})

