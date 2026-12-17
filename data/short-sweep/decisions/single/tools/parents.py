"""Check the exact inherited object set against the two prior manifests."""
from pathlib import Path
import sys,csv,hashlib
assert __debug__
nine=Path(sys.argv[1])
obj=Path(sys.argv[2])
output=Path(sys.argv[3])
def rows(name):return list(csv.DictReader(open(nine/'evidence'/(name+'.csv'))))
tables={r['module']:r for name in ['inherited','build'] for r in rows(name)}
paths=sorted(p for p in obj.rglob('*.olean') if p.is_symlink() or p.name=='Grouping.olean')
assert paths
report=[['module','source_sha256','object_sha256','bytes']]
for p in paths:
    mod='.'.join(p.relative_to(obj).with_suffix('').parts)
    r=tables[mod]
    assert p.stat().st_size==int(r['bytes']),mod
    with p.open('rb') as f:h=hashlib.file_digest(f,'sha256').hexdigest()
    assert r['object_sha256']==h,mod
    report.append([mod,r['source_sha256'],h,p.stat().st_size])
with output.open('w') as f:csv.writer(f,lineterminator='\n').writerows(report)
print(len(report)-1,sum(r[-1] for r in report[1:]))

