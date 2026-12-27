"""Replay all complete trips in 100 adjacent home-to-home blocks."""
from walk21 import *
from time import sleep
from concurrent.futures import ThreadPoolExecutor
import struct, subprocess
ROOT=Path('report')
F=Path('work/exchange')
B=10**10
def block(i):
    path=F/str(i)
    if path.is_file() and '--replay'not in sys.argv:return
    while True:
        try:
            a,b=list(records('work/run/walk' if '--live'in sys.argv else 'report/raw/walk'))[i:i+2]
            u,x=cuts(R,a);v,y=cuts(R,b)
            break
        except (ValueError,KeyError,struct.error):
            if '--live'not in sys.argv:raise
            sleep(2)
    need(a["t"]==T0+B*i and b["t"]==a["t"]+B and u==(a['t'] if pose(a)==H else a['last']) and v==(b['t'] if pose(b)==H else b['last']))
    top=lambda z:digitfield(z)[SIZE//2:]
    data=subprocess.run(['work/exchange39'],input=struct.pack('<QQ',u,v)+top(x),
                        stdout=subprocess.PIPE,check=True).stdout
    lines,raw=data.split(b'\n\n',1)
    need(len(raw)==3*SIZE//2 and raw[:SIZE//2]==top(y))
    n=int(lines.split()[0]);need(n==b['homes']-a['homes']+int(pose(b)==H)-int(pose(a)==H))
    if path.exists():need(data==path.read_bytes())
    else:path.write_bytes(data)
    print(i,u,v,n,flush=True)
if __name__=='__main__':
    F.mkdir(exist_ok=True)
    with ThreadPoolExecutor(max_workers=2) as pool:
        list(pool.map(block,range(100)))
