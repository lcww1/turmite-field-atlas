"""Reverse the physical ledger to both release42 boards in reverse clock order."""
import struct,subprocess,sys,csv
from pathlib import Path
sys.path.insert(0,'report/examples')
import release42 as r
def recover():
    folder=Path('work/run' if '--live' in sys.argv else 'report/raw')
    with (folder/'walk.csv').open()as f:
        end=next(q for q in csv.DictReader(f)if q['kind']=='C'and int(q['t'])>r.R)
    t,x,y,h,off,n=[int(end[k])for k in 't x y h off len'.split()]
    j=r.idx((x,y,h))
    with (folder/'walk.bin').open('rb')as f:
        f.seek(off);data=f.read(n)
    counts=[a for a,b in struct.iter_unpack('<QQ',data)]
    r.need(t==41450000000000 and n==321024 and len(counts)==20064 and sum(counts)==t)
    a,b=r.boards()
    for clock,d in [(r.R,b),(r.L,a)]:
        msg=struct.pack('<20068Q',t,clock,j,h,*counts)
        raw=subprocess.check_output(['work/rewind39'],input=msg)
        j,h,*counts=struct.unpack('<20066Q',raw)
        r.need((j,h)==(r.idx(r.H),0) and sum(counts)==clock)
        r.need(bytearray(c%10 for c in counts)==d)
        print('Recovered',clock,'from',t,'in',t-clock,'reverse moves')
        t=clock
if __name__=='__main__':recover()
