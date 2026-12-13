import re,sys,os
from pathlib import Path
sys.path.insert(0,'depth/src')
from readout import frontier
for p in sorted(Path('work/shape100').glob('*.zstblocks')):
    w=p.stem
    hist=Path(os.environ['V'])/'review/deep-sweep-out/stage2'/(w+'.log')
    l=next(s for s in hist.read_text().splitlines() if s.startswith('SHAPE '))
    n=int((Path('depth/anchors')/w).read_text().splitlines()[64].split()[1])
    circ,m,eps=frontier(w,p,[10**11,n])
    expected=[float(l.split(k+' ')[1].split()[0]) for k in ('circ4','outer','eps4')]
    actual=[round(circ,4),m,round(float(eps),5)]
    print(w,actual,expected,flush=True)
    assert actual==expected
