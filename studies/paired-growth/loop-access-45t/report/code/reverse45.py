"""Recover the small witnesses by reversing later physical checkpoints.
Use the full visit counters, without using the prospective solver or captures.
"""
from cohort45 import *
import subprocess
from observe import records,board
from concurrent.futures import ThreadPoolExecutor
def rewind(job):
    r,t,expected=job
    c=board(r)
    a=[c[j%132-55,j//132-76] for j in range(20064)]
    msg=struct.pack('<20068Q',r['t'],t,idx((r['x'],r['y'],r['h'])),r['h'],*a)
    j,h,*ns=struct.unpack('<20066Q',subprocess.check_output(['work/rewind39'],input=msg))
    check((j,h)==(idx(H),0) and sum(ns)==t)
    check(bytes(n%10 for n in ns)==expected)
    return (t,r['t'],r['t']-t,sha(expected))
def recover():
    ends={r['t']:r for r in records('report/raw/walk') if r['kind']=='C'}
    files=list(iter_unpack('<QQ20064s',decompress((P/'examples/price45.gz').read_bytes())))
    files.extend((u,0,d)for u,d in iter_unpack('<Q20064s',decompress((P/'examples/column45.gz').read_bytes())))
    with ThreadPoolExecutor(max_workers=3)as pool:
        for entry in pool.map(rewind,((ends[(1+t//gap)*gap],t,d)for t,u,d in files)):
            print(*entry,flush=True)
if __name__=='__main__':recover()
