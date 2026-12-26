from pathlib import Path
from struct import pack
from gzip import compress,decompress
import subprocess,sys,csv
P=Path('report')
if '--live' in sys.argv:
    rows=[list(map(int,q.split()))for q in Path('work/full41-0.bin').read_bytes().split(b'END\n')[0].splitlines()[1:]]
    clocks=sorted(v[12]for v in rows if v[1]>2 and v[12])
else:
    rows=csv.DictReader(open(P/'data/multi41.csv'))
    clocks=sorted(int(v['first'])for v in rows if int(v['block'])==0 and int(v['switches'])>2 and int(v['first']))
from struct import iter_unpack
field=bytes(c%10 for c,t in iter_unpack('<QQ',(P/'input/forty-trillion.bin').read_bytes()))
assert field==decompress((P/'examples/seam41.gz').read_bytes())
out=subprocess.check_output(['work/extract41'],input=field+b''.join(pack('<Q',k)for k in clocks))
path=P/'examples/prepare41.gz'
if '--live' in sys.argv:path.write_bytes(compress(out,mtime=0))
else:assert out==decompress(path.read_bytes())
print('Full-board clocks',clocks)
