import csv, os, subprocess, shutil, fcntl, time, sys, hashlib, datetime, re
from pathlib import Path
live=Path('work/live')
out=Path('depth')
old=Path(sys.argv[1])
lock=(live/'lock').open('a')
fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
def now():return datetime.datetime.now(datetime.timezone.utc).isoformat()
def permitted():
    v=subprocess.run(['/usr/sbin/sysctl','-n','kern.memorystatus_vm_pressure_level'],capture_output=True,text=True)
    if v.stdout.strip() in ('2','4') or shutil.disk_usage('.').free<230*2**30:return False
    stat=subprocess.check_output(['/usr/bin/vm_stat'],text=True)
    pages=dict((k,int(v))for k,v in re.findall('^([^:]+):\\s+(\\d+)',stat,flags=re.M))
    used=sum(pages.get(k,0) for k in ['Anonymous pages','Pages wired down','Pages occupied by compressor'])
    return used*16384<36*2**30
def start(words):
    for w in words:
        if not (live/(w+'.zstblocks')).exists():
            with (old/(w+'.zstblocks')).open('rb') as f:assert hashlib.file_digest(f,'sha256').hexdigest()==db[w]['sha256']
    print(now(),'start',*words,flush=True)
    log=live/(words[0]+'.log')
    with log.open('a') as f:
        return subprocess.Popen(['build/batch','depth/anchors',live,old,'2000000000000',*words],stdout=f,stderr=f)
def limit():
    return max(1,min(9,int(Path('work/workers').read_text())))
db={r['rule']:r for r in csv.DictReader(open(out/'predictions.csv'))}
assert len(db)==92
subprocess.run(['/usr/bin/shasum','-a','256','-c','depth/freeze.sha256'],check=True,stdout=subprocess.DEVNULL)
subprocess.run(['/usr/bin/shasum','-a','256','-c','depth/run.sha256'],check=True,stdout=subprocess.DEVNULL)
if not (live/'start').exists():(live/'start').write_text(str(time.time()))
print(now(),'supervisor',os.getpid(),'workers',limit(),flush=True)
# Alternate groups of larger and smaller boxes, with the three case-study words in front.
cases=[w for w in db if db[w]['orbit']=='LLRLR']
assert len(cases)==3
low=sorted((w for w in db if w not in cases),key=lambda w:int(db[w]['A12']))
order=cases+[low.pop(0)]
while low:order.extend([low.pop(),low.pop(0),low.pop(),low.pop(0)])
jobs=[]
for i in range(0,len(order),4):
    group=[w for w in order[i:i+4] if not (live/(w+'.done')).exists()]
    if group:jobs.append(group)
active={};errors=[]
while active or jobs:
    for p in list(active):
        if p.poll() is None:continue
        batch=active.pop(p)
        if p.returncode:
            print(now(),'error',p.returncode,*batch,flush=True);errors.append(batch)
        else:
            for w in batch:print(now(),w,(live/(w+'.done')).read_text().strip(),flush=True)
    if jobs and len(active)<limit() and permitted():
        batch=jobs.pop(0);active[start(batch)]=batch
        time.sleep(5)
    elif jobs or active:time.sleep(6)
if errors:raise RuntimeError(errors)
with open(out/'end-snapshots.sha256','w')as f:
    for w in db:
        for ext in ['.done','.samples']:shutil.copy(live/(w+ext),out/'records')
        with (live/(w+'.zstblocks')).open('rb') as b:print(hashlib.file_digest(b,'sha256').hexdigest(),' '+w+'.zstblocks',file=f)
(out/'finished.utc').write_text(now()+'\n')
print(now(),'complete',flush=True)
