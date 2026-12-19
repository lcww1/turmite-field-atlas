"""Validate all gap boundaries and all positive overflow rows through 300 billion."""
import csv
import gzip
import hashlib
import sys
from pathlib import Path
if not __debug__: raise SystemExit('Enable assertions')
work,lean,out=map(Path,sys.argv[1:])
def digest(path):
    h=hashlib.sha256()
    with open(path,'rb') as src:
        for chunk in iter(lambda:src.read(1048576),b''): h.update(chunk)
    return h.hexdigest()
checks={
    'partA/time250000000000.bin':'6d2e85e3a62791b447cbc870811f05ac03feb5814b4462cdb1a1219da83e6e6b',
    'partA/area10346308.bin':'2f1c7961e2a5d16ceeb19118eb2ce51ddba64ceb87e94ed46022cfeb36abd0d7',
    'partB/area10877627.bin':'3dfa70c3dfaa22b8d461703322e907d8f9027ec14a6f5266bcaa445b2dd0b3a7',
    'partC/time300000000000.bin':'9073bdcab0bb1a5b19348da052fcb84635e934d8926c4778f4dbe3fc6d16abe4',
    'partC/time350000000000.bin':'56bc51a234730ebdc46f8e4b8bc8e172c0b8f30a69832dfb73e3dca323824495'}
for f,sha in checks.items():
    assert digest(work/f)==sha
    print(sha,f)
prior=lean/'docs/llrr_lap_range_evidence/central_gaps.csv.gz'
previous={}
with gzip.open(prior,'rt') as src:
    for i,row in enumerate(csv.DictReader(src),1):
        m=int(row['area'])
        if m>=9780368:
            assert m not in previous and int(row['O'])>0
            previous[m]=[int(row[k]) for k in ['opening','closing','returns']]
assert i==130471 and len(previous)==11753
clock=249918631095
area=9780367
long=matches=0
with open(out/'overlap.csv','w') as data:
    data.write('area,opening,closing,returns\n')
    for split,limit in [('partA',10346308),('partB',10877627)]:
        with open(work/split/'long.csv') as f:
            rows={int(r['area']):[int(r[k]) for k in ['opening','closing','returns']] for r in csv.DictReader(f)}
        with open(work/split/'joined.csv') as src:
            assert next(src).strip()=='area,opening,closing,returns'
            for line in src:
                m,a,b,r=map(int,line.split(','))
                assert m==area+1 and a==clock+1 and b>=a and r>=0
                if m in previous:
                    assert previous.pop(m)==[a,b,r]
                    data.write(line)
                    matches+=1
                if b-a>m:
                    assert rows.pop(m)==[a,b,r]
                    long+=1
                if m==9780368:
                    print('Opening 250B gap',m,a,b,r)
                area,clock=m,b
        assert area==limit and not rows
        print('Matched through',area,clock)
assert not previous and clock==299999785368
print('Consecutive complete gaps',area-9780367,'positive matches',matches,'long gaps',long)
