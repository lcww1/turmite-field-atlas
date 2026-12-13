"""Supervise a run with at most four walkers and keep independent per-word outputs."""
from pathlib import Path
import csv,sys,fcntl,hashlib,subprocess,time,shutil,datetime,threading
from concurrent.futures import ThreadPoolExecutor
from collections import defaultdict
root=Path(__file__).resolve().parent.parent
data=root/'data'
live=Path(sys.argv[1]).resolve()
live.mkdir(parents=True,exist_ok=True)
exe=Path(sys.argv[2]).resolve()
slots=int(sys.argv[3]) if len(sys.argv)>3 else 4
assert 1<=slots<=4
lock=(live/'lock').open('a')
fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
def read(name):
    with (data/name).open()as f:return list(csv.DictReader(f))
def log(*items):
    print(datetime.datetime.now(datetime.timezone.utc).isoformat(),*items,flush=True)
for manifest in ('freeze.sha256','run.sha256'):
    for line in (root/manifest).read_text().splitlines():
        digest,name=line.split('  ',1)
        assert hashlib.sha256((root/name).read_bytes()).hexdigest()==digest,name
anchors=defaultdict(set)
for a in read('anchors.csv'):anchors[a['word']].add(a['steps'])
for a in read('windows.csv'):anchors[a['rule']].add(a['end'])
for a in read('gaps.csv'):
    for k in ('primary_phase2','primary_phase3'):
        if a[k]:anchors[a['word']].add(a[k])
def run(w):
    prefix=live/w
    if prefix.with_suffix('.done').is_file():return
    while True:
        available=shutil.disk_usage(live).free
        pressure=''
        if sys.platform=='darwin':
            pressure=subprocess.run(['/usr/sbin/sysctl','-n','kern.memorystatus_vm_pressure_level'],capture_output=True,text=True).stdout.strip()
        if pressure not in ('2','4') and available>240*2**30:break
        time.sleep(30)
    log('start',w)
    started=time.monotonic()
    with prefix.with_suffix('.log').open('a') as out:
        try:
            q=subprocess.run([exe,w,prefix,'100000000000','5500',*sorted(anchors[w],key=int)],stdout=out,stderr=out,timeout=1500)
            if q.returncode:log('error',w,q.returncode);return
        except subprocess.TimeoutExpired:
            log('timeout',w);return
    log('end',w,round(time.monotonic()-started,1),prefix.with_suffix('.done').read_text().rstrip().replace('\n',' '))
panel=read('panel.csv')
before={q['word']:q for q in read('before.csv')}
gaps=[q['word'] for q in read('gaps.csv')]
# Run the detector controls first, then interleave across families and old gaps.
known=[a['word'] for a in panel if before[a['word']]['period']]
rest=[r['word'] for r in sorted(panel,key=lambda r:(int(r['rank']),r['family'])) if r['word']not in known]
order=known[:]
while rest or gaps:
    order+=rest[:3]+gaps[:1]
    rest,gaps=rest[3:],gaps[1:]
assert len(order)==len(set(order))==176
log('begin',len(order),'workers',slots,'binary',hashlib.sha256(exe.read_bytes()).hexdigest())
with ThreadPoolExecutor(slots) as pool:
    list(pool.map(run,order))
missing=[w for w in order if not (live/(w+'.done')).exists()]
log('finished','missing',missing)
if missing:sys.exit(1)
