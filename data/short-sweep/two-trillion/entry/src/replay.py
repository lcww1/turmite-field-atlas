"""Recheck all completed walks with audit.cpp, controls and any new hits first."""
import os
import sys
import subprocess
import fcntl
from concurrent.futures import ThreadPoolExecutor,as_completed
from pathlib import Path
from run import read,roster,now,sha

if __name__=='__main__':
    raw,root,exe=map(lambda a:Path(a).resolve(),sys.argv[1:4])
    workers=int(sys.argv[4]) if len(sys.argv)>4 else 3
    assert 1<=workers<=3
    root.mkdir(exist_ok=True)
    lock=(root/'lock').open('a')
    fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
    binary=sha(exe)
    print(now(),binary,sha('src/audit.cpp'),sha('src/replay.py'),flush=True)
    def task(r):
        w=r['word']
        output=root/(w+'.pass')
        if output.exists():
            assert output.read_text().splitlines()[0]==binary
            return
        assert (raw/(w+'.done')).read_text().split()[1]==sha(raw/(w+'.csv'))
        cmd=[exe,w,r['turns'],raw/w,root/w]
        result=subprocess.run(cmd,capture_output=True,text=True)
        if result.returncode:
            raise RuntimeError((w,result.stderr,result.returncode))
        assert result.stdout.endswith(',pass\n')
        tmp=root/(w+'.pending')
        tmp.write_text(binary+'\n'+result.stdout)
        os.replace(tmp,output)
        print(now(),r['number'],result.stdout.strip(),flush=True)
    runs=sorted(roster,key=lambda r:((not (raw/(r['word']+'.trace')).exists()),r['panel']!='positive',-int(r['limit']),int(r['number'])))
    with ThreadPoolExecutor(workers)as pool:
        jobs=[pool.submit(task,r)for r in runs]
        for j in as_completed(jobs):
            if j.exception():
                for k in jobs:k.cancel()
                raise j.exception()
    print(now(),'complete',flush=True)
