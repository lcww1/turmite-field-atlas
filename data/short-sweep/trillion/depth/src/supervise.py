import csv, os, subprocess, shutil, fcntl, time, sys, hashlib, datetime
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor, as_completed
live=Path('work/live')
out=Path('depth')
lock=(live/'lock').open('a')
fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
def now():return datetime.datetime.now(datetime.timezone.utc).isoformat()
def run(word):
    p=live/word
    if p.with_suffix('.done').exists():return
    while True:
        v=subprocess.run(['/usr/sbin/sysctl','-n','kern.memorystatus_vm_pressure_level'],capture_output=True,text=True)
        if v.stdout.strip() not in ('2','4') and shutil.disk_usage('.').free>240*2**30:break
        time.sleep(30)
    print(now(),'start',word,flush=True)
    with p.with_suffix('.log').open('a') as f:
        subprocess.run(['build/depth',word,out/'anchors'/word,p,'1000000000000'],check=True,stdout=f,stderr=f)
    print(now(),word,p.with_suffix('.done').read_text().strip(),flush=True)
words=[r['rule'] for r in csv.DictReader(open(out/'fixed95.csv'))]
assert len(words)==len(set(words))==95
subprocess.run(['/usr/bin/shasum','-a','256','-c','depth/run.sha256'],check=True,stdout=subprocess.DEVNULL)
if not (live/'start').exists():(live/'start').write_text(str(time.time()))
print(now(),'supervisor',os.getpid(),'workers',12,flush=True)
# Leave six logical cores free of these walks. Start the large old boxes first.
counts={w:int((out/'anchors'/w).read_text().splitlines()[64].split()[1]) for w in words}
with ThreadPoolExecutor(12) as pool:
    jobs={pool.submit(run,w):w for w in sorted(words,key=lambda w:-counts[w])}
    errors=[]
    for job in as_completed(jobs):
        if job.exception():errors.append(str(job.exception()))
if errors:raise RuntimeError(errors)
for w in words:
    for ext in ['.done','.samples']:
        shutil.copy(live/(w+ext),out/'records')
subprocess.run([sys.executable,'-B','depth/src/readout.py'],check=True)
(out/'finished.utc').write_text(now()+'\n')
print(now(),'complete',flush=True)
