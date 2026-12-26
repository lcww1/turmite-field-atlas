"""Independently regenerate the sparse physical trip selection and ranks.
Run after compiling cycle_scan.cpp. Read-only with respect to the report."""
from check38 import *
from blocks import HEADER
import tempfile,subprocess,csv
from concurrent.futures import ThreadPoolExecutor

def main():
    path=P/'raw/walk.bin'
    rows=[r for r in read(P/'raw/walk.csv') if r['kind'] in ('I','C')]
    args=[' '.join(q[k] for k in ('off','t','x','y','h'))+'\n'for q in rows]
    def run(q,mode=0,prefix='-'):
        return subprocess.check_output(['work/cycle_scan',path,str(mode),prefix],input=q.encode()).decode().splitlines()
    results=run(''.join(args))
    expected=read(P/'data/current-blocks33.csv')
    todo=[]
    for i,(line,r) in enumerate(zip(results,expected,strict=True)):
        values=[r[k] for k in HEADER.split(',')]
        need(values==line.split(',') and rank(rows[i])==int(r['start_rank']))
        need(rank(rows[i+1])-rank(rows[i])==int(r['trip_count']))
        if int(values[-1]):todo.append(i)
    def replay(i):
        with tempfile.TemporaryDirectory(dir='work')as folder:
            base=Path(folder)/'selected'
            need(run(args[i]+args[i+1],3,base)==[results[i]])
            need(int(base.with_suffix('.ranks').read_text())==int(expected[i]['trip_count']))
            a=list(csv.reader(base.with_suffix('.csv').open()))
            buf=base.with_suffix('.bin').read_bytes();need(len(buf)==20064*len(a))
            return [(int(u),int(v),int(k),buf[j*20064:(j+1)*20064],rank(rows[i])+int(idx))
                for j,(u,v,k,idx) in enumerate(a)]
    with ThreadPoolExecutor(max_workers=3)as pool:
        physical=sum(pool.map(replay,todo),[])
    selected,ranks,n,end=extract(P/'data','current')
    need(physical==[(*r,ranks[r[0]])for r in selected] and n==rank(rows[-1]))
    print('Compared',len(results),'boundaries and reconstructed',len(selected),'trips in',len(todo),'active blocks.')
if __name__=='__main__':main()
