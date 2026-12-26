"""Recover the opening from the subsequent physical ledger without using trip symmetry."""
import struct,subprocess,sys,csv
from pathlib import Path
sys.path.insert(0,'report/examples')
import rejoin42 as r
def recover():
    folder=Path('work/run' if '--live' in sys.argv else 'report/raw')
    with (folder/'walk.csv').open()as f:
        end=next(q for q in csv.DictReader(f)if q['kind']=='C'and int(q['t'])>r.T)
    t,x,y,h,off,n=[int(end[k])for k in 't x y h off len'.split()]
    with (folder/'walk.bin').open('rb')as f:
        f.seek(off);data=f.read(n)
    counts=[a for a,b in struct.iter_unpack('<QQ',data)]
    r.need(t==41150000000000 and n==321024 and len(counts)==20064 and sum(counts)==t)
    msg=struct.pack('<20068Q',t,r.T,r.idx((x,y,h)),h,*counts)
    raw=subprocess.check_output(['work/rewind39'],input=msg)
    j,h,*prior=struct.unpack('<20066Q',raw)
    r.need((j,h)==(r.idx(r.H),0) and sum(prior)==r.T)
    d=bytearray(a%10 for a in prior)
    r.need(d==r.board())
    r.need(r.check(d)==Path('report/lean/RejoinData42.lean').read_text())
    print('Recovered all',len(d),'digits at',r.T,'by undoing',t-r.T,'physical moves.')
if __name__=='__main__':recover()
