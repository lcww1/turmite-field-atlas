from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import csv, sys, os, time, subprocess, datetime
inputs=Path(__file__).resolve().parent.parent/'data/gap-four-phases.csv'
out=Path(sys.argv[1]).resolve()
out.mkdir(parents=True,exist_ok=True)
build=Path(sys.argv[2]).resolve()
rows=list(csv.DictReader(inputs.open()))
cases=[r['literal'] for r in rows if not r['literal'].startswith('LRR')]
cl={r['literal']: r['prior_status'] for r in rows}
finite=[w for w in cases if cl[w]=='finite']
short=[w for w in cases if cl[w]=='atlas']
large=[w for w in cases if cl[w]=='excluded']
assert (len(finite),len(short),len(large))==(17,2,6)
words=finite+[short[0]]
triples=[words[i:i+3] for i in range(0,18,3)]
f=out/'groups.txt'
f.write_text("".join(' '.join(a)+'\n' for a in triples))
os.environ['GROUPS_FILE']=str(f)
todo=[[short[1]]] + [item for i in range(6) for item in (triples[i],[large[i]])]
def run(a):
 if all((out/(w+'.done')).exists() for w in a):return
 w=a[0]
 print('start',datetime.datetime.now(datetime.timezone.utc).isoformat(),*a,flush=True)
 t=time.monotonic()
 with (out/(w+'.log')).open("w") as log:
  q=subprocess.run([build/'group',w,out/w,'100000000000','3800','100000000'],stdout=log,stderr=log)
 print('finish',datetime.datetime.now(datetime.timezone.utc).isoformat(),*a,round(time.monotonic()-t,1),q.returncode,flush=True)
 return q.returncode
with ThreadPoolExecutor(int(sys.argv[3])) as pool:
 rc=list(pool.map(run,todo))
assert not any(rc),rc
