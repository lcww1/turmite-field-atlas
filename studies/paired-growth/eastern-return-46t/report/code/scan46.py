"""Physical checkpoint screening, independent of all forecasts."""
from pathlib import Path
from check46 import records,rank
import time,subprocess,hashlib,sys,json
def work(raw,end,live=False):
    folder=Path('work/five46-run');folder.mkdir(parents=True,exist_ok=True)
    prev=45*10**12
    for n in range(1,end+1):
        t=prev+10**10
        while True:
            rows=[r for r in records(raw) if r['kind']in('I','C')and r['t']in(prev,t)]
            if len(rows)==2:break
            if not live:raise RuntimeError(t)
            if Path('work/flags/side-153').exists():sys.exit(2)
            time.sleep(5)
        a,b=rows
        arg=''.join(' '.join(str(r[k])for k in ('off','t','x','y','h'))+'\n'for r in rows)
        dest=folder/str(t);ok=dest.with_suffix('.ok')
        if not ok.exists():
            result=subprocess.check_output(['nice','-n','16','work/five46',raw+'.bin','3',dest],input=arg.encode()).decode().strip()
            if result.split(',')[-1]!='0':
                assert int(dest.with_suffix('.ranks').read_text())==rank(b)-rank(a)
            ok.write_text(result+'\n')
        print(n,ok.read_text().strip().split(',')[-1],dest.with_suffix('.bin').stat().st_size//20064,flush=True)
        prev=t
if __name__=='__main__':work('work/run/walk' if '--live'in sys.argv else 'report/raw/walk',100,'--live'in sys.argv)
