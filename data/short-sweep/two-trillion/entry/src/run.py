"""From this study directory, run python3 src/run.py WORKDIR BINARY.

Rows are atomic across jobs. Stop and resume by running the same command.
"""
import csv
import datetime
import fcntl
import hashlib
from concurrent.futures import ThreadPoolExecutor,as_completed
import os
from pathlib import Path
import subprocess
import sys
import time
def read(p):return list(csv.DictReader(open(p)))
def sha(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
panel={r['word']:r for r in read('data/design.csv')}
roster=read('data/roster.csv')
def command(root,binary,r):
    w=r['word']
    path=root/w
    args=[str(binary),w,r['turns'],r['limit'],str(path)]
    if w in panel:args.extend(panel[w][k]for k in ['reference','first_different_move','x','y','visit'])
    return args
def now():return datetime.datetime.now(datetime.timezone.utc).isoformat(timespec='seconds')
if __name__=='__main__':
    root=Path(sys.argv[1]).resolve()
    root.mkdir(exist_ok=True)
    binary=Path(sys.argv[2]).resolve()
    token=(root/'lock').open('a');fcntl.flock(token,fcntl.LOCK_EX|fcntl.LOCK_NB)
    for row in Path('FROZEN.sha256').read_text().splitlines():
        digest,p=row.split('  ',1);assert sha(p)==digest
    code=sha(binary)
    print(now(),code,sha('src/walk.cpp'),sha('src/run.py'),os.getpid(),flush=True)
    def work(r):
        w=r['word']
        marker=root/(w+'.done')
        out=root/(w+'.csv')
        if marker.exists():
            assert marker.read_text().split()[:2]==[code,sha(out)]
            return
        t0=time.time()
        print(now(),'started',r['number'],flush=True)
        subprocess.run(command(root,binary,r),check=True)
        last=read(out)[-1]
        assert last['stop'] in ('budget','resource','highway')
        pending=root/(w+'.tmp')
        pending.write_text(code+' '+sha(out)+' '+now()+'\n')
        os.replace(pending,marker)
        print(now(),'saved',r['number'],last['stop'],last['clock'],last['match'],last['tiles'],round(time.time()-t0,2),flush=True)
    # Controls first, then use a deterministic interleaving.
    runs=sorted(roster,key=lambda r:(r['panel']!='positive',int(r['number'])%73,int(r['number'])))
    with ThreadPoolExecutor(3)as pool:
        jobs=[pool.submit(work,r)for r in runs]
        for j in as_completed(jobs):
            if j.exception():
                for k in jobs:k.cancel()
                raise j.exception()
    print(now(),'complete',flush=True)
