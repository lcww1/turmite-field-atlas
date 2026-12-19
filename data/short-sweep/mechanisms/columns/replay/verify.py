"""Compare the literal replay with the earlier guarded packed implementation."""
from pathlib import Path
import sys,gzip,csv,hashlib
if not __debug__:raise RuntimeError('Enable assertions')
root=Path(sys.argv[1])
here=Path(sys.argv[2])
goal=int(sys.argv[3])
wanted={x+i for x in (42377,66953,86456,116105,135608,61880,111032)
        for i in range(-2,3) if x+i<goal}
obs={int(f.name.split('.')[0]) for f in (here/'streams').glob('*.bin.gz')}
assert obs==wanted,(obs-wanted,wanted-obs)
archived={}
with gzip.open(root/'breaktest/output/capture.bin.gz','rb') as f:
    for r in csv.DictReader((root/'breaktest/output/tiles.csv').open()):
        archived[int(r['x'])]=f.read(int(r['duration']))
hashes={}
wmax=0
matched=set()
compare=('x','t','area','y','h','reach','rights','virgin')
with gzip.open(root/'breaktest/output/walk.csv.gz','rt') as seen,gzip.open(here/'times.csv.gz','rt') as results:
    expected=csv.DictReader(seen)
    t=0
    A=1
    event=0
    for i,r in enumerate(csv.DictReader(results)):
        old=next(expected)
        assert i==int(r['x'])
        assert all(r[k]==old[k] for k in compare),(i,r,old)
        close=int(r['t']); area=int(r['area'])
        assert close>t and area-A==int(r['virgin'])
        wmax=max(wmax,int(r['reach']))
        if i in obs:
            stream=gzip.open(here/'streams'/f'{i}.bin.gz','rb').read()
            assert len(stream)==close-t and max(stream)<=19
            assert stream.count(0)==int(r['virgin'])
            assert stream.count(19)==int(old['c0'])
            for c in range(1,19):
                assert stream.count(c)==int(old[f'c{c}'])
            if i in archived:
                assert stream==archived[i]
                matched.add(i)
            hashes[i]=hashlib.sha256(stream).hexdigest()
            event+=len(stream)
        t=close; A=area
    assert i+1==goal
    print('Crossings checked',goal,'fields',*compare)
    print('Last arrival x t area y h',goal,close,area,r['y'],r['h'])
    print('Maximum westward reach',wmax)
    print('Captured columns',len(obs),'bytes',event,'direct byte-level overlap',sorted(matched))
    print('All recorded histogram fields agree with archived per-crossing data.')
    print('x,sha256_uncompressed')
    for x,v in sorted(hashes.items()):print(f'{x},{v}')

with gzip.open(here/'strip.csv.gz','rt') as f,gzip.open(here/'times.csv.gz','rt') as g:
    rows=csv.DictReader(g)
    for i in range(140):last=int(next(rows)['t'])
    for r in csv.DictReader(f):
        q=next(rows)
        assert r['x']==q['x'] and r['close']==q['t'] and int(r['start'])==last
        last=int(r['close'])
    assert r['x']=='8191'
    print('Short rectangular run agrees on every opening and closing clock.')
