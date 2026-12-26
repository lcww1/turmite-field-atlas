"""Independent recovery of the two key home boards from later physical ledgers."""
from cohort44 import *
import subprocess
from observe import records,board
U=43168028516216
W=43130053068580
def rewind(t,r):
    c=board(r)
    a=[c[j%132-55,j//132-76] for j in range(20064)]
    msg=struct.pack('<20068Q',r['t'],t,idx((r['x'],r['y'],r['h'])),r['h'],*a)
    j,h,*ns=struct.unpack('<20066Q',subprocess.check_output(['work/rewind39'],input=msg))
    check((j,h)==(idx(H),0)and sum(ns)==t)
    return bytes(n%10 for n in ns)
def recover(live=False):
    raw='work/run/walk' if live else 'report/raw/walk'
    for t in [W,U]:
        cap=(1+t//gap)*gap
        while True:
            r=next((z for z in records(raw) if z['t']==cap),None)
            if r or not live:break
            time.sleep(3)
        check(r is not None)
        d=rewind(t,r)
        if live:Path('work/reverse'+str(t)).write_bytes(d)
        else:check(d==dict(iter_unpack('<Q20064s',decompress((P/'examples/east44.gz').read_bytes())))[t])
        print('Recovered',t,'by reversing',cap-t,'moves',flush=True)
        for k in range(2):
            sw,rows,path,d,close=replay(t,d)
            print(t,len(path),[r for r in rows if r['pose'][0]>=40][:4])
            t+=len(path)
if __name__=='__main__':recover('--live' in sys.argv)
