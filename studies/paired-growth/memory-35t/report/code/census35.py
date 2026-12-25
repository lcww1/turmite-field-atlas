"""Census of four-move trips from one checkpoint cut to the next.
Live mode consumes only closed blocks of the physical run. --again runs
from scratch using the extracted archive in a new working directory."""
from archive33 import rank
from observe import read,need,Path
from concurrent.futures import ThreadPoolExecutor
import subprocess,time,sys,hashlib
base=Path('work/square-census')
raw=Path('work/run/walk' if '--live'in sys.argv else 'report/raw/walk')
def cuts():
    return [r for r in read(raw.with_suffix('.csv')) if r['kind']in ('I','C')]
def arg(a,b):return ''.join(' '.join(r[x]for x in ('off','t','x','y','h'))+'\n'for r in (a,b))
def run(a,b):
    t=time.monotonic();q=base/b['t'];w=q.with_suffix('.out')
    need(int(b['t'])==int(a['t'])+10**10 and a['side']==b['side']=='152')
    if w.exists():data=w.read_bytes()
    else:
        data=subprocess.check_output(['nice','-n','15','work/squares35',raw.with_suffix('.bin'),q],
            input=arg(a,b).encode())
    u,v,n,k,l,z=map(int,data.splitlines()[0].split(b','))
    need(n==rank(b)-rank(a) and u<=int(a['t'])<v<=int(b['t']) and n>=k>=l>0)
    if not w.exists():w.write_bytes(data)
    print(b['t'],n,k,l,z,round(time.monotonic()-t,1),flush=True)
def main():
    base.mkdir(exist_ok=True,parents=True)
    jobs={}
    pool=ThreadPoolExecutor(max_workers=int(sys.argv[sys.argv.index('--workers')+1]) if '--workers'in sys.argv else 3)
    with pool:
        while True:
            rows=cuts()
            for a,b in zip(rows,rows[1:]):
                if b['t'] not in jobs:jobs[b['t']]=pool.submit(run,a,b)
            for g in jobs.values():
                if g.done():g.result()
            if '--live' not in sys.argv or len(rows)==101 or Path('work/flags/side-153').exists():break
            time.sleep(4)
    for f in jobs.values():f.result()
    print('Blocks',len(jobs))
if __name__=='__main__':main()
