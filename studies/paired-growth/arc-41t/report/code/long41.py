"""Extract all length-preserving transfers with n >= 52 from their preceding measurements."""
from walk21 import *
import struct,sys,subprocess,gzip
from concurrent.futures import ThreadPoolExecutor
live='--live'in sys.argv
rows=[r for r in read('report/data/survey41.csv')if int(r['n'])>=52 and int(r['keep'])]
need(len(rows)==3 and all(r['keep']=='1'and r['equalKeep']=='0'for r in rows))
grid={r['t']:r for r in records('report/raw/walk')}
sys.path.insert(0,'report/examples')
import seam41
def block(r):
    t=int(r['firstTransfer'])
    a=grid[t//10**10*10**10]
    arg=digitfield(board(a))+struct.pack('<QiiiQ',a['t'],*pose(a),t)
    data=subprocess.check_output(['work/extract41','block'],input=arg)
    u,d=struct.unpack('<Q20064s',data)
    result=seam41.compare(bytearray(d),u)
    need(u==t and result[1]==int(r['n'])and result[1]==result[5]and result[2]==result[4])
    print(result,flush=True)
    return data
with ThreadPoolExecutor(max_workers=2)as pool:data=b''.join(pool.map(block,rows))
path=Path('report/examples/long41.gz')
if live:path.write_bytes(gzip.compress(data,mtime=0))
else:need(data==gzip.decompress(path.read_bytes()))
