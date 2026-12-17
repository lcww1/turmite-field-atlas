"""Reconstruct every value in the offline clock explorer. No JS packages required."""
from pathlib import Path
import csv,gzip,json,sys
root=Path(__file__).resolve().parent.parent
def read(folder,name):
    return csv.DictReader(gzip.open(root/folder/'output'/(name+'.csv.gz'),'rt'))
ticks={int(r['x']):int(r['t']) for r in read('breaktest','walk')}
def d(x):return ticks[x]-ticks[x-1]
assert ticks[137999]==189374153779
for r in read('columns','packed'):assert int(r['t'])==ticks[int(r['x'])]
lock=list(read('columns','scores15'));points=[]
for i,r in enumerate(lock):
    x=int(r['x'])
    assert x==98395+i
    a,b,z=d(x-49152),d(x-73728),d(x)
    assert 3*a-2*b==int(r['predicted_d'])==int(r['observed_d'])==z
    assert int(r['residual_R'])==int(r['residual_reach'])==0
    assert z-a in [16*49152,20*49152]
    points.append([a,b,z])
assert len(points)==17710 and sum(z-a==20*49152 for a,b,z in points)==1831
later=[]
for i,(r,p) in enumerate(zip(read('breaktest','scores'),read('breaktest','predictions'),strict=True)):
    x=i+116105
    assert x==int(r['x'])==int(p['x'])
    a,b,z=d(x-49152),d(x-73728),d(x)
    assert z==int(r['d']) and 3*a-2*b==int(p['inherited'])
    assert a+16*49152==int(p['d16']) and a+20*49152==int(p['d20'])
    for key in ('d16','d20','inherited'):
        assert z-int(p[key])==int(r[key+'_residual'])
    later.append([a,b,z])
assert len(later)==21895 and sum(z==3*a-2*b for a,b,z in later)==1
assert [i for i,(a,b,z) in enumerate(later) if z-a not in (16*49152,20*49152)]==list(range(19503,21895))
tmpl=Path(__file__).with_name('template.html').read_text()
assert tmpl.count('DATA_ARRAY')==1
tmpl=tmpl.replace('DATA_ARRAY',json.dumps([points,later],separators=(',',':')))
dest=Path(sys.argv[1]) if len(sys.argv)>1 else root/'index.html'
dest.write_text(tmpl)
print('Exact comparisons verified',len(points),len(later),'break',116105+19503)

